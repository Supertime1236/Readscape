import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/story.dart';
import '../services/spoiler_boundary.dart';

class AIContext {
  const AIContext({
    required this.story,
    required this.currentChapter,
    required this.spoilerBoundary,
    required this.readChapters,
    this.userQuestion,
    this.notes,
    this.knownCharacterLines = const [],
    this.bookmarkLines = const [],
  });

  final String story;
  final int currentChapter;
  final int spoilerBoundary;
  final List<int> readChapters;
  final String? userQuestion;
  final String? notes;
  final List<String> knownCharacterLines;

  /// Scenes the reader bookmarked ("Chap 26 · 65%: note"), only from the part
  /// they have already read.
  final List<String> bookmarkLines;

  SpoilerBoundary get guard => SpoilerBoundary(spoilerBoundary);

  Map<String, Object?> toPromptMap() => guard.promptContext(
        story: story,
        currentChapter: currentChapter,
        readChapters: readChapters,
      );
}

class AIAnswer {
  const AIAnswer({
    required this.text,
    this.blocked = false,
    this.usedFallback = false,
    this.providerId = 'local',
  });

  final String text;
  final bool blocked;
  final bool usedFallback;
  final String providerId;

  bool get looksLikeFailure => !blocked && isFailureText(text);

  AIAnswer asFallback() => AIAnswer(
        text: text,
        blocked: blocked,
        usedFallback: true,
        providerId: providerId,
      );
}

bool isFailureText(String text) {
  final n = text.toLowerCase();
  const markers = [
    'cloud ai lỗi',
    'cloud ai loi',
    'không gọi được',
    'khong goi duoc',
    'chưa cấu hình',
    'chua cau hinh',
    'thiếu tên model',
    'thieu ten model',
    'không trả về nội dung',
    'khong tra ve noi dung',
    'timeout',
    'socketexception',
    'failed host lookup',
    'clientexception',
  ];
  return markers.any(n.contains);
}

class CloudAiPreset {
  const CloudAiPreset({
    required this.id,
    required this.name,
    required this.endpoint,
    required this.model,
    required this.hint,
  });

  final String id;
  final String name;
  final String endpoint;
  final String model;
  final String hint;

  static const groq = CloudAiPreset(
    id: 'groq',
    name: 'Groq (nhanh, miễn phí)',
    endpoint: 'https://api.groq.com/openai/v1/chat/completions',
    model: 'openai/gpt-oss-20b',
    hint: 'Tạo API key tại console.groq.com — thường ổn định và rẻ.',
  );

  static const gemini = CloudAiPreset(
    id: 'gemini',
    name: 'Gemini Flash',
    endpoint: 'https://generativelanguage.googleapis.com/v1beta/openai/chat/completions',
    model: 'gemini-2.5-flash',
    hint: 'Dùng Google AI Studio. Endpoint tương thích OpenAI.',
  );

  static const openrouter = CloudAiPreset(
    id: 'openrouter',
    name: 'OpenRouter',
    endpoint: 'https://openrouter.ai/api/v1/chat/completions',
    model: 'google/gemini-2.0-flash-exp:free',
    hint: 'Nhiều model free-tier. Dán key OpenRouter.',
  );

  static const all = [groq, gemini, openrouter];
}

abstract class AIProvider {
  String get id;
  Future<AIAnswer> generateSummary(AIContext context);
  Future<AIAnswer> generateRecap(AIContext context);
  Future<AIAnswer> extractCharacters(AIContext context);
  Future<AIAnswer> detectChapter(AIContext context);
  Future<AIAnswer> answerQuestion(AIContext context);
  Future<AIAnswer> generateReadingSuggestion(AIContext context);
}

class AIService {
  AIService(this._providers);

  final Map<String, AIProvider> _providers;

  AIProvider provider(String id) {
    final requested = _providers[id];
    if (requested is CloudAIProvider && !_isCloudConfigured(requested)) {
      return _providers['local'] ?? _providers.values.first;
    }
    return requested ?? _providers['local'] ?? _providers.values.first;
  }

  bool _isCloudConfigured(CloudAIProvider provider) {
    final endpointOk = provider.endpoint.trim().isNotEmpty;
    final keyOk = (provider.apiKey ?? '').trim().isNotEmpty;
    final model = (provider.model ?? '').trim();
    final modelOk = model.isNotEmpty && model != 'on-device-notes';
    return endpointOk && keyOk && modelOk;
  }

