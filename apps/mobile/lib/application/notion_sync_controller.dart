import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

import '../core/di/providers.dart';
import '../domain/models/enums.dart';
import '../domain/models/story.dart';
import '../domain/notion/notion_models.dart';
import '../domain/notion/notion_oauth_service.dart';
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
    this.url,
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
  /// Link đọc truyện lấy từ cột URL của Notion (nếu có).
  final String? url;
  bool selected;

  bool get isNew => existing == null;

  /// Notion có chapter CAO HƠN trong app (chỉ lúc đó import mới ghi chapter).
  bool get chapterChanged {
    final e = existing;
    if (e == null || chapters == null) return false;
    final current = e.lastReadChapter ?? e.currentChapter;
    return current == null || chapters! > current;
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
    this.connecting = false,
    this.loadingDatabases = false,
    this.databases = const [],
    this.pickerRequest = 0,
  });

  final NotionConfig config;
  final bool configLoaded;
  final List<NotionImportDraft> drafts;
  final bool loading;
  final bool importing;
  final String? error;
  final int? lastImportCount;
  final int? lastPushCount;
  /// Đang đổi mã đăng nhập lấy token sau khi quay lại từ Notion.
  final bool connecting;
  final bool loadingDatabases;
  /// Các database người dùng đã cấp quyền (để chọn trong màn chọn database).
  final List<NotionDatabaseInfo> databases;
  /// Mỗi lần tăng lên, màn Đồng bộ Notion sẽ mở màn chọn database.
  final int pickerRequest;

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
    bool? connecting,
    bool? loadingDatabases,
    List<NotionDatabaseInfo>? databases,
    int? pickerRequest,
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
      connecting: connecting ?? this.connecting,
      loadingDatabases: loadingDatabases ?? this.loadingDatabases,
      databases: databases ?? this.databases,
      pickerRequest: pickerRequest ?? this.pickerRequest,
    );
  }
}

class NotionSyncController extends Notifier<NotionSyncState> {
  Future<void>? _loaded;

