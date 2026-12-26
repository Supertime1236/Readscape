import 'dart:convert';

import 'package:http/http.dart' as http;

import 'title_match.dart';

/// Finds a cover image URL for a story title.
///
/// Sources, tried in this order for each candidate title:
///  1. AniList        - broad manga/manhwa/manhua coverage
///  2. MangaUpdates   - the most complete database for BL / yaoi / danmei
///  3. MangaDex       - scanlation-oriented fallback
///
/// A result is only accepted when its own title (or an alternative title it
/// lists) matches what we searched for - see [titlesMatch]. Previously the
/// first fuzzy hit was taken blindly, which put covers of unrelated series
/// on stories. Returning null (letter avatar) is better than a wrong cover;
/// you can then pick one by hand or run "Tìm lại ảnh bìa (AI)".
class CoverImageService {
  CoverImageService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Số lần gọi mạng bị lỗi, để phân biệt "không tìm thấy" với "chưa tìm được".
  int failures = 0;

  static const _mangaDexBase = 'https://api.mangadex.org';
  static const _aniListEndpoint = 'https://graphql.anilist.co';
  static const _mangaUpdatesSearch = 'https://api.mangaupdates.com/v1/series/search';

  /// [alternates] are other names of the same series (e.g. the original
  /// Korean/Chinese title or the official English one, usually supplied by
  /// the AI). [maxQueries] bounds how many candidate titles get searched.
  Future<String?> findCoverUrl(
    String title, {
    List<String> alternates = const [],
    int maxQueries = 4,
  }) async {
    final queries = <String>[];
    void add(String q) {
      if (!queries.any((e) => e.toLowerCase() == q.toLowerCase())) queries.add(q);
    }

    for (final v in titleVariants(title)) {
      add(v);
    }
    for (final a in alternates) {
      for (final v in titleVariants(a)) {
        add(v);
      }
    }

    for (final q in queries.take(maxQueries)) {
      final url = await _findViaAniList(q) ??
          await _findViaMangaUpdates(q) ??
          await _findViaMangaDex(q);
      if (url != null) return url;
    }
    return null;
  }

  Future<String?> _findViaAniList(String query) async {
    const gql = r'''
      query ($search: String) {
        Page(perPage: 5) {
          media(search: $search, type: MANGA) {
            title { romaji english native }
            synonyms
            coverImage { large medium }
          }
        }
      }
    ''';
    try {
      final response = await _client
          .post(
            Uri.parse(_aniListEndpoint),
            headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
            body: jsonEncode({
              'query': gql,
              'variables': {'search': query},
            }),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) {
        failures++;
        return null;
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final media = (decoded['data']?['Page']?['media'] as List?) ?? const [];
      for (final m in media) {
        final map = m as Map<String, dynamic>;
        final title = map['title'] as Map<String, dynamic>? ?? const {};
        final synonyms = (map['synonyms'] as List?)?.whereType<String>() ?? const <String>[];
        final names = <String?>[
          title['english'] as String?,
          title['romaji'] as String?,
          title['native'] as String?,
          ...synonyms,
        ];
        if (!titlesMatch(query, names)) continue;
        final cover = map['coverImage'] as Map<String, dynamic>?;
        final url = (cover?['large'] as String?) ?? (cover?['medium'] as String?);
        if (url != null) return url;
      }
    } catch (_) {
      failures++;
    }
    return null;
  }

  Future<String?> _findViaMangaUpdates(String query) async {
    try {
      final response = await _client
          .post(
            Uri.parse(_mangaUpdatesSearch),
            headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
            body: jsonEncode({'search': query, 'perpage': 5}),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) {
        failures++;
        return null;
      }

      final decoded = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      final results = (decoded['results'] as List?) ?? const [];
      for (final r in results) {
        final result = r as Map<String, dynamic>;
        final record = (result['record'] as Map<String, dynamic>?) ?? result;
        final names = <String?>[
          record['title'] as String?,
          result['hit_title'] as String?,
        ];
        if (!titlesMatch(query, names)) continue;
        final url = record['image']?['url'] as Map<String, dynamic>?;
        final image = (url?['original'] as String?) ?? (url?['thumb'] as String?);
        if (image != null && image.isNotEmpty) return image;
      }
    } catch (_) {
      failures++;
    }
    return null;
  }

  Future<String?> _findViaMangaDex(String query) async {
    try {
      final uri = Uri.parse('$_mangaDexBase/manga').replace(queryParameters: {
        'title': query,
        'limit': '5',
        'includes[]': 'cover_art',
        'order[relevance]': 'desc',
      });
      final response = await _client.get(uri).timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) {
        failures++;
        return null;
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final results = (decoded['data'] as List?) ?? const [];
      for (final r in results) {
        final manga = r as Map<String, dynamic>;
        final id = manga['id'] as String?;
        if (id == null) continue;

        final attrs = manga['attributes'] as Map<String, dynamic>? ?? const {};
        final names = <String?>[
          ...((attrs['title'] as Map<String, dynamic>?)?.values.whereType<String>() ??
              const <String>[]),
        ];
        for (final alt in (attrs['altTitles'] as List?) ?? const []) {
          if (alt is Map<String, dynamic>) names.addAll(alt.values.whereType<String>());
        }
        if (!titlesMatch(query, names)) continue;

        for (final rel in (manga['relationships'] as List?) ?? const []) {
          final relation = rel as Map<String, dynamic>;
          if (relation['type'] != 'cover_art') continue;
          final fileName =
              (relation['attributes'] as Map<String, dynamic>?)?['fileName'] as String?;
          if (fileName != null) {
            // ".256.jpg" asks for the small pre-resized thumbnail.
            return 'https://uploads.mangadex.org/covers/$id/$fileName.256.jpg';
          }
        }
      }
    } catch (_) {
      failures++;
    }
    return null;
  }

  void dispose() => _client.close();
}