  /// Chạy AI với fallback local khi cloud lỗi / chưa cấu hình.
  Future<AIAnswer> run(
    String preferredId,
    Future<AIAnswer> Function(AIProvider provider) fn,
  ) async {
    final primary = provider(preferredId);
    try {
      final answer = await fn(primary);
      if (answer.blocked || !answer.looksLikeFailure || primary.id == 'local') {
        return answer;
      }
      final local = provider('local');
      final fallback = await fn(local);
      return fallback.asFallback();
    } catch (_) {
      if (primary.id == 'local') {
        return const AIAnswer(
          text: 'AI gặp lỗi. Thử lại sau, hoặc kiểm tra kết nối / cấu hình trong Cài đặt.',
        );
      }
      final fallback = await fn(provider('local'));
      return fallback.asFallback();
    }
  }
}

class LocalAIProvider implements AIProvider {
  @override
  String get id => 'local';

  @override
  Future<AIAnswer> generateSummary(AIContext context) async {
    return AIAnswer(text: _fromNotes(context, heading: 'Tóm tắt từ dữ liệu bạn đã lưu'));
  }

  @override
  Future<AIAnswer> generateRecap(AIContext context) async {
    final buf = StringBuffer();
    buf.writeln('Trước chapter ${context.currentChapter + 1} (không spoiler):');
    if (context.knownCharacterLines.isNotEmpty) {
      buf.writeln('Nhân vật: ${context.knownCharacterLines.join('; ')}');
    } else {
      buf.writeln('Nhân vật chính: chưa có ghi chú nhân vật.');
    }
    if (context.notes != null && context.notes!.trim().isNotEmpty) {
      buf.writeln('Tình trạng hiện tại (từ notes): ${_clip(context.notes!)}');
    } else {
      buf.writeln('Sự kiện quan trọng: chưa có notes. Hãy ghi vài dòng sau khi đọc.');
    }
    if (context.bookmarkLines.isNotEmpty) {
      buf.writeln('Cảnh bạn đã đánh dấu:');
      for (final line in context.bookmarkLines) {
        buf.writeln('- $line');
      }
    }
    buf.writeln('Bạn đã đọc đến chapter ${context.spoilerBoundary}.');
    return AIAnswer(text: buf.toString().trim());
  }

  @override
  Future<AIAnswer> extractCharacters(AIContext context) async {
    final names = _extractNamesFromContext(context);
    if (names.isEmpty) {
      return const AIAnswer(
        text: 'Chưa có nhân vật được lưu. Thêm thủ công hoặc bật AI đám mây khi bạn cho phép.',
      );
    }
    return AIAnswer(text: names.join('\n'));
  }

  List<String> _extractNamesFromContext(AIContext context) {
    final byName = <String>{};
    final sourceText = [
      context.notes ?? '',
      ...context.knownCharacterLines,
    ].join('\n');

    for (final name in context.knownCharacterLines) {
      final cleaned = _cleanName(name);
      if (cleaned != null) byName.add(cleaned);
    }

    final tokens = sourceText
        .replaceAll(RegExp(r'[\r\n]+'), ' ')
        .split(RegExp(r'[\s.,;:!?()\[\]{}"“”\-–—/]+'))
        .where((part) => part.trim().isNotEmpty)
        .toList();

    for (var i = 0; i < tokens.length; i++) {
      final token = tokens[i].trim();
      if (!_isLikelyNameToken(token)) continue;

      final sequence = <String>[token];
      var nextIndex = i + 1;
      while (nextIndex < tokens.length && sequence.length < 3) {
        final next = tokens[nextIndex].trim();
        if (!_isLikelyNameToken(next)) break;
        sequence.add(next);
        nextIndex++;
      }

      final candidate = _cleanName(sequence.join(' '));
      if (candidate != null) byName.add(candidate);
      i = nextIndex - 1;
    }

    return byName.toList();
  }

  bool _isLikelyNameToken(String token) {
    if (token.isEmpty || token.length > 30) return false;
    if (RegExp(r'\d').hasMatch(token)) return false;
    if (token.toLowerCase() == token) return false;
    if (token[0] != token[0].toUpperCase()) return false;
    if (_stopWords.contains(token)) return false;
    return true;
  }

