import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/di/providers.dart';
import '../domain/models/story.dart';
import 'character_generator.dart';
import 'cover_providers.dart';

class CoverRepairState {
  const CoverRepairState({
    this.running = false,
    this.finished = false,
    this.cancelled = false,
    this.done = 0,
    this.total = 0,
    this.found = 0,
    this.current,
    this.aiAvailable = false,
  });

  final bool running;
  final bool finished;
  final bool cancelled;
  final int done;
  final int total;
  final int found;
  final String? current;
  final bool aiAvailable;

  CoverRepairState copyWith({
    bool? running,
    bool? finished,
    bool? cancelled,
    int? done,
    int? total,
    int? found,
    String? current,
    bool? aiAvailable,
  }) {
    return CoverRepairState(
      running: running ?? this.running,
      finished: finished ?? this.finished,
      cancelled: cancelled ?? this.cancelled,
      done: done ?? this.done,
      total: total ?? this.total,
      found: found ?? this.found,
      current: current ?? this.current,
      aiAvailable: aiAvailable ?? this.aiAvailable,
    );
  }
}

/// Goes through every story without a cover and tries again, harder than the
/// automatic lookup: when the plain title search finds nothing it asks the
/// AI for the series' original / English / romanized names (a Vietnamese fan
/// title rarely matches any database) and searches those too.
class CoverRepairController extends Notifier<CoverRepairState> {
  bool _cancel = false;

  @override
  CoverRepairState build() => const CoverRepairState();

  void cancel() => _cancel = true;

  void reset() => state = const CoverRepairState();

  Future<void> start() async {
    if (state.running) return;
    _cancel = false;

    final stories = ref.read(storiesProvider).valueOrNull ?? const <Story>[];
    final cache = ref.read(coverCacheStoreProvider);
    final targets = <Story>[];
    for (final s in stories) {
      final cached = await cache.get(s.id);
      if (cached == null || cached.isEmpty) targets.add(s);
    }

    final ai = await loadKnowledgeService(ref);
    state = CoverRepairState(
      running: true,
      total: targets.length,
      aiAvailable: ai != null,
    );
    if (targets.isEmpty) {
      state = state.copyWith(running: false, finished: true);
      return;
    }

    final covers = ref.read(coverImageServiceProvider);
    var done = 0;
    var found = 0;
    for (final story in targets) {
      if (_cancel) break;
      state = state.copyWith(current: story.title);

      String? url;
      final before = covers.failures;
      try {
        url = await covers.findCoverUrl(story.title);
      } catch (_) {}

      if (url == null && ai != null) {
        try {
          final alternates = await ai.alternateTitles(
            title: story.title,
            tags: story.tags,
            author: story.author,
          );
          if (alternates.isNotEmpty) {
            url = await covers.findCoverUrl(
              story.title,
              alternates: alternates,
              maxQueries: 10,
            );
          }
        } catch (_) {}
      }

      if (url != null || covers.failures == before) await cache.set(story.id, url ?? '');
      if (url != null) found++;
      done++;
      ref.invalidate(storyCoverProvider(story.coverKey));
      state = state.copyWith(done: done, found: found);

      // Be gentle with the free APIs (AniList allows ~90 requests/minute).
      await Future<void>.delayed(const Duration(milliseconds: 350));
    }

    state = state.copyWith(running: false, finished: true, cancelled: _cancel);
  }
}

final coverRepairProvider =
    NotifierProvider<CoverRepairController, CoverRepairState>(CoverRepairController.new);