import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

/// Bộ lọc loại truyện trên màn "Tìm bản đọc online".
enum SearchKind {
  manhwa('Manhwa', 'KR'),
  manhua('Manhua', 'CN'),
  manga('Manga', 'JP'),
  novel('Novel', null);

  const SearchKind(this.label, this.country);
  final String label;
  final String? country;
}

class OnlineSource {
  const OnlineSource({required this.name, required this.url});
  final String name;
  final String url;

  String get host => Uri.tryParse(url)?.host.replaceFirst(RegExp(r'^www\.'), '') ?? '';
}

typedef SearchKey = ({String query, SearchKind kind});

/// Các trang có bộ này theo AniList (link chính thức như Webtoon, Tapas...). Rỗng nếu không tìm thấy.
final anilistSourcesProvider = FutureProvider.family<List<OnlineSource>, SearchKey>((ref, key) async {
  if (key.query.trim().isEmpty) return const [];
  const gql = r'''
    query ($search: String, $country: CountryCode, $format: MediaFormat) {
      Media(search: $search, type: MANGA, countryOfOrigin: $country, format: $format) {
        externalLinks { site url type }
      }
    }
  ''';
  try {
    final res = await http
        .post(
          Uri.parse('https://graphql.anilist.co'),
          headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
          body: jsonEncode({
            'query': gql,
            'variables': {
              'search': key.query.trim(),
              'country': key.kind.country,
              'format': key.kind == SearchKind.novel ? 'NOVEL' : null,
            },
          }),
        )
        .timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) return const [];
    final links = ((jsonDecode(res.body) as Map<String, dynamic>)['data']?['Media']?['externalLinks'] as List?) ??
        const [];
    final seen = <String>{};
    final out = <OnlineSource>[];
    for (final l in links) {
      final m = l as Map<String, dynamic>;
      final url = m['url'] as String?;
      final site = m['site'] as String?;
      if (url == null || site == null || m['type'] == 'SOCIAL' || !seen.add(url)) continue;
      out.add(OnlineSource(name: site, url: url));
    }
    return out;
  } catch (_) {
    return const [];
  }
});

/// Link tìm kiếm có sẵn của các trang đọc phổ biến, kèm Google làm phương án cuối.
List<OnlineSource> searchTemplates(SearchKind kind, String query) {
  final q = Uri.encodeQueryComponent(query.trim());
  final p = Uri.encodeComponent(query.trim());
  final sites = kind == SearchKind.novel
      ? [
          OnlineSource(name: 'Royal Road', url: 'https://www.royalroad.com/fictions/search?title=$q'),
          OnlineSource(name: 'Webnovel', url: 'https://www.webnovel.com/search?keywords=$q'),
          OnlineSource(
            name: 'Novel Updates',
            url: 'https://www.novelupdates.com/?s=$q&post_type=seriesplans',
          ),
          OnlineSource(name: 'Wattpad', url: 'https://www.wattpad.com/search/$p'),
          OnlineSource(name: 'Scribble Hub', url: 'https://www.scribblehub.com/?s=$q&post_type=fictionposts'),
        ]
      : [
          OnlineSource(name: 'MangaDex', url: 'https://mangadex.org/search?q=$q'),
          OnlineSource(name: 'WEBTOON', url: 'https://www.webtoons.com/en/search?keyword=$q'),
          OnlineSource(name: 'Tapas', url: 'https://tapas.io/search?q=$q'),
          OnlineSource(name: 'MANGA Plus', url: 'https://mangaplus.shueisha.co.jp/search_result?keyword=$q'),
        ];
  final google = Uri.encodeQueryComponent('${query.trim()} ${kind == SearchKind.novel ? 'novel read online' : 'read online'}');
  return [...sites, OnlineSource(name: 'Tìm trên Google', url: 'https://www.google.com/search?q=$google')];
}