  static final Set<String> _stopWords = {
    'Toi', 'Mình', 'Ban', 'Bạn', 'Chung', 'Ta', 'No', 'Nó', 'Họ', 'Sau', 'Truoc',
    'Trước', 'Khi', 'Và', 'Thấy', 'Cả', 'Từng', 'Vì', 'Nếu', 'Nhưng', 'Nơi', 'Mỗi',
    'Người', 'Nhiều', 'Ai', 'Tất', 'Từ', 'Sang', 'Theo', 'Qua', 'Lúc', 'Đây', 'Đó',
    'Anh', 'Chị', 'Em', 'Cô', 'Bà', 'Ông', 'Bác', 'Thầy', 'Cậu', 'Dì', 'Mẹ', 'Ba',
    'Ở', 'Ởng', 'Ởn', 'Ởi',
  };

  String? _cleanName(String value) {
    final cleaned = value
        .replaceAll(RegExp(r"[^A-Za-z\u00C0-\u1EF9\s\-']"), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    if (cleaned.isEmpty) return null;
    if (cleaned.length < 2 || cleaned.length > 60) return null;
    if (RegExp(r'\d').hasMatch(cleaned)) return null;
    final parts = cleaned.split(' ');
    if (parts.any((part) => _stopWords.contains(part))) return null;
    return cleaned;
  }

  @override
  Future<AIAnswer> detectChapter(AIContext context) async {
    return AIAnswer(text: 'Chapter hiện tại theo thư viện: ${context.currentChapter}.');
  }

  @override
  Future<AIAnswer> answerQuestion(AIContext context) async {
    final q = context.userQuestion ?? '';
    final asked = _requestedChapter(q);
    if (asked != null && !context.guard.allowsChapter(asked)) {
      return AIAnswer(text: context.guard.refusalMessage(), blocked: true);
    }
    return AIAnswer(text: _fromNotes(context, heading: 'Dựa trên phần bạn đã đọc'));
  }

  @override
  Future<AIAnswer> generateReadingSuggestion(AIContext context) async {
    return AIAnswer(
      text: 'Tiếp tục ${context.story} — Chapter ${context.currentChapter + 1}. '
          'Bạn đã đọc đến chapter ${context.spoilerBoundary}.',
    );
  }

  String _fromNotes(AIContext context, {required String heading}) {
    final notes = context.notes?.trim();
    if (notes == null || notes.isEmpty) {
      return '$heading: app chưa có nội dung chapter — chỉ có metadata. '
          'Ghi vài dòng Notes để tóm tắt chính xác hơn. Không bịa cốt truyện.';
    }
    return '$heading (tới chapter ${context.spoilerBoundary}): ${_clip(notes)}';
  }

  String _clip(String text) {
    final t = text.replaceAll('\n', ' ').trim();
    if (t.length <= 280) return t;
    return '${t.substring(0, 277)}...';
  }

  int? _requestedChapter(String question) {
    final match = RegExp(r'chapter\s+(\d+)|chap\s+(\d+)|chuong\s+(\d+)|chương\s+(\d+)', caseSensitive: false)
        .firstMatch(question);
    if (match == null) return null;
    for (var i = 1; i <= match.groupCount; i++) {
      final v = int.tryParse(match.group(i) ?? '');
      if (v != null) return v;
    }
    return null;
  }
}

/// OpenAI-compatible `/chat/completions`. Endpoint + key always come from Settings.
class CloudAIProvider implements AIProvider {
  CloudAIProvider(
      {required this.endpoint, this.apiKey, this.model, this.taskModel, http.Client? client})
      : _client = client ?? http.Client();

  final String endpoint;
  final String? apiKey;
  final String? model;
  final http.Client _client;

  /// Model riêng theo tác vụ ('summary' hoặc 'chat'); null/rỗng thì dùng [model].
  final Future<String?> Function(String task)? taskModel;

  @override
  String get id => 'cloud';

  @override
  Future<AIAnswer> generateSummary(AIContext context) => _complete(
        task: 'summary',
        system: _systemPrompt(context),
        user: 'Tóm tắt ngắn gọn những gì tôi đã đọc, chỉ dựa trên notes dưới đây. '
            'Không thêm tình tiết tôi chưa cung cấp.\n\nNotes: ${context.notes ?? '(trống)'}'
            '${_bookmarkBlock(context)}',
      );

