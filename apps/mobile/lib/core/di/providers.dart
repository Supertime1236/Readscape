import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/library_controller.dart';
import '../time/clock.dart';
import '../../data/local/app_database.dart';
import '../../data/local/cover_cache_store.dart';
import '../../data/local/notion_config_store.dart';
import '../../data/repositories/drift_repositories.dart';
import '../../domain/adapters/website_adapter.dart';
import '../../domain/ai/ai_service.dart';
import '../../domain/ai/builtin_ai.dart';
import '../../domain/detection/chapter_detector.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/records.dart';
import '../../domain/models/story.dart';
import '../../domain/notion/notion_service.dart';
import '../../domain/repositories/repositories.dart';
import '../../domain/services/cover_image_service.dart';
import '../../domain/services/offline_service.dart';
import '../../domain/services/reading_notification_service.dart';
import '../../domain/services/reading_service.dart';
import '../../domain/services/sync_conflict_resolver.dart';
import '../../domain/services/url_import_service.dart';
import '../../domain/services/anilist_service.dart';

final clockProvider = Provider<Clock>((ref) => const Clock());

final databaseProvider = Provider<AppDatabase>((ref) {
  throw StateError('databaseProvider must be overridden in main()');
});

final storyRepositoryProvider = Provider<StoryRepository>((ref) {
  return DriftStoryRepository(ref.watch(databaseProvider));
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return DriftSettingsRepository(ref.watch(databaseProvider));
});

final dailyRepositoryProvider = Provider<DailyRecordRepository>((ref) {
  return DriftDailyRecordRepository(ref.watch(databaseProvider));
});


final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  return DriftHistoryRepository(ref.watch(databaseProvider));
});

final queueRepositoryProvider = Provider<QueueRepository>((ref) {
  return DriftQueueRepository(ref.watch(databaseProvider));
});

final sessionRepositoryProvider = Provider<SessionRepository>((ref) {
  return DriftSessionRepository(ref.watch(databaseProvider));
});

final characterRepositoryProvider = Provider<CharacterRepository>((ref) {
  return DriftCharacterRepository(ref.watch(databaseProvider));
});

final bookmarkRepositoryProvider = Provider<BookmarkRepository>((ref) {
  return DriftBookmarkRepository(ref.watch(databaseProvider));
});

final exportRepositoryProvider = Provider<ExportRepository>((ref) {
  return DriftExportRepository(ref.watch(databaseProvider), ref.watch(storyRepositoryProvider));
});

final storiesProvider = StreamProvider<List<Story>>((ref) {
  return ref.watch(storyRepositoryProvider).watchAll();
});

final settingsProvider = StreamProvider<UserSettings>((ref) {
  return ref.watch(settingsRepositoryProvider).watch();
});

