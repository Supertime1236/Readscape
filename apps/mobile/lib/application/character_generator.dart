import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../core/di/providers.dart';
import '../domain/ai/builtin_ai.dart';
import '../domain/ai/story_knowledge_service.dart';
import '../domain/models/records.dart';
import '../domain/models/source_character.dart';
import '../domain/models/story.dart';
import '../domain/services/anilist_service.dart';
import '../domain/services/jikan_service.dart';
import '../domain/services/title_match.dart';

final jikanServiceProvider = Provider<JikanService>((ref) {
  final service = JikanService();
  ref.onDispose(service.dispose);
  return service;
});

/// The Cloud-AI client built from Settings, or null when Cloud AI is off or
/// not fully configured (Endpoint + API Key + Model).
Future<StoryKnowledgeService?> loadKnowledgeService(Ref ref) async {
  final s = await ref.read(settingsRepositoryProvider).get();
  if (!s.allowCloudAi || !s.allowAiMetadata) return null;
  final ai = effectiveAi(s);
  final service = StoryKnowledgeService(
    endpoint: ai.endpoint,
    apiKey: ai.apiKey,
    model: ai.model == 'on-device-notes' ? '' : ai.model,
  );
  return service.isConfigured ? service : null;
}

class CharacterGenerationSummary {
  const CharacterGenerationSummary({
    this.added = 0,
    this.updated = 0,
    this.main = 0,
    this.supporting = 0,
    this.withImage = 0,
    this.sources = const [],
    this.usedAi = false,
    this.error,
    this.notice,
  });

  final int added;
  final int updated;
  final int main;
  final int supporting;
  final int withImage;
  final List<String> sources;
  final bool usedAi;

  /// Set when nothing could be imported.
  final String? error;

  /// Extra information worth showing even on success.
  final String? notice;

  bool get ok => error == null;
}

class _Candidate {
  _Candidate({
    required this.name,
    this.aliases = const [],
    this.role = 'minor',
    this.personality,
    this.relationships,
    this.description,
    this.age,
    this.appearance,
    this.firstAppearance,
    this.imageUrl,
  });

  final String name;
  final List<String> aliases;
  final String role;
  final String? personality;
  final String? relationships;
  final String? description;
  final String? age;
  final String? appearance;
  final int? firstAppearance;
  final String? imageUrl;
}

/// Builds a story's characters starting ONLY from its title (and the fact
/// that it's a BL series) — never from the notes you wrote:
///
///  1. look the series up on AniList and MyAnimeList (BL-tagged match
///     preferred) to get the real character list with portraits;
///  2. if nothing is found, ask the AI for the series' other names and retry;
///  3. if Cloud AI is configured, let it add role, personality, relationships
///     and description (and any character the databases lack) — told that
///     the series is BL and given the verified names so it doesn't invent;
///  4. save everything into the story's characters.
class CharacterGenerator {
  CharacterGenerator(this._ref);

  final Ref _ref;

  static const _maxCharacters = 30;