  @override
  Future<AIAnswer> generateRecap(AIContext context) => _complete(
        task: 'summary',
        system: _systemPrompt(context),
        user: 'Viết đoạn recap 2-5 dòng trước khi đọc chapter ${context.currentChapter + 1}, '
            'dựa trên notes và danh sách nhân vật. Không bịa thêm sự kiện.\n\n'
            'Nhân vật: ${context.knownCharacterLines.isEmpty ? '(chưa có)' : context.knownCharacterLines.join('; ')}\n'
            'Notes: ${context.notes ?? '(trống)'}'
            '${_bookmarkBlock(context)}',
      );

  @override
  Future<AIAnswer> extractCharacters(AIContext context) => _complete(
        system: _systemPrompt(context),
        user: 'Từ notes dưới đây, liệt kê tên nhân vật (mỗi dòng một tên). '
            'Nếu không có, trả lời "Không tìm thấy".\n\n'
            'Notes: ${context.notes ?? '(trống)'}',
      );

  @override
  Future<AIAnswer> detectChapter(AIContext context) => _complete(
        system: _systemPrompt(context),
        user: 'Notes dưới đây có nhắc số chapter tôi đang đọc không? Trả lời ngắn.\n\n'
            'Notes: ${context.notes ?? '(trống)'}',
      );

  @override
  Future<AIAnswer> answerQuestion(AIContext context) async {
    final question = context.userQuestion ?? '';
    final asked = _requestedChapter(question);
    if (asked != null && !context.guard.allowsChapter(asked)) {
      return AIAnswer(text: context.guard.refusalMessage(), blocked: true, providerId: id);
    }
    return _complete(
        task: 'chat',
      system: '${_systemPrompt(context)} Nếu câu hỏi liên quan tới nội dung sau chapter '
          '${context.spoilerBoundary}, hãy từ chối trả lời thay vì đoán.',
      user: '$question\n\nNotes tôi đã ghi: ${context.notes ?? '(trống)'}${_bookmarkBlock(context)}',
    );
  }

  @override
  Future<AIAnswer> generateReadingSuggestion(AIContext context) => _complete(
        task: 'chat',
        system: _systemPrompt(context),
        user: 'Viết 1 câu ngắn gợi ý tôi tiếp tục đọc "${context.story}" từ chapter '
            '${context.currentChapter + 1}, thân thiện, tiếng Việt, không spoil.',
      );

  String _systemPrompt(AIContext context) =>
      'Bạn là trợ lý đọc truyện trong app quản lý danh sách đọc cá nhân. '
      'Người dùng đã đọc "${context.story}" tới chapter ${context.spoilerBoundary}. '
      'TUYỆT ĐỐI không mô tả, đoán, hay tiết lộ tình tiết sau chapter đó. '
      'Bạn không có nội dung chapter thật, chỉ có ghi chú người dùng. '
      'Trả lời ngắn gọn bằng tiếng Việt.';

  Future<AIAnswer> _complete(
      {required String system, required String user, String? task}) async {
    final key = apiKey?.trim() ?? '';
    final url = endpoint.trim();
    final override = task == null ? null : (await taskModel?.call(task))?.trim();
    final effectiveModel = (override == null || override.isEmpty ? model ?? '' : override).trim();
    if (key.isEmpty || url.isEmpty) {
      return const AIAnswer(
        text: 'Cloud AI chưa cấu hình. Thêm Endpoint / API Key / Model trong Cài đặt, hoặc dùng preset Groq.',
        providerId: 'cloud',
      );
    }
    if (effectiveModel.isEmpty || effectiveModel == 'on-device-notes') {
      return const AIAnswer(
        text: 'Thiếu tên Model trong Cài đặt (bấm "Lấy danh sách model đang hoạt động" để chọn, ví dụ openai/gpt-oss-20b hoặc gemini-2.5-flash).',
        providerId: 'cloud',
      );
    }
    try {
      http.Response? response;
      for (var attempt = 0; attempt < 2; attempt++) {
        response = await _client
            .post(
              Uri.parse(url),
              headers: {
                'Authorization': 'Bearer $key',
                'Content-Type': 'application/json',
              },
              body: jsonEncode({
                'model': effectiveModel,
                'messages': [
                  {'role': 'system', 'content': system},
                  {'role': 'user', 'content': user},
                ],
                'temperature': 0.3,
                'max_tokens': 400,
              }),
            )
            .timeout(const Duration(seconds: 18));
        if (response.statusCode == 429 || response.statusCode == 503) {
          await Future<void>.delayed(Duration(milliseconds: 400 * (attempt + 1)));
          continue;
        }
        break;
      }

      final res = response!;
      if (res.statusCode != 200) {
        return AIAnswer(
          text: 'Cloud AI lỗi (${res.statusCode}): ${_friendlyHttp(res.statusCode, res.body)}',
          providerId: id,
        );
      }
      final content = extractChatContent(utf8.decode(res.bodyBytes));
      if (content == null || content.trim().isEmpty) {
        return AIAnswer(
          text: 'Cloud AI không trả về nội dung. Phản hồi thô: ${_shorten(res.body)}',
          providerId: id,
        );
      }
      return AIAnswer(text: content.trim(), providerId: id);
    } catch (e) {
      return AIAnswer(text: 'Không gọi được Cloud AI: $e', providerId: id);
    }
  }

