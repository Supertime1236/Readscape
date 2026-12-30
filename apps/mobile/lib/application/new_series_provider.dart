import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import 'reading_taste.dart';

class NewSeries {
  const NewSeries({required this.title, this.imageUrl, this.genres = const [], this.url});

  final String title;
  final String? imageUrl;
  final List<String> genres;
  final String? url;
}

/// Truyện mới theo sở thích, lấy từ AniList. Lỗi mạng thì rỗng, Home ẩn mục này.
final newSeriesProvider = FutureProvider<List<NewSeries>>((ref) async {
  final taste = await ref.watch(tasteProvider.future) ?? const ReadingTaste();
  final timer = Timer(const Duration(minutes: 2), ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  final genres = [for (final e in taste.elements) tasteElements[e]!];
  // Một request, mỗi cặp dòng × nước là một truy vấn con.
  final queries = <(String, String)>[];
  for (final kind in taste.kinds) {
    for (final origin in taste.origins) {
      final filter = [
        'type: MANGA',
        'countryOfOrigin: "${tasteOrigins[origin]!.$1}"',
        'status: RELEASING',
        'sort: START_DATE_DESC',
        if (kind == 'BL') 'tag: "Boys\' Love"',
        if (kind == 'GL') 'tag: "Yuri"',
        // BG: truyện tình cảm không gắn nhãn BL/GL.
        if (kind == 'BG') 'tag_not_in: ["Boys\' Love", "Yuri"]',
        if (genres.isNotEmpty) 'genre_in: ${jsonEncode(genres)}'
        else if (kind == 'BG') 'genre_in: ["Romance"]',
      ].join(', ');
      queries.add((kind, 'q${queries.length}: Page(perPage: 12) { media($filter) '
          '{ title { romaji english } coverImage { extraLarge large } genres siteUrl } }'));
    }
  }
  try {
    final res = await http
        .post(
          Uri.parse('https://graphql.anilist.co'),
          headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
          body: jsonEncode({'query': 'query { ${queries.map((q) => q.$2).join(' ')} }'}),
        )
        .timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) return const [];
    final data = (jsonDecode(res.body) as Map<String, dynamic>)['data'] as Map<String, dynamic>;
    final lists = <List<NewSeries>>[];
    for (var q = 0; q < queries.length; q++) {
      final out = <NewSeries>[];
      for (final m in (data['q$q']?['media'] as List?) ?? const []) {
        final title = (m['title']?['english'] ?? m['title']?['romaji']) as String?;
        final image = (m['coverImage']?['extraLarge'] ?? m['coverImage']?['large']) as String?;
        final all = [for (final g in (m['genres'] as List?) ?? const []) '$g'];
        if (title == null || image == null) continue;
        if (queries[q].$1 == 'BG' && !all.contains('Romance')) continue;
        out.add(NewSeries(
            title: title,
            imageUrl: image,
            genres: all.take(2).toList(),
            url: m['siteUrl'] as String?));
      }
      lists.add(out);
    }
    // Xen kẽ để dòng nào cũng có mặt.
    final seen = <String>{};
    return [
      for (var i = 0; i < 12; i++)
        for (final l in lists)
          if (i < l.length && seen.add(l[i].title)) l[i],
    ].take(12).toList();
  } catch (_) {
    return const [];
  }
});
