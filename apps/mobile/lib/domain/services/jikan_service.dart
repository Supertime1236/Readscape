import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/source_character.dart';
import 'title_match.dart';

/// Free, key-less client for MyAnimeList through the community Jikan API.
/// MAL lists many BL manga/manhwa/manhua that AniList is missing, and gives
/// each character a portrait.
class JikanService {
  JikanService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _base = 'https://api.jikan.moe/v4';

  Future<SeriesCharacters?> findSeriesCharacters(
    String title, {
    List<String> alternates = const [],
  }) async {
    final queries = <String>[
      ...titleVariants(title),
      for (final a in alternates) ...titleVariants(a),
    ];
    final seen = <String>{};

    Map<String, dynamic>? best;
    var bestIsBl = false;

    for (final q in queries.where((q) => seen.add(q.toLowerCase())).take(5)) {
      final items = await _getList('/manga', {'q': q, 'limit': '6'});
      for (final item in items) {
        final names = <String?>[
          item['title'] as String?,
          item['title_english'] as String?,
          item['title_japanese'] as String?,
          for (final t in (item['titles'] as List?) ?? const [])
            if (t is Map) t['title'] as String?,
        ];
        if (!titlesMatch(q, names)) continue;

        final isBl = _isBoysLove(item);
        // We only look up BL stories, so a series that MAL doesn't tag as
        // Boys Love is accepted only on an exact title match.
        if (!isBl && !titleEquals(q, names)) continue;

        if (best == null || (isBl && !bestIsBl)) {
          best = item;
          bestIsBl = isBl;
        }
      }
      if (best != null && bestIsBl) break;
    }
    if (best == null) return null;

    final id = best['mal_id'];
    if (id is! int) return null;
    final raw = await _getList('/manga/$id/characters', const {});
    final characters = <SourceCharacter>[];
    for (final entry in raw) {
      final c = entry['character'] as Map<String, dynamic>?;
      final name = _cleanName(c?['name'] as String?);
      if (c == null || name == null) continue;
      final role = switch ((entry['role'] as String?)?.toLowerCase()) {
        'main' => 'main',
        'supporting' => 'supporting',
        _ => 'minor',
      };
      final images = c['images'] as Map<String, dynamic>?;
      final image = ((images?['jpg'] as Map?)?['image_url'] ?? (images?['webp'] as Map?)?['image_url'])
          as String?;
      characters.add(
        SourceCharacter(
          name: name,
          role: role,
          // MAL uses a "?" placeholder when there is no portrait.
          imageUrl: (image == null || image.contains('questionmark')) ? null : image,
        ),
      );
    }

    return SeriesCharacters(
      source: 'MyAnimeList',
      title: (best['title'] as String?) ?? title,
      isBl: bestIsBl,
      synopsis: best['synopsis'] as String?,
      otherTitles: [
        for (final t in (best['titles'] as List?) ?? const [])
          if (t is Map && t['title'] is String) t['title'] as String,
      ],
      characters: characters,
    );
  }

  bool _isBoysLove(Map<String, dynamic> item) {
    for (final key in const ['genres', 'themes', 'demographics', 'explicit_genres']) {
      for (final g in (item[key] as List?) ?? const []) {
        if (g is Map && ((g['name'] as String?)?.toLowerCase().contains('boys love') ?? false)) {
          return true;
        }
      }
    }
    return false;
  }

  /// MAL writes names as "Surname, Given". Asian names are surname-first
  /// anyway, so just dropping the comma gives the usual order.
  String? _cleanName(String? raw) {
    if (raw == null) return null;
    final t = raw.replaceAll(',', ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
    return t.isEmpty ? null : t;
  }

  Future<List<Map<String, dynamic>>> _getList(String path, Map<String, String> query) async {
    try {
      final uri = Uri.parse('$_base$path').replace(queryParameters: query.isEmpty ? null : query);
      final response = await _client.get(uri).timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) return const [];
      final decoded = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      return [
        for (final d in (decoded['data'] as List?) ?? const [])
          if (d is Map<String, dynamic>) d,
      ];
    } catch (_) {
      return const [];
    }
  }

  void dispose() => _client.close();
}