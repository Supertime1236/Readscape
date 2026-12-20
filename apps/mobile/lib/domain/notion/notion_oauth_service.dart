import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import 'notion_service.dart';

/// Hai giá trị này KHÔNG phải bí mật, có thể ghi thẳng vào code:
///  - Client ID: lấy ở trang cấu hình public integration trên Notion.
///  - URL của Cloudflare Worker (xem thư mục worker/notion-oauth), không có dấu "/" ở cuối.
/// `client_secret` chỉ nằm trên Worker, tuyệt đối không đưa vào app.
const String kNotionClientId = String.fromEnvironment(
  'NOTION_CLIENT_ID',
  defaultValue: '43cd872b-594c-81f9-8f6c-0037d80a73aa',
);
const String kNotionOAuthWorkerUrl = String.fromEnvironment(
  'NOTION_OAUTH_WORKER_URL',
  defaultValue: 'https://readscape-oauth.anhkhoa1572.workers.dev',
);

class NotionOAuthResult {
  const NotionOAuthResult({required this.accessToken, this.workspaceName});

  final String accessToken;
  final String? workspaceName;
}

class NotionOAuthService {
  NotionOAuthService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  String get _worker => kNotionOAuthWorkerUrl.replaceAll(RegExp(r'/+$'), '');

  bool get isConfigured => kNotionClientId.isNotEmpty && _worker.isNotEmpty;

  /// Trang cấp quyền của Notion. Notion sẽ chuyển hướng về Worker (`/callback`),
  /// Worker mở lại app qua `blreader://notion-auth?code=...&state=...`.
  Uri authorizeUri(String state) {
    return Uri.https('api.notion.com', '/v1/oauth/authorize', {
      'client_id': kNotionClientId,
      'response_type': 'code',
      'owner': 'user',
      'redirect_uri': '$_worker/callback',
      'state': state,
    });
  }

  /// Gửi `code` cho Worker để đổi lấy token (Worker giữ client_secret).
  Future<NotionOAuthResult> exchangeCode(String code) async {
    final response = await _client.post(
      Uri.parse('$_worker/token'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'code': code}),
    );
    Map<String, dynamic> body = const {};
    try {
      body = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {}
    if (response.statusCode != 200) {
      throw NotionApiException(
        response.statusCode,
        body['message'] as String? ?? response.body,
      );
    }
    final token = body['access_token'] as String?;
    if (token == null || token.isEmpty) {
      throw NotionApiException(500, 'Notion không trả về token.');
    }
    return NotionOAuthResult(
      accessToken: token,
      workspaceName: body['workspace_name'] as String?,
    );
  }

  void dispose() => _client.close();
}

final notionOAuthServiceProvider = Provider<NotionOAuthService>((ref) {
  final service = NotionOAuthService();
  ref.onDispose(service.dispose);
  return service;
});