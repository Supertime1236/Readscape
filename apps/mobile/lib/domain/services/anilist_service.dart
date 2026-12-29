import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/source_character.dart';
import 'title_match.dart';

class AniListCoverResult {
  AniListCoverResult({required this.title, required this.imageUrl});
  final String title;
  final String imageUrl;
}

class AniListCharacterResult {
  AniListCharacterResult({
    required this.name,
    required this.role,
    this.imageUrl,
    this.description,
  });

  final String name;
  /// "MAIN", "SUPPORTING" or "BACKGROUND" (AniList's own role enum).
  final String role;
  final String? imageUrl;
  final String? description;

  String get roleLabel => switch (role) {
        'MAIN' => 'Nhân vật chính',
        'SUPPORTING' => 'Phụ',
        _ => 'Nền',
      };
}

/// AniList serves a grey "NO IMAGE" picture (.../default.jpg) for characters
/// without a portrait. Treat it as "no image" so the initials show instead.
String? realImage(String? url) =>
    (url == null || url.isEmpty || url.contains('default.jpg')) ? null : url;

/// Free, no-API-key client for AniList (anime/manga metadata, including a
/// lot of Korean/Chinese manhwa/manhua). Coverage is best-effort: obscure
/// or purely-webtoon-only titles may return nothing.
class AniListService {
  AniListService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _endpoint = 'https://graphql.anilist.co';

  /// Tổng số chap của truyện trùng đúng tên; null nếu không rõ (thường là
  /// truyện chưa hoàn thành).
  Future<int?> findTotalChapters(String title) async {
    const gql = r'''
      query ($search: String) {
        Page(perPage: 5) {
          media(search: $search, type: MANGA) { title { romaji english native } synonyms chapters }
        }
      }
    ''';
    String key(Object? t) =>
        '$t'.toLowerCase().replaceAll(RegExp(r'[\s\p{P}\p{S}]', unicode: true), '');
    final data = await _post(gql, {'search': title});
    for (final m in (data?['Page']?['media'] as List?) ?? const []) {
      final names = [...(m['title'] as Map).values, ...?(m['synonyms'] as List?)];
      if (names.any((n) => key(n) == key(title))) return m['chapters'] as int?;
    }
    return null;
  }

  /// Multiple cover candidates for [query], for a manual "pick the right
  /// one" UI — unlike CoverImageService, which only returns its single
  /// best guess for automatic use.
  Future<List<AniListCoverResult>> searchCovers(String query) async {
    const gql = r'''
      query ($search: String) {
        Page(perPage: 15) {
          media(search: $search, type: MANGA) {
            title { romaji english }
            coverImage { large medium }
          }
        }
      }
    ''';
    final data = await _post(gql, {'search': query});
    final list = (data?['Page']?['media'] as List?) ?? const [];
    final results = <AniListCoverResult>[];
    for (final m in list) {
      final map = m as Map<String, dynamic>;
      final title = (map['title']?['english'] as String?) ??
          (map['title']?['romaji'] as String?) ??
          query;
      final img = (map['coverImage']?['large'] as String?) ??
          (map['coverImage']?['medium'] as String?);
      if (img != null) results.add(AniListCoverResult(title: title, imageUrl: img));
    }
    return results;
  }

  /// Character portraits matching [query], for the avatar picker.
  Future<List<({String name, String url})>> searchCharacterImages(String query) async {
    const gql = r'''
      query ($search: String) {
        Page(perPage: 24) {
          characters(search: $search) {
            name { full }
            image { large medium }
          }
        }
      }
    ''';
    final data = await _post(gql, {'search': query});
    final list = (data?['Page']?['characters'] as List?) ?? const [];
    return [
      for (final c in list)
        if (realImage((c['image']?['large'] as String?) ?? (c['image']?['medium'] as String?))
            case final url?)
          (name: (c['name']?['full'] as String?) ?? '', url: url),
    ];
  }

  /// Main + supporting characters AniList has on file for the manga
  /// matching [title] (first search result only).
  Future<List<AniListCharacterResult>> findCharacters(String title) async {
    const gql = r'''
      query ($search: String) {
        Media(search: $search, type: MANGA) {
          characters(sort: [ROLE], page: 1, perPage: 15) {
            edges {
              role
              node {
                name { full }
                image { medium }
                description(asHtml: false)
              }
            }
          }
        }
      }
    ''';
    final data = await _post(gql, {'search': title});
    final edges = (data?['Media']?['characters']?['edges'] as List?) ?? const [];
    return edges.map((e) {
      final edge = e as Map<String, dynamic>;
      final node = edge['node'] as Map<String, dynamic>? ?? const {};
      final rawDesc = node['description'] as String?;
      return AniListCharacterResult(
        name: (node['name']?['full'] as String?) ?? 'Unknown',
        role: (edge['role'] as String?) ?? 'BACKGROUND',
        imageUrl: realImage(node['image']?['medium'] as String?),
        description: rawDesc == null
            ? null
            : (rawDesc.length > 280 ? '${rawDesc.substring(0, 280)}…' : rawDesc),
      );
    }).toList();
  }

