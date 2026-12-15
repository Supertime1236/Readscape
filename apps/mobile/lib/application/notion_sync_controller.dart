import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../core/di/providers.dart';
import '../domain/models/enums.dart';
import '../domain/models/story.dart';
import '../domain/notion/notion_models.dart';
import '../domain/notion/notion_service.dart';
import '../domain/services/notion_push_service.dart';
import '../domain/services/status_guesser.dart';

/// One Notion row mapped into a candidate [Story] change, shown to the
/// user in the sync screen before anything is written to the library.
class NotionImportDraft {
  NotionImportDraft({
    required this.row,
    required this.title,
    required this.customStatusLabel,
    required this.mappedStatus,
    required this.statusSource,
    required this.chapters,
    required this.genres,
    required this.platform,
    required this.rating,
    required this.category,
    required this.existing,
    this.selected = true,
  });

  final NotionRow row;
  final String title;
  /// The exact original status text from Notion (Final status, or Status as
  /// fallback) — kept verbatim so the Library screen can build filter chips
  /// from the user's own categories instead of the app's fixed 5 presets.
  final String? customStatusLabel;
  final StoryStatus mappedStatus;
  final String statusSource;
  final int? chapters;
  final List<String> genres;
  final String? platform;
  final double? rating;
  final String? category;
  final Story? existing;
  bool selected;

  bool get isNew => existing == null;

  bool get chapterChanged {
    final e = existing;
    if (e == null || chapters == null) return false;
    final current = e.lastReadChapter ?? e.currentChapter;
    return current != chapters;
  }
}

class NotionSyncState {
  const NotionSyncState({
    required this.config,
    this.configLoaded = false,
    this.drafts = const [],
    this.loading = false,
    this.importing = false,
    this.error,
    this.lastImportCount,
    this.lastPushCount,
  });

  final NotionConfig config;
  final bool configLoaded;
  final List<NotionImportDraft> drafts;
  final bool loading;
  final bool importing;
  final String? error;
  final int? lastImportCount;
  final int? lastPushCount;

  NotionSyncState copyWith({
    NotionConfig? config,
    bool? configLoaded,
    List<NotionImportDraft>? drafts,
    bool? loading,
    bool? importing,
    String? error,
    bool clearError = false,
    int? lastImportCount,
    int? lastPushCount,
  }) {
    return NotionSyncState(
      config: config ?? this.config,
      configLoaded: configLoaded ?? this.configLoaded,
      drafts: drafts ?? this.drafts,
      loading: loading ?? this.loading,
      importing: importing ?? this.importing,
      error: clearError ? null : (error ?? this.error),
      lastImportCount: lastImportCount ?? this.lastImportCount,
      lastPushCount: lastPushCount ?? this.lastPushCount,
    );
  }
}

class NotionSyncController extends Notifier<NotionSyncState> {
  @override
  NotionSyncState build() {
    Future.microtask(_loadConfig);
    return const NotionSyncState(config: NotionConfig());
  }

  Future<void> _loadConfig() async {
    final config = await ref.read(notionConfigStoreProvider).load();
    state = state.copyWith(config: config, configLoaded: true);
  }

  Future<void> _persist(NotionConfig config) async {
    state = state.copyWith(config: config);
    await ref.read(notionConfigStoreProvider).save(config);
  }

  Future<void> updateToken(String token) =>
      _persist(state.config.copyWith(token: token.trim()));

  Future<void> updateDatabaseId(String databaseId) =>
      _persist(state.config.copyWith(databaseId: databaseId.trim()));

  Future<void> updateIncludedCategories(Set<String> categories) =>
      _persist(state.config.copyWith(includedCategories: categories));

  Future<void> updateStatusMapping(String notionValue, StoryStatus status) {
    final next = Map<String, StoryStatus>.from(state.config.statusMapping)
      ..[notionValue] = status;
    return _persist(state.config.copyWith(statusMapping: next));
  }

