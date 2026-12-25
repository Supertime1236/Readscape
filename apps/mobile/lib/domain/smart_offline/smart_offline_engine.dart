import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'chapter_allocation.dart';
import 'chapter_url.dart';
import 'download_manager.dart';
import 'image_policy.dart';
import 'priority_score.dart';
import 'smart_models.dart';
import 'storage_budget.dart';

class SmartSettings {
  const SmartSettings({
    this.enabled = true,
    this.preloadCount = 3,
    this.autoFollowed = true,
    this.wifiOnly = true,
    this.mode = ImageMode.saveStorage,
    this.limitBytes = 1024 * 1024 * 1024,
  });

  final bool enabled;
  final int preloadCount;
  final bool autoFollowed;
  final bool wifiOnly;
  final ImageMode mode;
  final int limitBytes;
}

class StoryInfo {
  const StoryInfo({
    required this.id,
    required this.title,
    required this.url,
    required this.readingChapter,
    required this.followed,
    this.lastReadAt,
  });

  final String id;
  final String title;

  /// Link trang đọc của chapter [readingChapter] (dùng để suy ra link các chapter khác).
  final String url;
  final int readingChapter;

  /// Đang theo dõi: bộ đang đọc, chưa hoàn thành và chưa bỏ.
  final bool followed;
  final DateTime? lastReadAt;
}

abstract class ChapterSource {
  /// Danh sách ảnh của một trang chapter. Rỗng nếu chapter không tồn tại hoặc không đọc được.
  Future<List<String>> imagesFor(String chapterPageUrl);
}

abstract class ActivityPort {
  Future<ReadingActivity> activityFor(String storyId, DateTime now);
}

class CycleReport {
  const CycleReport({this.probed = 0, this.enqueued = 0, this.skipped});

  final int probed;
  final int enqueued;

  /// Lý do không chạy (nếu có).
  final String? skipped;
}

/// Điều phối Smart Offline: lưu chapter đang đọc, tải trước các chapter kế, cập nhật truyện đang theo dõi,
/// tính điểm ưu tiên và giữ dung lượng trong giới hạn.
class SmartOfflineEngine {
  SmartOfflineEngine({
    required this.manager,
    required this.source,
    required this.activity,
    required this.settings,
    required this.stories,
    DateTime Function()? clock,
    this.scorer = const PriorityScorer(),
    this.allocation = const ChapterAllocation(),
    this.followedProbeInterval = const Duration(hours: 6),
    this.activeWindow = const Duration(minutes: 10),
    this.maxProbesPerCycle = 12,
  }) : _clock = clock ?? DateTime.now;

  final DownloadManager manager;
  final ChapterSource source;
  final ActivityPort activity;
  final SmartSettings Function() settings;
  final Future<List<StoryInfo>> Function() stories;
  final PriorityScorer scorer;
  final ChapterAllocation allocation;
  final Duration followedProbeInterval;
  final Duration activeWindow;
  final int maxProbesPerCycle;
  final DateTime Function() _clock;

  final Map<String, DateTime> _lastProbe = {};
  final Map<String, double> _priorities = {};
  bool _probeLoaded = false;
  bool _cycleRunning = false;
  String? _activeStoryId;
  DateTime? _activeAt;

  Map<String, double> get priorities => Map.unmodifiable(_priorities);

  File get _probeFile => File('${manager.root.path}/probe.json');

  Future<void> _loadProbe() async {
    if (_probeLoaded) return;
    _probeLoaded = true;
    try {
      if (await _probeFile.exists()) {
        final m = jsonDecode(await _probeFile.readAsString()) as Map<String, dynamic>;
        m.forEach((k, v) {
          final t = DateTime.tryParse('$v');
          if (t != null) _lastProbe[k] = t;
        });
      }
    } catch (_) {}
  }

  Future<void> _saveProbe() async {
    try {
      await _probeFile.writeAsString(jsonEncode({for (final e in _lastProbe.entries) e.key: e.value.toIso8601String()}));
    } catch (_) {}
  }

  Future<double> _priority(String storyId) async {
    final a = await activity.activityFor(storyId, _clock());
    final p = scorer.score(a, _clock()).score;
    _priorities[storyId] = p;
    return p;
  }

  // ------------------------------------------------------------ đang đọc

  /// Gọi khi người dùng mở một chapter để đọc. Lưu chapter này rồi tải trước các chapter kế.
  Future<void> onChapterOpened(StoryInfo story, {List<String>? imageUrls}) async {
    final s = settings();
    if (!s.enabled) return;
    _activeStoryId = story.id;
    _activeAt = _clock();
    await _loadProbe();

    final priority = await _priority(story.id);
    manager.touch('${story.id}/${story.readingChapter}');

    var images = imageUrls ?? const <String>[];
    if (images.isEmpty && await manager.gate.allowed()) {
      images = await source.imagesFor(story.url);
    }
    if (images.isNotEmpty) {
      await manager.enqueue(ChapterJob(
        storyId: story.id,
        chapter: story.readingChapter,
        urls: images,
        referer: story.url,
        priority: priority,
        isCurrent: true,
      ));
    }
    await _planAhead(story, want: s.preloadCount, priority: priority, budgetProbes: s.preloadCount + 1);
  }