  Future<Map<String, dynamic>?> _post(String query, Map<String, dynamic> variables) async {
    try {
      final response = await _client
          .post(
            Uri.parse(_endpoint),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'query': query, 'variables': variables}),
          )
          .timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) return null;
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      return decoded['data'] as Map<String, dynamic>?;
    } catch (_) {
      return null;
    }
  }

  /// Finds the series matching [title] (preferring the one AniList tags as
  /// Boys' Love) and returns it with its characters and their portraits.
  /// Returns null when nothing trustworthy matches.
  Future<SeriesCharacters?> findSeriesCharacters(
    String title, {
    List<String> alternates = const [],
  }) async {
    const searchGql = r'''
      query ($search: String) {
        Page(perPage: 6) {
          media(search: $search, type: MANGA) {
            id
            title { romaji english native }
            synonyms
            description(asHtml: false)
            tags { name }
          }
        }
      }
    ''';
    final queries = <String>[
      ...titleVariants(title),
      for (final a in alternates) ...titleVariants(a),
    ];
    final seen = <String>{};

    Map<String, dynamic>? best;
    var bestIsBl = false;

    for (final q in queries.where((q) => seen.add(q.toLowerCase())).take(5)) {
      final data = await _post(searchGql, {'search': q});
      final media = (data?['Page']?['media'] as List?) ?? const [];
      for (final m in media) {
        final map = m as Map<String, dynamic>;
        final t = map['title'] as Map<String, dynamic>? ?? const {};
        final names = <String?>[
          t['english'] as String?,
          t['romaji'] as String?,
          t['native'] as String?,
          ...((map['synonyms'] as List?)?.whereType<String>() ?? const <String>[]),
        ];
        if (!titlesMatch(q, names)) continue;

        final isBl = ((map['tags'] as List?) ?? const []).any(
          (tag) =>
              tag is Map &&
              ((tag['name'] as String?)?.toLowerCase().contains("boys' love") ?? false),
        );
        // Only BL stories are looked up, so an untagged series is trusted
        // only when its title is exactly the one we searched for.
        if (!isBl && !titleEquals(q, names)) continue;

        if (best == null || (isBl && !bestIsBl)) {
          best = map;
          bestIsBl = isBl;
        }
      }
      if (best != null && bestIsBl) break;
    }
    if (best == null) return null;

    const charactersGql = r'''
      query ($id: Int) {
        Media(id: $id) {
          characters(sort: [ROLE], page: 1, perPage: 25) {
            edges {
              role
              node {
                name { full native alternative }
                image { large medium }
                description(asHtml: false)
              }
            }
          }
        }
      }
    ''';
    final charData = await _post(charactersGql, {'id': best['id']});
    final edges = (charData?['Media']?['characters']?['edges'] as List?) ?? const [];

    final characters = <SourceCharacter>[];
    for (final e in edges) {
      final edge = e as Map<String, dynamic>;
      final node = edge['node'] as Map<String, dynamic>? ?? const {};
      final name = ((node['name'] as Map?)?['full'] as String?)?.trim();
      if (name == null || name.isEmpty) continue;

      final nameMap = node['name'] as Map<String, dynamic>;
      final aliases = <String>[
        for (final a in (nameMap['alternative'] as List?) ?? const [])
          if (a is String && a.trim().isNotEmpty) a.trim(),
        if ((nameMap['native'] as String?)?.trim().isNotEmpty ?? false)
          (nameMap['native'] as String).trim(),
      ];
      final image = node['image'] as Map<String, dynamic>?;
      characters.add(
        SourceCharacter(
          name: name,
          aliases: aliases,
          role: switch (edge['role'] as String?) {
            'MAIN' => 'main',
            'SUPPORTING' => 'supporting',
            _ => 'minor',
          },
          imageUrl: realImage((image?['large'] as String?) ?? (image?['medium'] as String?)),
          description: _cleanDescription(node['description'] as String?),
        ),
      );
    }

    final t = best['title'] as Map<String, dynamic>? ?? const {};
    return SeriesCharacters(
      source: 'AniList',
      title: (t['english'] as String?) ?? (t['romaji'] as String?) ?? title,
      isBl: bestIsBl,
      synopsis: _cleanDescription(best['description'] as String?, max: 1500),
      otherTitles: [
        for (final n in [t['english'], t['romaji'], t['native']])
          if (n is String && n.trim().isNotEmpty) n.trim(),
      ],
      characters: characters,
    );
  }

  /// Strips HTML and AniList's spoiler blocks (`~!...!~`) from a description.
  String? _cleanDescription(String? raw, {int max = 320}) {
    if (raw == null) return null;
    final t = raw
        .replaceAll(RegExp(r'~![\s\S]*?!~'), ' ')
        .replaceAll(RegExp(r'<[^>]+>'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (t.isEmpty) return null;
    return t.length <= max ? t : '${t.substring(0, max)}…';
  }

  void dispose() => _client.close();
}