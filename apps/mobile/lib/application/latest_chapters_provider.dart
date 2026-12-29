import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import 'reading_taste.dart';

class LatestChapter {
  const LatestChapter({
    required this.title,
    required this.chapter,
    required this.language,
    required this.time,
    required this.url,
    this.imageUrl,
  });

  final String title, language, url;
  final String? chapter, imageUrl;

  /// Giờ chap đọc được trên MangaDex, đã đổi sang giờ máy.
  final DateTime time;
}

Future<List<dynamic>> _get(String path, Map<String, dynamic> query) async {
  final res = await http.get(
    Uri.https('api.mangadex.org', path, query),
    headers: {'User-Agent': 'Readscape/1.0'},
  ).timeout(const Duration(seconds: 12));
  if (res.statusCode != 200) return const [];
  return (jsonDecode(utf8.decode(res.bodyBytes))['data'] as List?) ?? const [];
}

/// Truyện hợp sở thích vừa có chap mới (bản Anh/Việt trên MangaDex). Lỗi thì rỗng.
final latestChaptersProvider = FutureProvider<List<LatestChapter>>((ref) async {
  final taste = await ref.watch(tasteProvider.future) ?? const ReadingTaste();
  // Tự lấy lại sau 30 phút.
  final timer = Timer(const Duration(minutes: 30), ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  try {
    String name(dynamic tag) => '${tag['attributes']['name']['en']}';
    final ids = {for (final t in await _get('/manga/tag', {})) name(t): '${t['id']}'};
    final wanted = {for (final e in taste.elements) tasteElements[e]!};
    final manga = <dynamic>[];
    for (final kind in taste.kinds) {
      final tag = ids[tasteKinds[kind]];
      if (tag == null) continue;
      final found = await _get('/manga', {
        'limit': '40',
        'includedTags[]': tag,
        if (kind == 'BG') 'excludedTags[]': [ids["Boys' Love"]!, ids["Girls' Love"]!],
        'originalLanguage[]': [for (final o in taste.origins) tasteOrigins[o]!.$2],
        'availableTranslatedLanguage[]': ['en', 'vi'],
        'order[latestUploadedChapter]': 'desc',
        'includes[]': 'cover_art',
      });
      manga.addAll(found
          .where((m) =>
              wanted.isEmpty ||
              (m['attributes']['tags'] as List).any((t) => wanted.contains(name(t))))
          .take(10));
    }
    // id chap mới nhất -> truyện
    final byChapter = <String, Map<String, dynamic>>{
      for (final m in manga.cast<Map<String, dynamic>>())
        if (m['attributes']?['latestUploadedChapter'] case final String id) id: m,
    };
    if (byChapter.isEmpty) return const [];
    final chapters = await _get('/chapter', {'ids[]': byChapter.keys, 'limit': '${byChapter.length}'});

    final out = <LatestChapter>[];
    for (final c in chapters.cast<Map<String, dynamic>>()) {
      final m = byChapter[c['id']];
      final attr = c['attributes'] as Map<String, dynamic>;
      final time = DateTime.tryParse('${attr['readableAt']}');
      if (m == null || time == null) continue;
      final titles = m['attributes']['title'] as Map<String, dynamic>;
      String? file;
      for (final r in (m['relationships'] as List).cast<Map<String, dynamic>>()) {
        if (r['type'] == 'cover_art') file = r['attributes']?['fileName'] as String?;
      }
      out.add(LatestChapter(
        title: '${titles['en'] ?? titles.values.firstOrNull ?? '?'}',
        chapter: attr['chapter'] as String?,
        language: '${attr['translatedLanguage']}'.toUpperCase(),
        time: time.toLocal(),
        url: 'https://mangadex.org/chapter/${c['id']}',
        imageUrl: file == null
            ? null
            : 'https://uploads.mangadex.org/covers/${m['id']}/$file.256.jpg',
      ));
    }
    return out..sort((a, b) => b.time.compareTo(a.time));
  } catch (_) {
    return const [];
  }
});