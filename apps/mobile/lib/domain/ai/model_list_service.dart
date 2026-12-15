import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class ModelListException implements Exception {
  ModelListException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Asks the provider which models are available to this API key right now.
///
/// Providers retire models regularly (Groq switched off `llama-3.1-8b-instant`
/// and `llama-3.3-70b-versatile` in August 2026), so a hard-coded name goes
/// stale. Every OpenAI-compatible provider (OpenAI, Groq, OpenRouter, Gemini's
/// compatibility layer) exposes `GET <base>/models`, where `<base>` is the
/// chat endpoint without its trailing `/chat/completions`.
Future<List<String>> fetchAvailableModels({
  required String endpoint,
  required String apiKey,
  http.Client? client,
}) async {
  final base = endpoint.trim().replaceFirst(RegExp(r'/chat/completions/?$'), '').replaceFirst(RegExp(r'/+$'), '');
  if (base.isEmpty) throw ModelListException('Chưa nhập Endpoint.');

  final httpClient = client ?? http.Client();
  try {
    final response = await httpClient.get(
      Uri.parse('$base/models'),
      headers: {'Authorization': 'Bearer ${apiKey.trim()}'},
    ).timeout(const Duration(seconds: 15));

    if (response.statusCode == 401 || response.statusCode == 403) {
      throw ModelListException('API Key bị từ chối (${response.statusCode}). Kiểm tra lại key.');
    }
    if (response.statusCode != 200) {
      throw ModelListException(
        'Nhà cung cấp trả lỗi ${response.statusCode} khi lấy danh sách model.',
      );
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    final data = decoded is Map<String, dynamic> ? decoded['data'] : null;
    if (data is! List) {
      throw ModelListException('Phản hồi không đúng định dạng danh sách model.');
    }

    final ids = <String>{};
    for (final item in data) {
      final id = item is Map ? item['id'] : null;
      if (id is! String || id.trim().isEmpty) continue;
      // Gemini lists "models/gemini-2.5-flash"; the chat API wants no prefix.
      final clean = id.trim().replaceFirst(RegExp(r'^models/'), '');
      if (_isNotForChat(clean)) continue;
      ids.add(clean);
    }
    final sorted = ids.toList()..sort();
    return sorted;
  } on ModelListException {
    rethrow;
  } on TimeoutException {
    throw ModelListException('Nhà cung cấp phản hồi quá lâu. Thử lại sau.');
  } catch (e) {
    throw ModelListException('Không lấy được danh sách model: $e');
  } finally {
    if (client == null) httpClient.close();
  }
}

/// Hides the speech / embedding / safety models that can't answer chat
/// requests, so the list only shows things you can actually pick.
bool _isNotForChat(String id) {
  final n = id.toLowerCase();
  const skip = [
    'whisper',
    'tts',
    'embed',
    'guard',
    'moderation',
    'orpheus',
    'transcribe',
    'dall-e',
    'image',
    'rerank',
  ];
  return skip.any(n.contains);
}