  Future<CharacterGenerationSummary> generate(
    Story story, {
    required bool allowSpoilers,
  }) async {
    final aniList = _ref.read(aniListServiceProvider);
    final jikan = _ref.read(jikanServiceProvider);
    final ai = await loadKnowledgeService(_ref);
    final readUpTo = story.lastReadChapter ?? story.currentChapter ?? 0;

    // 1. databases
    var found = await _lookup(aniList, jikan, story.title, const []);

    // 2. AI-suggested alternate titles when the title alone found nothing
    var aiAlts = const <String>[];
    String? aiError;
    if (found.isEmpty && ai != null) {
      try {
        aiAlts = await ai.alternateTitles(
          title: story.title,
          tags: story.tags,
          author: story.author,
        );
      } on KnowledgeException catch (e) {
        aiError = e.message;
      }
      if (aiAlts.isNotEmpty) found = await _lookup(aniList, jikan, story.title, aiAlts);
    }

    final sources = [for (final f in found) f.source];
    final dbCharacters = _mergeSources(found);

    // 3. AI enrichment
    var candidates = <_Candidate>[];
    var usedAi = false;
    String? notice;

    if (ai != null && aiError == null) {
      try {
        final titles = <String>{
          for (final f in found) ...f.otherTitles,
          ...aiAlts,
        }.where((t) => t.toLowerCase() != story.title.toLowerCase()).take(8).toList();
        final synopses = found.map((f) => f.synopsis).whereType<String>().toList();

        final result = await ai.generateCharacters(
          title: story.title,
          otherTitles: titles,
          author: story.author,
          tags: story.tags,
          synopsis: synopses.isEmpty ? null : synopses.first,
          verifiedCharacters: [
            for (final c in dbCharacters.take(_maxCharacters)) '${c.name} (${_roleVi(c.role)})',
          ],
          readUpTo: readUpTo,
          allowSpoilers: allowSpoilers,
        );
        usedAi = true;
        notice = result.note;
        if (result.known && result.characters.isNotEmpty) {
          candidates = [for (final c in result.characters) _fromAi(c, dbCharacters)];
          if (allowSpoilers) {
            // "Everything": keep database characters the AI didn't list.
            for (final db in dbCharacters) {
              if (!candidates.any((c) => _sameName(c.name, c.aliases, db.name, db.aliases))) {
                candidates.add(_fromSource(db));
              }
            }
          }
        }
      } on KnowledgeException catch (e) {
        aiError = e.message;
      }
    }

    // Fall back to the databases alone when the AI isn't available, failed,
    // or didn't recognise the series.
    if (candidates.isEmpty && dbCharacters.isNotEmpty) {
      // Nothing here can tell who has appeared by chapter N, so
      // spoiler-safe mode keeps only the main characters.
      final pool = allowSpoilers
          ? dbCharacters
          : dbCharacters.where((c) => c.role == 'main').toList();
      candidates = [for (final c in pool) _fromSource(c)];
      if (aiError != null) {
        notice = 'AI gặp lỗi nên mới chỉ nhập thông tin từ ${sources.join(' & ')}: $aiError';
      } else if (ai == null) {
        notice = 'Cloud AI đang tắt nên chỉ nhập tên, vai trò và ảnh từ ${sources.join(' & ')}. '
            'Bật Cloud AI trong Cài đặt để có thêm tính cách và quan hệ.';
      }
    }

    if (candidates.isEmpty) {
      return CharacterGenerationSummary(
        sources: sources,
        usedAi: usedAi,
        error: _emptyMessage(story.title, ai != null, aiError, notice, found.isNotEmpty),
      );
    }

    // 4. save
    candidates.sort((a, b) => _roleRank(a.role).compareTo(_roleRank(b.role)));
    candidates = candidates.take(_maxCharacters).toList();
    final saved = await _save(story, candidates);
    return CharacterGenerationSummary(
      added: saved.added,
      updated: saved.updated,
      main: candidates.where((c) => c.role == 'main').length,
      supporting: candidates.where((c) => c.role == 'supporting').length,
      withImage: candidates.where((c) => c.imageUrl != null).length,
      sources: sources,
      usedAi: usedAi,
      notice: notice,
    );
  }

  // ---------------------------------------------------------------- lookup

  Future<List<SeriesCharacters>> _lookup(
    AniListService aniList,
    JikanService jikan,
    String title,
    List<String> alternates,
  ) async {
    final results = await Future.wait<SeriesCharacters?>([
      _safe(() => aniList.findSeriesCharacters(title, alternates: alternates)),
      _safe(() => jikan.findSeriesCharacters(title, alternates: alternates)),
    ]);
    return [for (final r in results) ?r];
  }

  Future<T?> _safe<T>(Future<T?> Function() run) async {
    try {
      return await run();
    } catch (_) {
      return null;
    }
  }

  List<SourceCharacter> _mergeSources(List<SeriesCharacters> found) {
    final out = <SourceCharacter>[];
    for (final series in found) {
      for (final c in series.characters) {
        final i = out.indexWhere((e) => _sameName(e.name, e.aliases, c.name, c.aliases));
        if (i < 0) {
          out.add(c);
        } else {
          final e = out[i];
          out[i] = SourceCharacter(
            name: e.name,
            aliases: {...e.aliases, ...c.aliases, if (c.name != e.name) c.name}.toList(),
            role: _roleRank(e.role) <= _roleRank(c.role) ? e.role : c.role,
            imageUrl: e.imageUrl ?? c.imageUrl,
            description: e.description ?? c.description,
          );
        }
      }
    }
    out.sort((a, b) => _roleRank(a.role).compareTo(_roleRank(b.role)));
    return out;
  }

  // ------------------------------------------------------------ conversion

  _Candidate _fromSource(SourceCharacter c) => _Candidate(
        name: c.name,
        aliases: c.aliases,
        role: c.role,
        description: c.description,
        imageUrl: c.imageUrl,
      );

  _Candidate _fromAi(AICharacter c, List<SourceCharacter> db) {
    SourceCharacter? match;
    for (final d in db) {
      if (_sameName(c.name, c.aliases, d.name, d.aliases)) {
        match = d;
        break;
      }
    }
    return _Candidate(
      name: match?.name ?? c.name,
      aliases: c.aliases,
      role: c.role,
      personality: c.personality,
      relationships: c.relationships,
      description: c.description ?? match?.description,
      age: c.age,
      appearance: c.appearance,
      firstAppearance: c.firstAppearance,
      imageUrl: match?.imageUrl,
    );
  }

  // ------------------------------------------------------------------ save

