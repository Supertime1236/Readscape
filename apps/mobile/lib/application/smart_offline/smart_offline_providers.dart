import 'dart:async';
import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/di/providers.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/story.dart';
import '../../domain/smart_offline/download_manager.dart';
import '../../domain/smart_offline/priority_score.dart';
import '../../domain/smart_offline/reading_activity.dart';
import '../../domain/smart_offline/smart_models.dart';
import '../../domain/smart_offline/smart_offline_engine.dart';
import '../../domain/smart_offline/storage_budget.dart';
import 'smart_offline_adapters.dart';
import 'smart_offline_settings.dart';


final smartGateProvider = Provider<ConnectivityGate>((ref) {
  return ConnectivityGate(wifiOnly: () => ref.read(smartOfflineSettingsProvider).wifiOnly);
});

final smartManagerProvider = FutureProvider<DownloadManager>((ref) async {
  final docs = await getApplicationDocumentsDirectory();
  final manager = DownloadManager(
    root: smartRootIn(docs),
    fetcher: HttpImageFetcher(),
    gate: ref.read(smartGateProvider),
    storage: DiskStorageInfo(),
    budget: () => StorageBudget(limitBytes: ref.read(smartOfflineSettingsProvider).limitBytes),
    mode: () => ref.read(smartOfflineSettingsProvider).mode,
    optimizer: FlutterImageOptimizer(),
  );
  await manager.init();
  ref.onDispose(manager.dispose);
  return manager;
});

/// Điểm ưu tiên tính từ phiên đọc và lịch sử đọc có sẵn trong cơ sở dữ liệu.
class _DbActivity implements ActivityPort {
  _DbActivity(this.ref);
  final Ref ref;

  @override
  Future<ReadingActivity> activityFor(String storyId, DateTime now) async {
    final sessions = await ref.read(sessionRepositoryProvider).forStory(storyId);
    final history = await ref.read(historyRepositoryProvider).forStory(storyId);
    return buildActivity(
      storyId: storyId,
      now: now,
      sessions: [
        for (final s in sessions)
          SessionLite(storyId: s.storyId, startedAt: s.startedAt, lastSeenAt: s.lastSeenAt, completed: s.completed),
      ],
      history: [
        for (final h in history) HistoryLite(storyId: h.storyId, chapter: h.chapter, readAt: h.readAt),
      ],
    );
  }
}

StoryInfo? _toInfo(Story s) {
  final url = (s.sourceUrl ?? '').trim();
  final chapter = s.currentChapter ?? s.lastReadChapter;
  if (url.isEmpty || chapter == null || chapter <= 0) return null;
  return StoryInfo(
    id: s.id,
    title: s.title,
    url: url,
    readingChapter: chapter,
    // "Đang theo dõi" là truyện đang đọc. Hoàn thành, bỏ, hoặc để dành thì không tự tải.
    followed: s.status == StoryStatus.reading,
    lastReadAt: s.updatedAt,
  );
}

final smartEngineProvider = FutureProvider<SmartOfflineEngine>((ref) async {
  final manager = await ref.watch(smartManagerProvider.future);
  return SmartOfflineEngine(
    manager: manager,
    source: HtmlChapterSource(),
    activity: _DbActivity(ref),
    settings: () => ref.read(smartOfflineSettingsProvider),
    stories: () async {
      final all = await ref.read(storyRepositoryProvider).getAll();
      return [for (final s in all) ?_toInfo(s)];
    },
  );
});

/// Số liệu hiển thị trong Cài đặt.
class SmartStats {
  const SmartStats({
    required this.usedBytes,
    required this.comics,
    required this.chapters,
    required this.byState,
    required this.paused,
    this.progress,
  });

  final int usedBytes;
  final int comics;
  final int chapters;
  final Map<SmartState, int> byState;
  final bool paused;

  /// Tiến trình của các chap chưa xong (0..1), null nếu không còn chap nào.
  final double? progress;
}

final smartStatsProvider = StreamProvider<SmartStats>((ref) async* {
  final manager = await ref.watch(smartManagerProvider.future);
  SmartStats snap() {
    final done = manager.entries.where((e) => e.state == SmartState.completed).toList();
    final byState = <SmartState, int>{};
    for (final e in manager.entries) {
      byState[e.state] = (byState[e.state] ?? 0) + 1;
    }
    final pending = manager.entries
        .where((e) => e.state != SmartState.completed && e.state != SmartState.failed)
        .toList();
    return SmartStats(
      progress: pending.isEmpty
          ? null
          : pending.fold<double>(0, (a, e) => a + e.progress) / pending.length,
      usedBytes: manager.usedBytes,
      comics: done.map((e) => e.storyId).toSet().length,
      chapters: done.length,
      byState: byState,
      paused: manager.isPaused,
    );
  }

  yield snap();
  await for (final _ in manager.changes) {
    yield snap();
  }
});