  Future<void> updateFinalStatusMapping(String notionValue, StoryStatus status) {
    final next = Map<String, StoryStatus>.from(state.config.finalStatusMapping)
      ..[notionValue] = status;
    return _persist(state.config.copyWith(finalStatusMapping: next));
  }

  void toggleDraft(int index, bool selected) {
    final drafts = List<NotionImportDraft>.from(state.drafts);
    drafts[index].selected = selected;
    state = state.copyWith(drafts: drafts);
  }

  void selectAll(bool selected) {
    for (final d in state.drafts) {
      d.selected = selected;
    }
    state = state.copyWith(drafts: List<NotionImportDraft>.from(state.drafts));
  }

  String _normalizeTitle(String title) => title.trim().toLowerCase();

  Future<void> fetchPreview() async {
    final config = state.config;
    if (!config.isConfigured) {
      state = state.copyWith(error: 'Chưa nhập Token hoặc Database ID.');
      return;
    }
    state = state.copyWith(loading: true, clearError: true);
    try {
      final api = ref.read(notionServiceProvider);
      try {
        final types = await api.retrievePropertyTypes(
          token: config.token!,
          databaseId: config.databaseId!,
        );
        await _persist(config.copyWith(propertyTypes: types));
      } catch (_) {
        // Property schema is optional; query can still work.
      }
      final rows = await api.queryDatabase(
            token: config.token!,
            databaseId: config.databaseId!,
          );
      final existingStories = await ref.read(storyRepositoryProvider).getAll();
      final byTitle = <String, Story>{
        for (final s in existingStories) _normalizeTitle(s.title): s,
      };

      final mapping = config.fieldMapping;
      final drafts = <NotionImportDraft>[];
      for (final row in rows) {
        final title = row.text(mapping.titleProp);
        if (title == null) continue;

        final category = row.text(mapping.categoryProp);
        if (config.includedCategories.isNotEmpty &&
            category != null &&
            !config.includedCategories.contains(category)) {
          continue;
        }

        final statusValue = row.text(mapping.statusProp);
        final finalStatusValue = row.text(mapping.finalStatusProp);
        // Kept verbatim (not squeezed into the fixed enum) so the Library
        // screen can group/filter by the user's own Notion categories.
        // Status (your own reading state) wins over Final status (the
        // work's release state) when both are set.
        final rawLabel = statusValue ?? finalStatusValue;

        StoryStatus mappedStatus;
        String statusSource;
        // "Status" is the reader's own state (what you personally chose) so
        // it drives the app's status; "Final status" describes the work
        // itself (author dropped it, on hiatus, etc.) and is only a fallback.
        if (statusValue != null && config.statusMapping.containsKey(statusValue)) {
          mappedStatus = config.statusMapping[statusValue]!;
          statusSource = 'Status: $statusValue';
        } else if (finalStatusValue != null &&
            config.finalStatusMapping.containsKey(finalStatusValue)) {
          mappedStatus = config.finalStatusMapping[finalStatusValue]!;
          statusSource = 'Final status: $finalStatusValue';
        } else if (rawLabel != null) {
          mappedStatus = guessStoryStatus(rawLabel);
          statusSource = '"$rawLabel" (tự đoán theo từ khoá — chưa có trong bảng ánh xạ)';
        } else {
          mappedStatus = StoryStatus.planToRead;
          statusSource = 'Không có dữ liệu trạng thái';
        }

        final chaptersRaw = row.number(mapping.chaptersProp);

        drafts.add(NotionImportDraft(
          row: row,
          title: title,
          customStatusLabel: rawLabel,
          mappedStatus: mappedStatus,
          statusSource: statusSource,
          chapters: chaptersRaw?.round(),
          genres: row.multiText(mapping.genresProp),
          platform: row.text(mapping.platformProp),
          rating: row.number(mapping.ratingProp),
          category: category,
          existing: byTitle[_normalizeTitle(title)],
        ));
      }
      state = state.copyWith(drafts: drafts, loading: false);
    } on NotionApiException catch (e) {
      state = state.copyWith(
        loading: false,
        error: e.statusCode == 401
            ? 'Token không hợp lệ hoặc đã bị thu hồi.'
            : e.statusCode == 404
                ? 'Không tìm thấy database. Kiểm tra Database ID, và nhớ mở database trong Notion → ··· → Connections → kết nối integration.'
                : 'Lỗi Notion API (${e.statusCode}): ${e.message}',
      );
    } catch (e) {
      state = state.copyWith(loading: false, error: 'Lỗi không xác định: $e');
    }
  }