  @override
  NotionSyncState build() {
    _loaded = Future.microtask(_loadConfig);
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

  // ---------------------------------------------------------------------
  // Kết nối Notion bằng OAuth (đăng nhập Notion, có thể bằng Google)
  // ---------------------------------------------------------------------

  String _randomState() {
    final rnd = Random.secure();
    return List.generate(16, (_) => rnd.nextInt(256).toRadixString(16).padLeft(2, '0'))
        .join();
  }

  /// Mở trình duyệt tới trang đăng nhập/cấp quyền của Notion.
  Future<void> startConnect() async {
    final oauth = ref.read(notionOAuthServiceProvider);
    if (!oauth.isConfigured) {
      state = state.copyWith(
        error: 'App chưa được cấu hình đăng nhập Notion '
            '(thiếu NOTION_CLIENT_ID hoặc NOTION_OAUTH_WORKER_URL).',
      );
      return;
    }
    state = state.copyWith(clearError: true);
    final st = _randomState();
    await ref.read(notionConfigStoreProvider).savePendingAuthState(st);
    final opened = await launchUrl(
      oauth.authorizeUri(st),
      mode: LaunchMode.externalApplication,
    );
    if (!opened) {
      state = state.copyWith(error: 'Không mở được trình duyệt để đăng nhập Notion.');
    }
  }

  /// Gọi khi app được mở lại bằng `blreader://notion-auth?code=...&state=...`.
  Future<void> handleAuthCallback(Uri uri) async {
    await _loaded;
    final store = ref.read(notionConfigStoreProvider);
    final expected = await store.takePendingAuthState();
    final params = uri.queryParameters;

    if (params['error'] != null) {
      state = state.copyWith(
        error: params['error'] == 'access_denied'
            ? 'Bạn đã từ chối cấp quyền cho app trên Notion.'
            : 'Notion báo lỗi: ${params['error']}',
      );
      return;
    }
    final code = params['code'];
    if (code == null || code.isEmpty || expected == null || params['state'] != expected) {
      state = state.copyWith(
        error: 'Phiên đăng nhập không hợp lệ hoặc đã hết hạn. Hãy bấm "Kết nối Notion" lại.',
      );
      return;
    }

    state = state.copyWith(connecting: true, clearError: true);
    try {
      final result = await ref.read(notionOAuthServiceProvider).exchangeCode(code);
      final sameWorkspace = state.config.workspaceName != null &&
          state.config.workspaceName == result.workspaceName;
      var config = state.config.copyWith(
        token: result.accessToken,
        workspaceName: result.workspaceName,
      );
      // Đổi sang workspace khác thì database cũ không còn dùng được.
      if (!sameWorkspace) config = config.copyWith(clearDatabase: true);
      await _persist(config);
      state = state.copyWith(connecting: false);
      await loadDatabases(autoPick: true);
    } on NotionApiException catch (e) {
      state = state.copyWith(
        connecting: false,
        error: 'Không đăng nhập được Notion (${e.statusCode}): ${e.message}',
      );
    } catch (e) {
      state = state.copyWith(connecting: false, error: 'Lỗi đăng nhập Notion: $e');
    }
  }

  /// Lấy danh sách database đã cấp quyền. Nếu chỉ có đúng một database và
  /// [autoPick] bật thì chọn luôn; ngược lại mở màn chọn database.
  Future<void> loadDatabases({bool autoPick = false}) async {
    final token = state.config.token;
    if (token == null || token.isEmpty) {
      state = state.copyWith(error: 'Chưa kết nối Notion.');
      return;
    }
    state = state.copyWith(loadingDatabases: true, clearError: true);
    try {
      final dbs = await ref.read(notionServiceProvider).searchDatabases(token: token);
      final mapping = state.config.fieldMapping;
      // Database giống mẫu Manhwa/Manhua Track nhất lên đầu.
      dbs.sort((a, b) => b.matchScore(mapping).compareTo(a.matchScore(mapping)));
      state = state.copyWith(databases: dbs, loadingDatabases: false);
      if (dbs.isEmpty) {
        state = state.copyWith(
          error: 'Chưa có database nào được chia sẻ cho app. Bấm "Cấp quyền thêm" và '
              'tick chọn trang hoặc database chứa danh sách truyện.',
        );
      } else if (autoPick && dbs.length == 1) {
        await selectDatabase(dbs.first);
      } else {
        state = state.copyWith(pickerRequest: state.pickerRequest + 1);
      }
    } on NotionApiException catch (e) {
      state = state.copyWith(
        loadingDatabases: false,
        error: e.statusCode == 401
            ? 'Kết nối Notion đã hết hiệu lực. Hãy bấm "Kết nối lại".'
            : 'Lỗi Notion API (${e.statusCode}): ${e.message}',
      );
    } catch (e) {
      state = state.copyWith(loadingDatabases: false, error: 'Lỗi không xác định: $e');
    }
  }

  Future<void> selectDatabase(NotionDatabaseInfo db) async {
    final changed = state.config.databaseId != db.id;
    await _persist(state.config.copyWith(databaseId: db.id, databaseTitle: db.title));
    state = state.copyWith(
      drafts: changed ? const [] : null,
      clearError: true,
    );
  }

  /// Xoá token và database đã chọn khỏi máy.
  Future<void> disconnect() async {
    await _persist(state.config.copyWith(clearToken: true, clearDatabase: true));
    state = state.copyWith(drafts: const [], databases: const [], clearError: true);
  }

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
      state = state.copyWith(error: 'Chưa kết nối Notion hoặc chưa chọn database.');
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
          url: row.text(mapping.urlProp),
          existing: byTitle[_normalizeTitle(title)],
        ));
      }
      state = state.copyWith(drafts: drafts, loading: false);
    } on NotionApiException catch (e) {
      state = state.copyWith(
        loading: false,
        error: e.statusCode == 401
            ? 'Kết nối Notion đã hết hiệu lực. Hãy bấm "Kết nối lại".'
            : e.statusCode == 404
                ? 'Không tìm thấy database. Bấm "Đổi database", hoặc "Cấp quyền thêm" để chia sẻ lại trang chứa danh sách truyện.'
                : 'Lỗi Notion API (${e.statusCode}): ${e.message}',
      );
    } catch (e) {
      state = state.copyWith(loading: false, error: 'Lỗi không xác định: $e');
    }
  }

  /// Nhập các mục đã chọn.
  ///
  /// Truyện MỚI: tạo đầy đủ từ Notion.
  /// Truyện ĐÃ CÓ: chỉ bổ sung, không ghi đè dữ liệu của bạn:
  ///  - chapter: chỉ lấy của Notion khi CAO HƠN chapter trong app;
  ///  - ghi chú (notes): chỉ điền khi đang trống;
  ///  - tags: chỉ điền khi đang trống;
  ///  - trạng thái: chỉ điền khi truyện chưa từng có nhãn Notion
  ///    (còn lại để đồng bộ 2 chiều xử lý, vì nó so với lần đồng bộ trước);
  ///  - link đọc: chỉ điền khi đang trống.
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
        final localChapter = existing.lastReadChapter ?? existing.currentChapter;
        final notionChapter = draft.chapters;
        final takeNotionChapter =
            notionChapter != null && (localChapter == null || notionChapter > localChapter);
        final hasLabel = (existing.customStatusLabel ?? '').trim().isNotEmpty;
        final notesBlank = (existing.notes ?? '').trim().isEmpty;
        final linkBlank = (existing.sourceUrl ?? '').trim().isEmpty;

        // copyWith: tham số null = giữ nguyên giá trị hiện có.
        final updated = existing.copyWith(
          status: hasLabel ? null : draft.mappedStatus,
          customStatusLabel: hasLabel ? null : draft.customStatusLabel,
          currentChapter: takeNotionChapter ? notionChapter : null,
          lastReadChapter: takeNotionChapter ? notionChapter : null,
          rating: draft.rating,
          tags: existing.tags.isEmpty && draft.genres.isNotEmpty ? draft.genres : null,
          notes: notesBlank ? notes : null,
          updatedAt: now,
          notionPageId: draft.row.pageId,
          sourceUrl: linkBlank ? draft.url : null,
          sourceWebsite: linkBlank ? Uri.tryParse(draft.url ?? '')?.host : null,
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
          sourceUrl: draft.url,
          sourceWebsite: draft.url == null ? null : Uri.tryParse(draft.url!)?.host,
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
      state = state.copyWith(error: 'Chưa kết nối Notion hoặc chưa chọn database.');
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
