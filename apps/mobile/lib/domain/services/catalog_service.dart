import 'dart:convert';

import 'package:http/http.dart' as http;

import '../notion/notion_oauth_service.dart';

class CatalogItem {
  const CatalogItem(this.title, this.author, this.genres, this.chapters, this.cover, this.url);

  final String title;
  final String? author, cover, url;
  final List<String> genres;
  final int? chapters;
}

Future<List<CatalogItem>> fetchCatalog() async {
  final base = kNotionOAuthWorkerUrl.replaceAll(RegExp(r'/+$'), '');
  final res = await http.get(Uri.parse('$base/catalog')).timeout(const Duration(seconds: 40));
  final body = utf8.decode(res.bodyBytes);
  if (res.statusCode != 200) throw Exception('Danh mục chưa sẵn sàng (${res.statusCode}).');
  return [
    for (final m in (jsonDecode(body)['items'] as List))
      CatalogItem(
        m['title'] as String,
        m['author'] as String?,
        (m['genres'] as List).cast<String>(),
        (m['chapters'] as num?)?.toInt(),
        m['cover'] as String?,
        m['url'] as String?,
      ),
  ];
}