/// Gọi khi người dùng đang đọc một chapter. Lỗi không bao giờ được làm hỏng việc đọc.
Future<void> smartOfflineChapterOpened(
  WidgetRef ref, {
  required Story story,
  required String url,
  required int chapter,
  required List<String> imageUrls,
}) async {
  try {
    final engine = await ref.read(smartEngineProvider.future);
    await engine.onChapterOpened(
      StoryInfo(
        id: story.id,
        title: story.title,
        url: url,
        readingChapter: chapter,
        followed: story.status == StoryStatus.reading,
        lastReadAt: DateTime.now(),
      ),
      imageUrls: imageUrls,
    );
  } catch (_) {}
}

/// Lập lịch trong lúc app đang mở: khi mở app, khi quay lại app, khi mạng đổi, và mỗi 30 phút.
/// Android/iOS không cho app chạy nền liên tục, nên khi app bị đóng thì việc tải sẽ dừng và tiếp tục ở lần mở sau.
class SmartOfflineScheduler with WidgetsBindingObserver {
  SmartOfflineScheduler(this.ref);

  final Ref ref;
  StreamSubscription<List<ConnectivityResult>>? _net;
  Timer? _debounce;
  Timer? _periodic;
  DateTime? _lastCycle;
  bool _started = false;

  void start() {
    if (_started) return;
    _started = true;
    WidgetsBinding.instance.addObserver(this);
    _net = Connectivity().onConnectivityChanged.listen((_) {
      _debounce?.cancel();
      _debounce = Timer(const Duration(seconds: 4), () async {
        ref.read(smartGateProvider).invalidate();
        await _resumeAndCycle(force: false);
      });
    });
    _periodic = Timer.periodic(const Duration(minutes: 30), (_) => _resumeAndCycle(force: false));
    Timer(const Duration(seconds: 20), () => _resumeAndCycle(force: false));
  }

  /// Gọi khi cài đặt đổi: bật lại thì chạy ngay, hạ giới hạn thì dọn bớt.
  void onSettingsChanged(SmartSettings? prev, SmartSettings next) {
    if (prev == null) return;
    if (!prev.enabled && next.enabled) unawaited(_resumeAndCycle(force: true));
    if (next.limitBytes < prev.limitBytes) unawaited(_enforce());
  }

  Future<void> _enforce() async {
    try {
      final engine = await ref.read(smartEngineProvider.future);
      await engine.enforceBudget();
    } catch (_) {}
  }

  Future<void> _resumeAndCycle({required bool force}) async {
    final s = ref.read(smartOfflineSettingsProvider);
    if (!s.enabled) return;
    final last = _lastCycle;
    if (!force && last != null && DateTime.now().difference(last) < const Duration(minutes: 15)) {
      // Vẫn thử chạy tiếp hàng đợi đang dừng vì mất mạng.
      try {
        final m = await ref.read(smartManagerProvider.future);
        await m.resume();
      } catch (_) {}
      return;
    }
    _lastCycle = DateTime.now();
    try {
      final manager = await ref.read(smartManagerProvider.future);
      final engine = await ref.read(smartEngineProvider.future);
      await manager.resume();
      await engine.runCycle(force: force);
    } catch (_) {}
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(smartGateProvider).invalidate();
      unawaited(_resumeAndCycle(force: false));
    }
  }

  /// Xoá chap tự tải đã đọc qua (nhỏ hơn chap hiện tại). Không đụng chap tải tay.
  Future<void> pruneRead(List<Story> stories) async {
    try {
      final manager = await ref.read(smartManagerProvider.future);
      final current = {
        for (final s in stories) s.id: s.currentChapter ?? s.lastReadChapter ?? 0,
      };
      final old = [
        for (final e in manager.entries)
          if (e.chapter < (current[e.storyId] ?? 0)) '${e.storyId}/${e.chapter}',
      ];
      if (old.isNotEmpty) await manager.deleteEntries(old);
    } catch (_) {}
  }

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _net?.cancel();
    _debounce?.cancel();
    _periodic?.cancel();
  }
}

final smartSchedulerProvider = Provider<SmartOfflineScheduler>((ref) {
  final s = SmartOfflineScheduler(ref);
  ref.listen<SmartSettings>(smartOfflineSettingsProvider, s.onSettingsChanged);
  ref.listen(storiesProvider, (_, next) {
    final stories = next.valueOrNull;
    if (stories != null) unawaited(s.pruneRead(stories));
  });
  ref.onDispose(s.dispose);
  return s;
});

/// Chuyển kết quả JavaScript (chuỗi JSON, có thể bị bọc thêm một lớp) thành danh sách link ảnh.
List<String> parseJsUrlList(Object? raw) {
  if (raw == null) return const [];

  Object? value = raw;
  if (value is String) {
    value = value.trim();
    if (value.isEmpty) return const [];
    try {
      value = jsonDecode(value);
    } catch (_) {
      return const [];
    }
  }

  // Một số WebView trả JSON đã encode thêm một lớp.
  for (var i = 0; i < 2 && value is String; i++) {
    try {
      value = jsonDecode(value.trim());
    } catch (_) {
      break;
    }
  }

  if (value is! List) return const [];
  return [
    for (final item in value)
      if (item is String && item.trim().isNotEmpty) item.trim(),
  ];
}