  // ------------------------------------------------------------ kế hoạch tải

  /// Đảm bảo có [want] chapter kế tiếp (tính cả chapter đã có, đang chờ, và mới tìm thấy).
  /// Trả về số chapter mới đưa vào hàng đợi.
  Future<({int enqueued, int probed})> _planAhead(
    StoryInfo story, {
    required int want,
    required double priority,
    required int budgetProbes,
  }) async {
    var stock = 0;
    var enqueued = 0;
    var probed = 0;
    var n = story.readingChapter;
    while (stock < want && probed < budgetProbes) {
      n++;
      final key = '${story.id}/$n';
      final e = manager.entry(key);
      final queued = e != null && e.state != SmartState.failed;
      if (queued) {
        stock++;
        continue;
      }
      if (!await manager.gate.allowed()) break;
      final url = deriveChapterUrl(story.url, story.readingChapter, n);
      if (url == null) break;
      probed++;
      final images = await source.imagesFor(url);
      if (images.isEmpty) break; // chapter chưa ra hoặc không đọc được
      final ok = await manager.enqueue(ChapterJob(
        storyId: story.id,
        chapter: n,
        urls: images,
        referer: url,
        priority: priority,
      ));
      if (ok) enqueued++;
      stock++;
    }
    return (enqueued: enqueued, probed: probed);
  }

  /// Quét các truyện đang theo dõi: tính điểm, chia chỉ tiêu chapter, tải chapter mới, dọn dung lượng.
  Future<CycleReport> runCycle({bool force = false}) async {
    final s = settings();
    if (!s.enabled) return const CycleReport(skipped: 'tắt');
    if (_cycleRunning) return const CycleReport(skipped: 'đang chạy');
    _cycleRunning = true;
    try {
      await _loadProbe();
      final list = await stories();
      final scored = <ScoredComic>[];
      for (final st in list) {
        final p = await _priority(st.id);
        scored.add(ScoredComic(id: st.id, score: p, followed: st.followed, lastReadAt: st.lastReadAt));
      }
      await enforceBudget();

      if (!s.autoFollowed) return const CycleReport(skipped: 'không tự cập nhật truyện theo dõi');
      if (!await manager.gate.allowed()) return const CycleReport(skipped: 'không có Wi-Fi');

      var targets = allocation.allocate(scored);
      final free = await manager.storage.freeBytes();
      final b = manager.budget();
      // Bộ nhớ gần đầy (theo giới hạn người dùng hoặc theo dung lượng trống của máy): giảm chỉ tiêu.
      var pressure = b.usedRatio(manager.usedBytes);
      if (free < b.safeFreeBytes * 1.5) pressure = math.max(pressure, 0.9);
      targets = allocation.scaleForPressure(targets, pressure);

      var probed = 0;
      var enqueued = 0;
      final order = [...list]..sort((a, b) => (_priorities[b.id] ?? 0).compareTo(_priorities[a.id] ?? 0));
      for (final st in order) {
        if (probed >= maxProbesPerCycle) break;
        if (!st.followed) continue; // đã bỏ theo dõi: không tải tự động
        final isActive = _activeStoryId == st.id &&
            _activeAt != null &&
            _clock().difference(_activeAt!) < activeWindow;
        var want = targets[st.id] ?? 0;
        if (isActive) want = math.max(want, s.preloadCount);
        if (want <= 0) continue;
        final last = _lastProbe[st.id];
        if (!force && !isActive && last != null && _clock().difference(last) < followedProbeInterval) continue;

        final r = await _planAhead(
          st,
          want: want,
          priority: _priorities[st.id] ?? 0,
          budgetProbes: math.min(want + 1, maxProbesPerCycle - probed),
        );
        probed += r.probed;
        enqueued += r.enqueued;
        _lastProbe[st.id] = _clock();
      }
      await _saveProbe();
      return CycleReport(probed: probed, enqueued: enqueued);
    } finally {
      _cycleRunning = false;
    }
  }

  // ------------------------------------------------------------ dung lượng

  /// Giữ dung lượng trong giới hạn của người dùng và trên ngưỡng trống an toàn của máy.
  /// Chỉ xoá chapter tự tải; chapter đang tải hoặc đang đọc được bảo vệ.
  Future<int> enforceBudget() async {
    final b = manager.budget();
    final free = await manager.storage.freeBytes();
    final over = manager.usedBytes - b.limitBytes;
    final short = b.safeFreeBytes - free;
    final needed = math.max(over, short);
    if (needed <= 0) return 0;

    final list = await stories();
    final protectedKeys = <String>{
      ...manager.activeKeys,
      for (final st in list) '${st.id}/${st.readingChapter}',
    };
    final candidates = [
      for (final e in manager.entries)
        if (e.state == SmartState.completed)
          EvictionCandidate(
            key: e.key,
            bytes: e.bytes,
            priority: _priorities[e.storyId] ?? 0,
            lastOpenedAt: e.lastOpenedAt ?? e.verifiedAt ?? e.createdAt,
            protected: protectedKeys.contains(e.key),
          ),
    ];
    final plan = planEviction(candidates, needed);
    if (plan.keys.isEmpty) return 0;
    return manager.deleteEntries(plan.keys, protectedKeys: protectedKeys);
  }
}
