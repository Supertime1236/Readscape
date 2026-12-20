import '../models/records.dart';
import '../notion/notion_oauth_service.dart';

/// Tên model nội bộ. Worker tự chọn model thật, app không cần biết.
const String kBuiltinAiModel = 'readscape-free';

class EffectiveAi {
  const EffectiveAi({required this.endpoint, required this.apiKey, required this.model});

  final String endpoint;
  final String apiKey;
  final String model;
}

/// AI dựng sẵn chạy qua Cloudflare Worker (cùng Worker đăng nhập Notion),
/// người dùng không phải nhập endpoint hay key.
String get builtinAiEndpoint {
  final worker = kNotionOAuthWorkerUrl.replaceAll(RegExp(r'/+$'), '');
  return worker.isEmpty ? '' : '$worker/v1/chat/completions';
}

/// Dùng endpoint + key riêng của người dùng nếu họ đã nhập, ngược lại dùng AI dựng sẵn.
EffectiveAi effectiveAi(UserSettings? s) {
  final endpoint = (s?.cloudAiEndpoint ?? '').trim();
  final key = (s?.cloudAiKey ?? '').trim();
  if (endpoint.isNotEmpty && key.isNotEmpty) {
    return EffectiveAi(endpoint: endpoint, apiKey: key, model: s?.aiModel ?? '');
  }
  return EffectiveAi(endpoint: builtinAiEndpoint, apiKey: 'builtin', model: kBuiltinAiModel);
}