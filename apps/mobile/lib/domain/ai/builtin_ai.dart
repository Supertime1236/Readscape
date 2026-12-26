import '../models/records.dart';
import '../notion/notion_oauth_service.dart';

/// Tên model nội bộ. Worker tự chọn model thật, app không cần biết.
const String kBuiltinAiModel = 'readscape-free';

/// Chuỗi bí mật gửi kèm khi gọi AI dựng sẵn. Phải trùng secret `APP_TOKEN` trên Worker.
/// Truyền lúc build: `--dart-define=READSCAPE_AI_TOKEN=...`.
/// Để trống thì AI dựng sẵn bị tắt (app dùng AI trên máy hoặc key riêng của người dùng).
///
/// Lưu ý: chuỗi này nằm trong file APK nên người có công cụ vẫn lấy ra được. Nó chỉ chặn
/// người lạ gọi bừa; giới hạn tần suất trên Worker mới là lớp chặn chính.
const String kBuiltinAiToken = String.fromEnvironment('READSCAPE_AI_TOKEN');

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

bool get builtinAiAvailable => kBuiltinAiToken.isNotEmpty && builtinAiEndpoint.isNotEmpty;

/// Dùng endpoint + key riêng của người dùng nếu họ đã nhập, ngược lại dùng AI dựng sẵn
/// (nếu bản build này có token). Không có cả hai thì trả cấu hình rỗng: `AIService`
/// sẽ tự rơi về AI trên máy.
EffectiveAi effectiveAi(UserSettings? s) {
  final endpoint = (s?.cloudAiEndpoint ?? '').trim();
  final key = (s?.cloudAiKey ?? '').trim();
  if (endpoint.isNotEmpty && key.isNotEmpty) {
    return EffectiveAi(endpoint: endpoint, apiKey: key, model: s?.aiModel ?? '');
  }
  if (!builtinAiAvailable) {
    return const EffectiveAi(endpoint: '', apiKey: '', model: '');
  }
  return EffectiveAi(endpoint: builtinAiEndpoint, apiKey: kBuiltinAiToken, model: kBuiltinAiModel);
}