final todayRecordProvider = StreamProvider<DailyReadingRecord>((ref) {
  final clock = ref.watch(clockProvider);
  final now = clock.now();
  // Qua nửa đêm thì theo dõi bản ghi của ngày mới.
  final midnight = DateTime(now.year, now.month, now.day + 1);
  final timer = Timer(midnight.difference(now) + const Duration(seconds: 1), ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return ref.watch(dailyRepositoryProvider).watch(now);
});

final queueProvider = StreamProvider<List<QueueItem>>((ref) {
  return ref.watch(queueRepositoryProvider).watch();
});

final activeStoryIdProvider = StateProvider<String?>((ref) => null);

/// Bottom-nav index for [AppShell]. Home/Library can switch to Reading without stacking routes.
final shellTabIndexProvider = StateProvider<int>((ref) => 0);
/// True while InAppBrowserScreen is the one actively tracking reading time
/// (timer + notification), so ReadingScreen's own background timer skips
/// those side effects instead of double-counting minutes.
final inAppBrowserActiveProvider = StateProvider<bool>((ref) => false);

/// The story the app currently treats as "being read": the one picked via
/// "Đổi bộ" (activeStoryIdProvider) if it still exists, otherwise the most
/// recently read story with status == reading, otherwise the first story.
/// Shared by the Reading screen, the reading timer and the floating bubble
/// so they can never disagree about which story that is.
final currentStoryProvider = Provider<Story?>((ref) {
  final stories = ref.watch(storiesProvider).valueOrNull ?? const <Story>[];
  final activeId = ref.watch(activeStoryIdProvider);

  if (activeId != null) {
    for (final s in stories) {
      if (s.id == activeId) return s;
    }
  }
  final reading = stories.where((s) => s.status == StoryStatus.reading).toList()
    ..sort((a, b) => (b.lastReadAt ?? b.updatedAt).compareTo(a.lastReadAt ?? a.updatedAt));
  if (reading.isNotEmpty) return reading.first;
  return stories.isNotEmpty ? stories.first : null;
});

final readingServiceProvider = Provider<ReadingService>((ref) {
  return ReadingService(
    stories: ref.watch(storyRepositoryProvider),
    daily: ref.watch(dailyRepositoryProvider),
    history: ref.watch(historyRepositoryProvider),
    sessions: ref.watch(sessionRepositoryProvider),
    settings: ref.watch(settingsRepositoryProvider),
    clock: ref.watch(clockProvider),
  );
});

final chapterDetectorProvider = Provider<ChapterDetector>((ref) => ChapterDetector());

final adapterRegistryProvider = Provider<WebsiteAdapterRegistry>((ref) {
  final detector = ref.watch(chapterDetectorProvider);
  return WebsiteAdapterRegistry([
    GenericUrlAdapter((u, t) => detector.detect(url: u.toString(), title: t).chapter),
  ]);
});

final urlImportServiceProvider = Provider<UrlImportService>((ref) {
  return UrlImportService(
    registry: ref.watch(adapterRegistryProvider),
    detector: ref.watch(chapterDetectorProvider),
    threshold: () =>
        ref.read(settingsProvider).asData?.value.chapterConfidenceThreshold ?? 0.8,
  );
});

final offlineServiceProvider = Provider<OfflineService>((ref) => OfflineService());

final aiServiceProvider = Provider<AIService>((ref) {
  final settings = ref.watch(settingsProvider).valueOrNull;
  final ai = effectiveAi(settings);
  return AIService({
    'local': LocalAIProvider(),
    'cloud': CloudAIProvider(
      endpoint: ai.endpoint,
      apiKey: ai.apiKey,
      model: ai.model,
      // AI dựng sẵn tự chọn model trên Worker, chỉ key riêng mới đổi được.
      taskModel: ai.model == kBuiltinAiModel
          ? null
          : (task) async =>
              (await SharedPreferences.getInstance()).getString('ai_model_$task'),
    ),
  });
});

final syncResolverProvider = Provider<SyncConflictResolver>((ref) {
  return const SyncConflictResolver();
});

final libraryControllerProvider =
    AsyncNotifierProvider<LibraryController, void>(LibraryController.new);

final notionConfigStoreProvider = Provider<NotionConfigStore>((ref) => NotionConfigStore());

final notionServiceProvider = Provider<NotionService>((ref) {
  final service = NotionService();
  ref.onDispose(service.dispose);
  return service;
});

final coverCacheStoreProvider = Provider<CoverCacheStore>((ref) => CoverCacheStore());

final _localNotificationsPluginProvider =
    Provider<FlutterLocalNotificationsPlugin>((ref) => FlutterLocalNotificationsPlugin());

final readingNotificationServiceProvider = Provider<ReadingNotificationService>((ref) {
  return ReadingNotificationService(ref.read(_localNotificationsPluginProvider));
});

final aniListServiceProvider = Provider<AniListService>((ref) {
  final service = AniListService();
  ref.onDispose(service.dispose);
  return service;
});

final coverImageServiceProvider = Provider<CoverImageService>((ref) {
  final service = CoverImageService();
  ref.onDispose(service.dispose);
  return service;
});

/// Resolves (and caches) a cover image URL for a story. Returns null if
/// none was found — callers should fall back to a letter avatar.
final coverUrlProvider = FutureProvider.family<String?, Story>((ref, story) async {
  final cache = ref.read(coverCacheStoreProvider);
  final cached = await cache.get(story.id);
  if (cached != null) return cached.isEmpty ? null : cached;

  final covers = ref.read(coverImageServiceProvider);
  final before = covers.failures;
  final url = await covers.findCoverUrl(story.title);
  if (url != null || covers.failures == before) await cache.set(story.id, url ?? '');
  return url;
});