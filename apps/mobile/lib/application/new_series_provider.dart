import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

class NewSeries {
  const NewSeries({required this.title, this.imageUrl, this.genres = const [], this.url});

  final String title;
  final String? imageUrl;
  final List<String> genres;
  final String? url;
}

/// Truyện BL manhwa mới ra, lấy từ AniList (miễn phí, không cần key).
/// Lỗi mạng thì trả về danh sách rỗng, Trang chủ sẽ ẩn mục này.
final newSeriesProvider = FutureProvider<List<NewSeries>>((ref) async {
  const gql = r'''
    query {
      Page(perPage: 12) {
        media(type: MANGA, countryOfOrigin: "KR", tag: "Boys' Love", status: RELEASING, sort: START_DATE_DESC) {
          title { romaji english }
          coverImage { extraLarge large }
          genres
          siteUrl
        }
      }
    }
  ''';
  try {
    final res = await http
        .post(
          Uri.parse('https://graphql.anilist.co'),
          headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
          body: jsonEncode({'query': gql}),
        )
        .timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) return const [];
    final list = ((jsonDecode(res.body) as Map<String, dynamic>)['data']?['Page']?['media'] as List?) ?? const [];
    final out = <NewSeries>[];
    for (final m in list) {
      final map = m as Map<String, dynamic>;
      final title = (map['title']?['english'] as String?) ?? (map['title']?['romaji'] as String?);
      final image = (map['coverImage']?['extraLarge'] ?? map['coverImage']?['large']) as String?;
      if (title == null || image == null) continue;
      out.add(NewSeries(
        title: title,
        imageUrl: image,
        genres: ((map['genres'] as List?) ?? const []).map((e) => e.toString()).take(2).toList(),
        url: map['siteUrl'] as String?,
      ));
    }
    return out;
  } catch (_) {
    return const [];
  }
});