  Future<int> importSelected() async {
    final selected = state.drafts.where((d) => d.selected).toList();
    if (selected.isEmpty) return 0;
    state = state.copyWith(importing: true, clearError: true);
    final repo = ref.read(storyRepositoryProvider);
    final now = DateTime.now();
    var count = 0;
    for (final draft in selected) {
      final notesLines = <String>[
        'Nhập từ Notion (Manhwa/Manhua Track).',
        if (draft.category != null) 'Category: ${draft.category}',
        if (draft.platform != null) 'Platform: ${draft.platform}',
        if (draft.row.pageUrl.isNotEmpty) 'Notion page: ${draft.row.pageUrl}',
      ];
      final notes = notesLines.join('\n');
      final existing = draft.existing;

      if (existing != null) {
        final updated = existing.copyWith(
          status: draft.mappedStatus,
          customStatusLabel: draft.customStatusLabel,
          currentChapter: draft.chapters ?? existing.currentChapter,
          lastReadChapter: draft.chapters ?? existing.lastReadChapter,
          rating: draft.rating ?? existing.rating,
          tags: draft.genres.isNotEmpty ? draft.genres : existing.tags,
          notes: notes,
          updatedAt: now,
          notionPageId: draft.row.pageId,
        );
        await repo.upsert(updated);
      } else {
        final story = Story(
          id: const Uuid().v4(),
          title: draft.title,
          status: draft.mappedStatus,
          customStatusLabel: draft.customStatusLabel,
          currentChapter: draft.chapters,
          lastReadChapter: draft.chapters,
          rating: draft.rating,
          tags: draft.genres,
          notes: notes,
          createdAt: now,
          updatedAt: now,
          notionPageId: draft.row.pageId,
        );
        await repo.upsert(story);
      }
      count++;
    }
    await _persist(state.config.copyWith(lastSyncedAt: now));
    state = state.copyWith(importing: false, lastImportCount: count, drafts: const []);
    return count;
  }

  Future<NotionPushResult> pushStory(Story story) async {
    final config = await ref.read(notionConfigStoreProvider).load();
    return NotionPushService(ref.read(notionServiceProvider)).pushStory(
      config: config,
      story: story,
    );
  }

  Future<int> pushLibraryProgress() async {
    if (!state.config.isConfigured) {
      state = state.copyWith(error: 'Chưa nhập Token hoặc Database ID.');
      return 0;
    }
    state = state.copyWith(loading: true, clearError: true);
    final stories = await ref.read(storyRepositoryProvider).getAll();
    final linked = stories.where((s) => (s.notionPageId ?? '').isNotEmpty).toList();
    var count = 0;
    String? lastError;
    final pusher = NotionPushService(ref.read(notionServiceProvider));
    for (final story in linked) {
      final result = await pusher.pushStory(config: state.config, story: story);
      if (result.ok) {
        count++;
      } else {
        lastError = result.message;
      }
    }
    await _persist(state.config.copyWith(lastSyncedAt: DateTime.now()));
    state = state.copyWith(
      loading: false,
      lastPushCount: count,
      error: count == 0 ? lastError : null,
      clearError: count > 0,
    );
    return count;
  }
}

final notionSyncControllerProvider =
    NotifierProvider<NotionSyncController, NotionSyncState>(NotionSyncController.new);