  Future<({int added, int updated})> _save(Story story, List<_Candidate> candidates) async {
    final repo = _ref.read(characterRepositoryProvider);
    final existing = await repo.watchForStory(story.id).first;
    var added = 0;
    var updated = 0;

    for (final cand in candidates) {
      StoryCharacter? match;
      for (final e in existing) {
        if (_sameName(e.name, const <String>[], cand.name, cand.aliases)) {
          match = e;
          break;
        }
      }

      if (match == null) {
        await repo.upsert(
          StoryCharacter(
            id: const Uuid().v4(),
            storyId: story.id,
            name: cand.name,
            role: cand.role,
            personality: cand.personality,
            relationships: cand.relationships,
            description: cand.description,
            age: cand.age,
            appearance: cand.appearance,
            firstAppearance: cand.firstAppearance,
            imageUrl: cand.imageUrl,
          ),
        );
        added++;
        continue;
      }

      // Existing character: only fill in what's still blank, never
      // overwrite something you wrote or edited yourself.
      final changes = <String>[
        if (match.role == null && cand.role.isNotEmpty) 'role',
        if (_blank(match.personality) && cand.personality != null) 'personality',
        if (_blank(match.relationships) && cand.relationships != null) 'relationships',
        if (_blank(match.description) && cand.description != null) 'description',
        if (_blank(match.age) && cand.age != null) 'age',
        if (_blank(match.appearance) && cand.appearance != null) 'appearance',
        if (_blank(match.imageUrl) && cand.imageUrl != null) 'image',
        if (match.firstAppearance == null && cand.firstAppearance != null) 'first',
      ];
      if (changes.isEmpty) continue;
      await repo.upsert(
        match.copyWith(
          role: match.role == null ? cand.role : null,
          personality: _blank(match.personality) ? cand.personality : null,
          relationships: _blank(match.relationships) ? cand.relationships : null,
          description: _blank(match.description) ? cand.description : null,
          age: _blank(match.age) ? cand.age : null,
          appearance: _blank(match.appearance) ? cand.appearance : null,
          imageUrl: _blank(match.imageUrl) ? cand.imageUrl : null,
          firstAppearance: match.firstAppearance == null ? cand.firstAppearance : null,
        ),
      );
      updated++;
    }
    return (added: added, updated: updated);
  }

  // --------------------------------------------------------------- helpers

  bool _blank(String? s) => s == null || s.trim().isEmpty;

  int _roleRank(String role) => switch (role) {
        'main' => 0,
        'supporting' => 1,
        _ => 2,
      };

  String _roleVi(String role) => switch (role) {
        'main' => 'nhân vật chính',
        'supporting' => 'nhân vật phụ',
        _ => 'nhân vật khác',
      };

  bool _sameName(String aName, List<String> aAliases, String bName, List<String> bAliases) {
    final keysA = {normalizeTitle(aName), ...aAliases.map(normalizeTitle)}..remove('');
    final keysB = {normalizeTitle(bName), ...bAliases.map(normalizeTitle)}..remove('');
    if (keysA.intersection(keysB).isNotEmpty) return true;
    return _tokenSubset(normalizeTitle(aName), normalizeTitle(bName));
  }

  /// "dokja" matches "kim dokja"; a lone short token never matches.
  bool _tokenSubset(String a, String b) {
    final ta = a.split(' ').where((t) => t.isNotEmpty).toSet();
    final tb = b.split(' ').where((t) => t.isNotEmpty).toSet();
    if (ta.isEmpty || tb.isEmpty) return false;
    final small = ta.length <= tb.length ? ta : tb;
    final big = ta.length <= tb.length ? tb : ta;
    if (!small.every(big.contains)) return false;
    return small.length >= 2 || small.first.length >= 4;
  }

  String _emptyMessage(
    String title,
    bool aiConfigured,
    String? aiError,
    String? notice,
    bool seriesFoundButEmpty,
  ) {
    if (aiError != null) return aiError;
    if (aiConfigured) {
      return 'AI không nhận ra bộ "$title" và AniList/MyAnimeList cũng không có nhân vật của '
          'bộ này${notice == null ? '' : ' (AI nói: $notice)'}. Có thể tên bộ là bản dịch/tên '
          'riêng — hãy thử sửa lại tên bộ cho đúng tên gốc hoặc tên tiếng Anh, hoặc thêm '
          'nhân vật thủ công.';
    }
    return 'Không tìm thấy nhân vật của "$title" trên AniList hay MyAnimeList'
        '${seriesFoundButEmpty ? ' (có bộ nhưng chưa có nhân vật nào)' : ''}. '
        'Hãy bật Cloud AI trong Cài đặt để AI tự lập hồ sơ từ hiểu biết của nó, hoặc sửa tên '
        'bộ cho đúng tên gốc/tên tiếng Anh rồi thử lại.';
  }
}

final characterGeneratorProvider = Provider<CharacterGenerator>((ref) => CharacterGenerator(ref));