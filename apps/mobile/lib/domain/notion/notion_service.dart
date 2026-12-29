import 'dart:convert';

import 'package:http/http.dart' as http;

import 'notion_models.dart';

class NotionApiException implements Exception {
  NotionApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'NotionApiException($statusCode): $message';
}

class NotionService {
  NotionService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _apiVersion = '2022-06-28';
  static const _base = 'https://api.notion.com/v1';

  /// Fetches every row of [databaseId], following pagination until
  /// Notion reports no more pages.
  Future<List<NotionRow>> queryDatabase({
    required String token,
    required String databaseId,
  }) async {
    final rows = <NotionRow>[];
    String? cursor;
    do {
      final uri = Uri.parse('$_base/databases/$databaseId/query');
      final response = await _client.post(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Notion-Version': _apiVersion,
          'Content-Type': 'application/json',
        },
        body: jsonEncode(<String, dynamic>{
          'page_size': 100,
          // Notion rejects an explicit null; omit it on the first page.
          'start_cursor': ?cursor,
        }),
      );
      if (response.statusCode != 200) {
        throw NotionApiException(response.statusCode, _extractError(response.body));
      }
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final results = decoded['results'] as List? ?? const [];
      for (final r in results) {
        rows.add(_parseRow(r as Map<String, dynamic>));
      }
      final hasMore = decoded['has_more'] as bool? ?? false;
      cursor = hasMore ? decoded['next_cursor'] as String? : null;
    } while (cursor != null);
    return rows;
  }

  /// Liệt kê mọi database mà token này được cấp quyền truy cập (kể cả
  /// database nằm bên trong một trang mà người dùng đã chia sẻ).
  Future<List<NotionDatabaseInfo>> searchDatabases({required String token}) async {
    final found = <NotionDatabaseInfo>[];
    String? cursor;
    do {
      final response = await _client.post(
        Uri.parse('$_base/search'),
        headers: {
          'Authorization': 'Bearer $token',
          'Notion-Version': _apiVersion,
          'Content-Type': 'application/json',
        },
        body: jsonEncode(<String, dynamic>{
          'filter': {'property': 'object', 'value': 'database'},
          'sort': {'direction': 'descending', 'timestamp': 'last_edited_time'},
          'page_size': 100,
          'start_cursor': ?cursor,
        }),
      );
      if (response.statusCode != 200) {
        throw NotionApiException(response.statusCode, _extractError(response.body));
      }
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      for (final r in decoded['results'] as List? ?? const []) {
        final db = r as Map<String, dynamic>;
        final id = db['id'] as String?;
        if (id == null) continue;
        final props = db['properties'] as Map<String, dynamic>? ?? const {};
        found.add(NotionDatabaseInfo(
          id: id,
          title: _richTextToString(db['title'] as List?) ?? 'Database không tên',
          url: db['url'] as String?,
          lastEdited: DateTime.tryParse(db['last_edited_time'] as String? ?? ''),
          propertyNames: props.keys.toList(),
        ));
      }
      final hasMore = decoded['has_more'] as bool? ?? false;
      cursor = hasMore ? decoded['next_cursor'] as String? : null;
    } while (cursor != null);
    return found;
  }

  String _extractError(String body) {
    try {
      final decoded = jsonDecode(body) as Map<String, dynamic>;
      return decoded['message'] as String? ?? body;
    } catch (_) {
      return body;
    }
  }

  NotionRow _parseRow(Map<String, dynamic> page) {
    final props = <String, dynamic>{};
    final rawProps = page['properties'] as Map<String, dynamic>? ?? {};
    for (final entry in rawProps.entries) {
      props[entry.key] = _parsePropertyValue(entry.value as Map<String, dynamic>);
    }
    return NotionRow(
      pageId: page['id'] as String? ?? '',
      pageUrl: page['url'] as String? ?? '',
      properties: props,
      lastEdited: DateTime.tryParse(page['last_edited_time'] as String? ?? ''),
    );
  }

  dynamic _parsePropertyValue(Map<String, dynamic> prop) {
    final type = prop['type'] as String?;
    switch (type) {
      case 'title':
        return _richTextToString(prop['title'] as List?);
      case 'rich_text':
        return _richTextToString(prop['rich_text'] as List?);
      case 'select':
        final select = prop['select'] as Map<String, dynamic>?;
        return select?['name'] as String?;
      case 'status':
        final status = prop['status'] as Map<String, dynamic>?;
        return status?['name'] as String?;
      case 'multi_select':
        final list = prop['multi_select'] as List? ?? const [];
        return list
            .map((e) => (e as Map<String, dynamic>)['name'] as String?)
            .whereType<String>()
            .toList();
      case 'number':
        return prop['number'];
      case 'checkbox':
        return prop['checkbox'];
      case 'url':
        return prop['url'];
      case 'date':
        final date = prop['date'] as Map<String, dynamic>?;
        return date?['start'] as String?;
      case 'formula':
        final formula = prop['formula'] as Map<String, dynamic>?;
        final formulaType = formula?['type'] as String?;
        return formulaType == null ? null : formula?[formulaType];
      default:
        return null;
    }
  }

  String? _richTextToString(List? richText) {
    if (richText == null || richText.isEmpty) return null;
    final buffer = StringBuffer();
    for (final item in richText) {
      final map = item as Map<String, dynamic>;
      buffer.write(map['plain_text'] as String? ?? '');
    }
    final text = buffer.toString().trim();
    return text.isEmpty ? null : text;
  }

  Future<Map<String, String>> retrievePropertyTypes({
    required String token,
    required String databaseId,
  }) async {
    final uri = Uri.parse('$_base/databases/$databaseId');
    final response = await _client.get(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Notion-Version': _apiVersion,
      },
    );
    if (response.statusCode != 200) {
      throw NotionApiException(response.statusCode, _extractError(response.body));
    }
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final props = decoded['properties'] as Map<String, dynamic>? ?? {};
    return {
      for (final e in props.entries)
        e.key: ((e.value as Map<String, dynamic>)['type'] as String?) ?? 'unknown',
    };
  }

  /// Tạo thêm cột kiểu URL trong database để có chỗ lưu link đọc.
  Future<void> createUrlProperty({
    required String token,
    required String databaseId,
    required String name,
  }) async {
    final response = await _client.patch(
      Uri.parse('$_base/databases/$databaseId'),
      headers: {
        'Authorization': 'Bearer $token',
        'Notion-Version': _apiVersion,
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'properties': {
          name: {'url': <String, dynamic>{}},
        },
      }),
    );
    if (response.statusCode != 200) {
      throw NotionApiException(response.statusCode, _extractError(response.body));
    }
  }

  Future<Map<String, dynamic>> _postJson(
      String token, String path, Map<String, dynamic> body) async {
    final response = await _client.post(
      Uri.parse('$_base/$path'),
      headers: {
        'Authorization': 'Bearer $token',
        'Notion-Version': _apiVersion,
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    );
    if (response.statusCode != 200) {
      throw NotionApiException(response.statusCode, _extractError(response.body));
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  /// Tạo database truyện trống cho người dùng mới. Nằm trong trang họ đã cấp
  /// quyền; không có trang nào thì tạo một trang riêng tư tên Readscape.
  Future<NotionDatabaseInfo> createLibraryDatabase({required String token}) async {
    List<Map<String, dynamic>> text(String t) => [
          {
            'type': 'text',
            'text': {'content': t},
          },
        ];
    final found = await _postJson(token, 'search', {
      'filter': {'property': 'object', 'value': 'page'},
      'page_size': 50,
    });
    String? parent;
    for (final p in (found['results'] as List).cast<Map<String, dynamic>>()) {
      final type = p['parent']?['type'];
      if (type == 'workspace' || type == 'page_id') {
        parent = p['id'] as String;
        break;
      }
    }
    parent ??= (await _postJson(token, 'pages', {
      'parent': {'type': 'workspace', 'workspace': true},
      'properties': {
        'title': {'title': text('Readscape')},
      },
    }))['id'] as String;

    final database = await _postJson(token, 'databases', {
      'parent': {'type': 'page_id', 'page_id': parent},
      'title': text('Truyện của tôi'),
      'properties': {
        'Title': {'title': {}},
        'Status': {'select': {}},
        'Chapters': {'number': {}},
        'URL': {'url': {}},
        'Category': {'select': {}},
        'Genres': {'multi_select': {}},
      },
    });
    return NotionDatabaseInfo(id: database['id'] as String, title: 'Truyện của tôi');
  }

  /// Tạo một dòng mới trong database, trả về id của trang.
  Future<String> createPage({
    required String token,
    required String databaseId,
    required Map<String, dynamic> properties,
  }) async {
    final response = await _client.post(
      Uri.parse('$_base/pages'),
      headers: {
        'Authorization': 'Bearer $token',
        'Notion-Version': _apiVersion,
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'parent': {'database_id': databaseId},
        'properties': properties,
      }),
    );
    if (response.statusCode != 200) {
      throw NotionApiException(response.statusCode, _extractError(response.body));
    }
    return (jsonDecode(response.body) as Map<String, dynamic>)['id'] as String;
  }

  /// Updates only the given properties on an existing page. Does not send page body/HTML.
  Future<void> updatePageProperties({
    required String token,
    required String pageId,
    required Map<String, dynamic> properties,
  }) async {
    final uri = Uri.parse('$_base/pages/$pageId');
    final response = await _client.patch(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Notion-Version': _apiVersion,
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'properties': properties}),
    );
    if (response.statusCode != 200) {
      throw NotionApiException(response.statusCode, _extractError(response.body));
    }
  }

  void dispose() => _client.close();
}