  String _friendlyHttp(int code, String body) {
    if (code == 401 || code == 403) return 'API key không hợp lệ hoặc bị từ chối.';
    if (code == 404) return 'Sai endpoint hoặc model không tồn tại.';
    if (code == 429) return 'Hết hạn mức tạm thời. Đợi vài giây rồi thử lại.';
    return _shorten(body);
  }

  String _shorten(String s) => s.length > 200 ? '${s.substring(0, 200)}...' : s;

  int? _requestedChapter(String question) {
    final match = RegExp(r'chapter\s+(\d+)|chap\s+(\d+)|chuong\s+(\d+)|chương\s+(\d+)', caseSensitive: false)
        .firstMatch(question);
    if (match == null) return null;
    for (var i = 1; i <= match.groupCount; i++) {
      final v = int.tryParse(match.group(i) ?? '');
      if (v != null) return v;
    }
    return null;
  }
}

String? extractChatContent(String rawBody) {
  try {
    final decoded = jsonDecode(rawBody);
    if (decoded is! Map) return null;
    final map = Map<String, dynamic>.from(decoded);

    final choices = map['choices'];
    if (choices is List && choices.isNotEmpty) {
      final first = choices.first;
      if (first is Map) {
        final message = first['message'];
        if (message is Map) {
          final extracted = _stringifyContent(message['content']);
          if (extracted != null) return extracted;
        }
        final text = first['text'];
        if (text is String && text.trim().isNotEmpty) return text;
      }
    }

    final candidates = map['candidates'];
    if (candidates is List && candidates.isNotEmpty) {
      final first = candidates.first;
      if (first is Map) {
        final content = first['content'];
        if (content is Map) {
          return _stringifyContent(content['parts']) ?? _stringifyContent(content['text']);
        }
      }
    }
  } catch (_) {
    return null;
  }
  return null;
}

String? _stringifyContent(Object? content) {
  if (content is String && content.trim().isNotEmpty) return content;
  if (content is List) {
    final buf = StringBuffer();
    for (final part in content) {
      if (part is String) {
        buf.write(part);
      } else if (part is Map) {
        final text = part['text'] ?? part['content'];
        if (text is String) buf.write(text);
      }
    }
    final joined = buf.toString().trim();
    return joined.isEmpty ? null : joined;
  }
  return null;
}

/// Bookmarked scenes as an extra block for cloud prompts ('' when there are none).
String _bookmarkBlock(AIContext context) {
  if (context.bookmarkLines.isEmpty) return '';
  return '\n\nCảnh tôi đã đánh dấu (mốc quan trọng, nằm trong phần đã đọc):\n'
      '${context.bookmarkLines.map((l) => '- $l').join('\n')}';
}

AIContext contextFromStory(
  Story story, {
  String? question,
  List<String> characters = const [],
  List<String> bookmarks = const [],
}) {
  final boundary = story.spoilerBoundary;
  final current = story.currentChapter ?? boundary;
  final read = [for (var i = 1; i <= boundary; i++) i];
  return AIContext(
    story: story.title,
    currentChapter: current,
    spoilerBoundary: boundary,
    readChapters: read,
    userQuestion: question,
    notes: story.notes,
    knownCharacterLines: characters,
    bookmarkLines: bookmarks,
  );
}