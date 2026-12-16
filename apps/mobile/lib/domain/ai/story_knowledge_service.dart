import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class AICharacter {
  const AICharacter({
    required this.name,
    this.aliases = const [],
    this.role = 'minor',
    this.personality,
    this.relationships,
    this.description,
    this.age,
    this.appearance,
    this.firstAppearance,
  });

  final String name;
  final List<String> aliases;

  /// 'main', 'supporting' or 'minor'.
  final String role;
  final String? personality;
  final String? relationships;
  final String? description;
  final String? age;
  final String? appearance;
  final int? firstAppearance;
}

class CharacterGenerationResult {
  const CharacterGenerationResult({
    this.characters = const [],
    this.known = true,
    this.note,
  });

  final List<AICharacter> characters;

  /// False when the model said it doesn't actually know this series. We then
  /// add nothing rather than let it invent characters.
  final bool known;
  final String? note;
}

class KnowledgeException implements Exception {
  KnowledgeException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Talks to the user's own OpenAI-compatible Cloud AI endpoint (the same
/// Endpoint / API Key / Model as in Settings).
///
/// Everything here starts from the series' TITLE. The user's personal notes
/// are never sent: a character sheet can't be built from a few lines of
/// notes (and the notes imported from Notion only contain "Category: Manga",
/// the Notion page link, etc.).
///
/// To keep it honest the model is told the series is BL, told to say
/// "I don't know this series" instead of inventing, and — when a character
/// database already listed the cast — handed those verified names to enrich
/// rather than guess.
class StoryKnowledgeService {
  StoryKnowledgeService({
    required this.endpoint,
    required this.apiKey,
    required this.model,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String endpoint;
  final String apiKey;
  final String model;
  final http.Client _client;

  bool get isConfigured =>
      endpoint.trim().isNotEmpty && apiKey.trim().isNotEmpty && model.trim().isNotEmpty;

  Future<CharacterGenerationResult> generateCharacters({
    required String title,
    List<String> otherTitles = const [],
    String? author,
    List<String> tags = const [],
    String? synopsis,
    List<String> verifiedCharacters = const [],
    required int readUpTo,
    required bool allowSpoilers,
  }) async {
    const system = 'Bạn là chuyên gia về manga, manhwa, manhua và danmei, đặc biệt là thể loại '
        'BL (boys\' love). Nhiệm vụ: lập hồ sơ nhân vật cho một bộ truyện dựa trên HIỂU BIẾT '
        'THỰC SỰ của bạn về bộ này và các thông tin được cung cấp. Bộ truyện này LUÔN thuộc '
        'thể loại BL (boys\' love / danmei): nếu có nhiều tác phẩm trùng tên, chỉ xét tác '
        'phẩm BL.\n'
        'QUY TẮC BẮT BUỘC:\n'
        '1. Chỉ nêu những gì bạn thực sự biết hoặc có trong thông tin được cung cấp. Tuyệt đối '
        'không bịa tên nhân vật, tính cách hay mối quan hệ.\n'
        '2. Nếu bạn không nhận ra bộ truyện này và thông tin cung cấp không đủ để biết nhân vật, '
        'hãy trả "known": false cùng danh sách rỗng và giải thích ngắn trong "note". Nói không '
        'biết tốt hơn nhiều so với đoán.\n'
        '3. Tên nhân vật viết theo cách phổ biến nhất của bộ truyện; các tên/biệt danh khác đặt '
        'trong "aliases".\n'
        '4. Chỉ trả về MỘT đối tượng JSON hợp lệ, không markdown, không chữ nào bên ngoài JSON.';

    final spoilerRule = allowSpoilers
        ? 'Người dùng ĐÃ đồng ý xem spoiler: có thể nêu đầy đủ, kể cả diễn biến và quan hệ về sau.'
        : 'KHÔNG ĐƯỢC SPOILER. Người dùng mới đọc tới chapter $readUpTo. Chỉ dùng thông tin về '
            'nhân vật và quan hệ đã xuất hiện tới hết chapter $readUpTo. Nếu $readUpTo bằng 0 '
            'hoặc không rõ, chỉ nêu các nhân vật chính ở phần mở đầu và quan hệ ban đầu của họ. '
            'Không nhắc tới bất kỳ bí mật, bước ngoặt hay kết cục nào sau mốc đó.';

    final buf = StringBuffer()
      ..writeln('Bộ truyện (BL): $title');
    if (otherTitles.isNotEmpty) buf.writeln('Tên khác: ${otherTitles.join(' | ')}');
    if (author != null && author.trim().isNotEmpty) buf.writeln('Tác giả: ${author.trim()}');
    if (tags.isNotEmpty) buf.writeln('Thể loại/tag: ${tags.join(', ')}');
    if (synopsis != null && synopsis.trim().isNotEmpty) {
      buf.writeln('Tóm tắt (nguồn AniList/MyAnimeList): ${_clip(synopsis, 1500)}');
    }
    if (verifiedCharacters.isNotEmpty) {
      buf
        ..writeln('Nhân vật ĐÃ XÁC MINH từ cơ sở dữ liệu AniList/MyAnimeList (tên chính xác):')
        ..writeln(verifiedCharacters.map((c) => '- $c').join('\n'))
        ..writeln('Hãy dùng ĐÚNG các tên này và bổ sung tính cách, mối quan hệ, mô tả cho từng '
            'người. Chỉ thêm nhân vật khác nếu bạn thực sự biết họ thuộc bộ này.');
    }
    buf
      ..writeln()
      ..writeln(spoilerRule)
      ..writeln()
      ..writeln('Hãy liệt kê TẤT CẢ nhân vật đáng kể (nhân vật chính, rồi nhân vật phụ; tối đa 14 '
          'người). Với mỗi nhân vật cung cấp:')
      ..writeln('- "name": tên')
      ..writeln('- "aliases": mảng các tên/biệt danh khác (có thể rỗng)')
      ..writeln('- "role": "main" (nhân vật chính) | "supporting" (nhân vật phụ quan trọng) | '
          '"minor" (phụ khác)')
      ..writeln('- "personality": tính cách, 1-3 câu')
      ..writeln('- "relationships": mối quan hệ với các nhân vật khác, nêu rõ TÊN từng người')
      ..writeln('- "description": xuất thân / vai trò trong truyện, tối đa 2 câu')
      ..writeln('- "age": tuổi (có thể là khoảng, ví dụ "28" hoặc "khoảng 30"), không biết thì null')
      ..writeln('- "appearance": ngoại hình, 1-2 câu')
      ..writeln('- "firstAppearance": số chapter xuất hiện đầu tiên nếu bạn biết, không thì null')
      ..writeln()
      ..writeln('Định dạng:')
      ..writeln('{"known": true, "confidence": "high|medium|low", "note": "ghi chú ngắn nếu cần", '
          '"characters": [ { ... } ]}')
      ..writeln('Viết nội dung bằng tiếng Việt có dấu.');

    final text = await _chat(system: system, user: buf.toString());
    final json = _decodeJsonObject(text);
    if (json == null) {
      throw KnowledgeException(
        'AI trả về dữ liệu không đọc được (có thể bị cắt giữa chừng). Hãy thử lại.',
      );
    }

    final known = json['known'] != false;
    final note = (json['note'] as String?)?.trim();
    final characters = <AICharacter>[];
    for (final raw in (json['characters'] as List?) ?? const []) {
      if (raw is! Map) continue;
      final name = (raw['name'] as String?)?.trim();
      if (name == null || name.isEmpty) continue;
      characters.add(
        AICharacter(
          name: name,
          aliases: [
            for (final a in (raw['aliases'] as List?) ?? const [])
              if (a is String && a.trim().isNotEmpty) a.trim(),
          ],
          role: _normalizeRole(raw['role']),
          personality: _text(raw['personality']),
          relationships: _text(raw['relationships']),
          description: _text(raw['description']),
          age: _text(raw['age'] is num ? '${raw['age']}' : raw['age']),
          appearance: _text(raw['appearance']),
          firstAppearance: (raw['firstAppearance'] as num?)?.toInt(),
        ),
      );
    }
    return CharacterGenerationResult(
      characters: characters,
      known: known && characters.isNotEmpty,
      note: note == null || note.isEmpty ? null : note,
    );
  }

  /// Other names of the same series (original-language title, romanization,
  /// official English title) for cover / database search. Empty when the
  /// model doesn't recognise the series.
  Future<List<String>> alternateTitles({
    required String title,
    List<String> tags = const [],
    String? author,
  }) async {
    const system = 'Bạn giúp tìm tên gốc của truyện tranh BL (manga, manhwa, manhua, danmei). '
        'Chỉ nêu tên bạn chắc chắn là của CHÍNH bộ này. Không đoán. '
        'Chỉ trả về một đối tượng JSON hợp lệ, không chữ nào bên ngoài JSON.';
    final buf = StringBuffer()
      ..writeln('Tên bộ truyện BL (có thể là bản dịch/tên fan Việt hoặc tên tiếng Anh): $title');
    if (author != null && author.trim().isNotEmpty) buf.writeln('Tác giả: ${author.trim()}');
    if (tags.isNotEmpty) buf.writeln('Thể loại/tag: ${tags.join(', ')}');
    buf
      ..writeln()
      ..writeln('Hãy đưa tối đa 6 tên khác của bộ này: tên gốc viết bằng chữ gốc (Hàn/Trung/Nhật), '
          'phiên âm Latin (romanization) và tên tiếng Anh chính thức nếu có.')
      ..writeln('Nếu không nhận ra bộ này, trả mảng rỗng.')
      ..writeln('Định dạng: {"titles": ["...", "..."]}');

    final text = await _chat(
      system: system,
      user: buf.toString(),
      timeout: const Duration(seconds: 40),
    );
    final json = _decodeJsonObject(text);
    final out = <String>[];
    for (final t in (json?['titles'] as List?) ?? const []) {
      if (t is String && t.trim().isNotEmpty && !out.contains(t.trim())) out.add(t.trim());
    }
    return out.take(6).toList();
  }

  // ------------------------------------------------------------------ http

  Future<String> _chat({
    required String system,
    required String user,
    Duration timeout = const Duration(seconds: 90),
  }) async {
    if (!isConfigured) {
      throw KnowledgeException(
        'Chưa cấu hình Cloud AI. Vào Cài đặt → bật "Cho phép xử lý bằng Cloud AI" rồi điền '
        'Endpoint, API Key và Model.',
      );
    }

    final http.Response response;
    try {
      response = await _client
          .post(
            Uri.parse(endpoint.trim()),
            headers: {
              'Authorization': 'Bearer ${apiKey.trim()}',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'model': model.trim(),
              'messages': [
                {'role': 'system', 'content': system},
                {'role': 'user', 'content': user},
              ],
              'temperature': 0.3,
            }),
          )
          .timeout(timeout);
    } on TimeoutException {
      throw KnowledgeException('AI phản hồi quá lâu (hết ${timeout.inSeconds} giây). Hãy thử lại.');
    } catch (e) {
      throw KnowledgeException('Không kết nối được tới AI: $e');
    }

    final body = utf8.decode(response.bodyBytes);
    if (response.statusCode != 200) {
      final lower = body.toLowerCase();
      if (lower.contains('model_not_found') ||
          (response.statusCode == 404 && lower.contains('model'))) {
        throw KnowledgeException(
          'Model "${model.trim()}" không còn tồn tại hoặc tài khoản của bạn không có quyền dùng '
          '(nhà cung cấp hay ngừng các model cũ). Vào Cài đặt → Cloud AI, bấm "Lấy danh sách '
          'model đang hoạt động" rồi chọn một model.',
        );
      }
      if (response.statusCode == 401 || response.statusCode == 403) {
        throw KnowledgeException(
          'API Key bị từ chối (${response.statusCode}). Kiểm tra lại key trong Cài đặt → Cloud AI.',
        );
      }
      if (response.statusCode == 429) {
        throw KnowledgeException(
          'AI báo quá giới hạn lượt gọi (429). Đợi một lúc rồi thử lại, hoặc đổi model.',
        );
      }
      throw KnowledgeException('AI báo lỗi (${response.statusCode}): ${_clip(body, 240)}');
    }

    try {
      final decoded = jsonDecode(body) as Map<String, dynamic>;
      final choices = decoded['choices'] as List?;
      final message =
          (choices != null && choices.isNotEmpty) ? (choices.first as Map)['message'] as Map? : null;
      final content = message?['content'];
      if (content is String && content.trim().isNotEmpty) return content;
    } catch (_) {}
    throw KnowledgeException('AI không trả về nội dung. Phản hồi thô: ${_clip(body, 240)}');
  }

  // --------------------------------------------------------------- helpers

  Map<String, dynamic>? _decodeJsonObject(String text) {
    var t = text.trim();
    t = t.replaceFirst(RegExp(r'^```[a-zA-Z]*\s*'), '').replaceFirst(RegExp(r'```\s*$'), '').trim();
    final start = t.indexOf('{');
    final end = t.lastIndexOf('}');
    if (start < 0 || end <= start) return null;
    try {
      final value = jsonDecode(t.substring(start, end + 1));
      return value is Map<String, dynamic> ? value : null;
    } catch (_) {
      return null;
    }
  }

  String _normalizeRole(Object? raw) {
    final r = (raw is String ? raw : '').toLowerCase().trim();
    if (r == 'main' || r.contains('chính')) return 'main';
    if (r == 'supporting' || r.contains('phụ')) return 'supporting';
    return 'minor';
  }

  String? _text(Object? raw) {
    if (raw is! String) return null;
    final t = raw.trim();
    return t.isEmpty ? null : t;
  }

  String _clip(String s, int max) => s.length <= max ? s : '${s.substring(0, max)}…';

  void dispose() => _client.close();
}