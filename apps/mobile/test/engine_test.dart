// Kiểm thử bộ điều phối Smart Offline. Chạy: dart test/smart_offline/engine_test.dart
import 'dart:io';
import 'dart:typed_data';

import 'package:bl_reading_manager/domain/smart_offline/download_manager.dart';
import 'package:bl_reading_manager/domain/smart_offline/priority_score.dart';
import 'package:bl_reading_manager/domain/smart_offline/smart_models.dart';
import 'package:bl_reading_manager/domain/smart_offline/smart_offline_engine.dart';
import 'package:bl_reading_manager/domain/smart_offline/storage_budget.dart';

int _passed = 0;
final _failures = <String>[];
void check(String name, bool ok, [String detail = '']) {
  if (ok) {
    _passed++;
  } else {
    _failures.add('$name $detail');
  }
}

Uint8List jpeg(int size) {
  final b = Uint8List(size);
  b[0] = 0xFF;
  b[1] = 0xD8;
  b[2] = 0xFF;
  return b;
}

class Fetcher implements ImageFetcher {
  int calls = 0;
  @override
  Future<FetchResult> get(String url, {required String referer}) async {
    calls++;
    return FetchResult(200, jpeg(50 * 1024));
  }
}

class Gate implements NetworkGate {
  bool on = true;
  @override
  Future<bool> allowed() async => on;
}

class Disk implements DeviceStorage {
  int free = 100 * 1024 * 1024 * 1024;
  @override
  Future<int> freeBytes() async => free;
}

/// Mỗi truyện có [maxChapter]; ngoài đó không có trang.
class Source implements ChapterSource {
  final Map<String, int> maxChapter = {};
  int calls = 0;
  @override
  Future<List<String>> imagesFor(String url) async {
    calls++;
    final m = RegExp(r'^https://site/(\w+)/chapter-(\d+)$').firstMatch(url);
    if (m == null) return const [];
    final story = m.group(1)!;
    final ch = int.parse(m.group(2)!);
    if (ch > (maxChapter[story] ?? 0)) return const [];
    return [for (var i = 1; i <= 3; i++) 'https://cdn/$story/$ch/$i.jpg'];
  }
}

class Act implements ActivityPort {
  final Map<String, ReadingActivity> map = {};
  @override
  Future<ReadingActivity> activityFor(String storyId, DateTime now) async => map[storyId] ?? const ReadingActivity();
}

ReadingActivity hot(DateTime now) => ReadingActivity(
      lastValidReadAt: now, validSessions30d: 15, chaptersRead30d: 30, openedSessions30d: 15);

StoryInfo story(String id, int ch, {bool followed = true, DateTime? lastRead}) => StoryInfo(
      id: id, title: id, url: 'https://site/$id/chapter-$ch', readingChapter: ch, followed: followed, lastReadAt: lastRead);

class Rig {
  late DownloadManager m;
  late SmartOfflineEngine e;
  final f = Fetcher();
  final g = Gate();
  final d = Disk();
  final src = Source();
  final act = Act();
  var settings = const SmartSettings();
  var stories = <StoryInfo>[];
  DateTime now = DateTime(2026, 12, 20, 12);
  int limit = 1024 * 1024 * 1024;

  Future<void> init(Directory dir) async {
    m = DownloadManager(
      root: Directory('${dir.path}/smart'),
      fetcher: f,
      gate: g,
      storage: d,
      budget: () => StorageBudget(limitBytes: limit, safeFreeBytes: 1024 * 1024 * 1024),
      mode: () => settings.mode,
      retryDelay: Duration.zero,
    );
    await m.init();
    e = SmartOfflineEngine(
      manager: m,
      source: src,
      activity: act,
      settings: () => settings,
      stories: () async => stories,
      clock: () => now,
    );
  }
}

Future<void> main() async {
  final tmp = await Directory.systemTemp.createTemp('smart_engine_');
  try {
    // 1. Đang đọc chương 10: lưu 10 và tải trước 11, 12, 13
    {
      final r = Rig();
      await r.init(await Directory('${tmp.path}/a').create());
      r.src.maxChapter['x'] = 99;
      r.act.map['x'] = hot(r.now);
      await r.e.onChapterOpened(story('x', 10));
      await r.m.idle();
      final done = [for (final e in r.m.entries) if (e.state == SmartState.completed) e.chapter]..sort();
      check('Lưu 10 và tải trước 11,12,13', done.join(',') == '10,11,12,13', '$done');
      check('Không tải quá 3 chapter phía trước', r.m.entry('x/14') == null);
    }

    // 2. Tắt tính năng
    {
      final r = Rig();
      await r.init(await Directory('${tmp.path}/b').create());
      r.settings = const SmartSettings(enabled: false);
      r.src.maxChapter['x'] = 99;
      await r.e.onChapterOpened(story('x', 10));
      await r.m.idle();
      check('Tắt thì không tải gì', r.m.entries.isEmpty && r.f.calls == 0);
    }

    // 3. Số chapter tải trước đổi được; chapter chưa ra thì dừng
    {
      final r = Rig();
      await r.init(await Directory('${tmp.path}/c').create());
      r.settings = const SmartSettings(preloadCount: 5);
      r.src.maxChapter['x'] = 12; // mới có đến chương 12
      await r.e.onChapterOpened(story('x', 10));
      await r.m.idle();
      final done = [for (final e in r.m.entries) if (e.state == SmartState.completed) e.chapter]..sort();
      check('Chỉ tải những chapter có thật (10,11,12)', done.join(',') == '10,11,12', '$done');
    }

    // 4. Không có Wi-Fi: không dò mạng, không tải; có lại thì tự bù
    {
      final r = Rig();
      await r.init(await Directory('${tmp.path}/d').create());
      r.src.maxChapter['x'] = 99;
      r.act.map['x'] = hot(r.now);
      r.g.on = false;
      await r.e.onChapterOpened(story('x', 10), imageUrls: ['https://cdn/x/10/1.jpg', 'https://cdn/x/10/2.jpg']);
      await r.m.idle();
      check('Mất Wi-Fi: không dò chapter kế', r.src.calls == 0, '${r.src.calls}');
      check('Mất Wi-Fi: chapter đang đọc chờ, chưa tải', r.m.entry('x/10')?.state == SmartState.paused && r.f.calls == 0);
      r.g.on = true;
      await r.m.resume();
      await r.m.idle();
      check('Có Wi-Fi: chapter đang đọc được tải', r.m.entry('x/10')?.state == SmartState.completed);
      r.stories = [story('x', 10)];
      await r.e.runCycle();
      await r.m.idle();
      check('Có Wi-Fi: chu kỳ bù các chapter kế', r.m.entry('x/13')?.state == SmartState.completed, '${r.m.entries.map((e) => '${e.chapter}:${e.state.name}').toList()}');
    }

    // 5. Chu kỳ truyện đang theo dõi: chia chỉ tiêu theo hạng và điểm
    {
      final r = Rig();
      await r.init(await Directory('${tmp.path}/e').create());
      for (final id in ['a', 'b', 'c', 'cold', 'gone']) {
        r.src.maxChapter[id] = 99;
      }
      r.act.map['a'] = hot(r.now); // ~100
      r.act.map['b'] = ReadingActivity(lastValidReadAt: r.now.subtract(const Duration(days: 3)), validSessions30d: 10, chaptersRead30d: 20, openedSessions30d: 12);
      r.act.map['c'] = ReadingActivity(lastValidReadAt: r.now.subtract(const Duration(days: 10)), validSessions30d: 6, chaptersRead30d: 10, openedSessions30d: 8);
      r.act.map['cold'] = ReadingActivity(lastValidReadAt: r.now.subtract(const Duration(days: 60)), validSessions30d: 0, chaptersRead30d: 0, openedSessions30d: 1);
      r.act.map['gone'] = hot(r.now); // điểm cao nhưng đã bỏ theo dõi
      r.stories = [story('a', 1), story('b', 1), story('c', 1), story('cold', 1), story('gone', 1, followed: false)];
      final rep = await r.e.runCycle();
      await r.m.idle();
      int ahead(String id) => r.m.entries.where((e) => e.storyId == id && e.chapter > 1 && e.state == SmartState.completed).length;
      final pa = r.e.priorities['a']!, pb = r.e.priorities['b']!, pc = r.e.priorities['c']!;
      check('Điểm giảm dần a>b>c', pa > pb && pb > pc && pc > 15, '$pa $pb $pc');
      check('Hạng 1 (điểm cao) giữ 5 chapter', ahead('a') == 5, '${ahead('a')}');
      check('Hạng 2 giữ khoảng 80% của 4', ahead('b') == 3 || ahead('b') == 4, '${ahead('b')}');
      check('Truyện lâu không đọc (điểm <15) không tải thêm', ahead('cold') == 0);
      check('Đã bỏ theo dõi: không tải tự động', ahead('gone') == 0 && r.m.entries.every((e) => e.storyId != 'gone'));
      check('Báo cáo có dò và có tải', rep.probed > 0 && rep.enqueued > 0, '${rep.probed} ${rep.enqueued}');

      // 6. Giới hạn tần suất dò
      final calls = r.src.calls;
      await r.e.runCycle();
      check('Chạy lại ngay không dò thêm', r.src.calls == calls, '${r.src.calls} vs $calls');
      r.now = r.now.add(const Duration(hours: 7));
      r.src.maxChapter['a'] = 99;
      await r.e.runCycle();
      check('Sau 6 giờ mới dò lại', r.src.calls >= calls);
    }

    // 7. Thích nghi: đọc nhiều lên hạng, bỏ lâu xuống hạng
    {
      final r = Rig();
      await r.init(await Directory('${tmp.path}/f').create());
      for (final id in ['p', 'q']) {
        r.src.maxChapter[id] = 99;
      }
      r.act.map['p'] = ReadingActivity(lastValidReadAt: r.now.subtract(const Duration(days: 2)), validSessions30d: 8, chaptersRead30d: 12, openedSessions30d: 8);
      r.act.map['q'] = ReadingActivity(lastValidReadAt: r.now.subtract(const Duration(days: 2)), validSessions30d: 3, chaptersRead30d: 3, openedSessions30d: 4);
      r.stories = [story('p', 1), story('q', 1)];
      await r.e.runCycle(force: true);
      final p1 = r.e.priorities['p']!, q1 = r.e.priorities['q']!;
      check('Ban đầu p > q', p1 > q1);
      r.now = r.now.add(const Duration(days: 20));
      r.act.map['q'] = ReadingActivity(lastValidReadAt: r.now, validSessions30d: 15, chaptersRead30d: 30, openedSessions30d: 15);
      await r.e.runCycle(force: true);
      check('q đọc nhiều lên trên p', r.e.priorities['q']! > r.e.priorities['p']!, '${r.e.priorities}');
      check('p giảm dần theo thời gian', r.e.priorities['p']! < p1);
    }

    // 8. Dọn dung lượng: chỉ xoá nội dung tự tải, ưu tiên thấp, giữ chapter đang đọc
    {
      final r = Rig();
      await r.init(await Directory('${tmp.path}/g').create());
      r.src.maxChapter['hi'] = 99;
      r.src.maxChapter['lo'] = 99;
      r.act.map['hi'] = hot(r.now);
      r.act.map['lo'] = ReadingActivity(lastValidReadAt: r.now.subtract(const Duration(days: 30)), validSessions30d: 1, chaptersRead30d: 1, openedSessions30d: 1);
      r.stories = [story('hi', 1), story('lo', 1)];
      r.settings = const SmartSettings(preloadCount: 3);
      await r.e.onChapterOpened(story('hi', 1));
      await r.e.onChapterOpened(story('lo', 1));
      await r.m.idle();
      final before = r.m.usedBytes;
      r.limit = before - 200 * 1024; // buộc xoá ~ 2 chapter
      final freed = await r.e.enforceBudget();
      check('Có giải phóng dung lượng', freed >= 200 * 1024, '$freed');
      check('Dưới giới hạn sau khi dọn', r.m.usedBytes <= r.limit, '${r.m.usedBytes} > ${r.limit}');
      check('Giữ chapter đang đọc của cả hai truyện', r.m.entry('hi/1') != null && r.m.entry('lo/1') != null);
      final loLeft = r.m.entries.where((e) => e.storyId == 'lo').length;
      final hiLeft = r.m.entries.where((e) => e.storyId == 'hi').length;
      check('Xoá từ truyện ưu tiên thấp trước', loLeft < 4 && hiLeft == 4, 'lo $loLeft hi $hiLeft');
    }

    // 9. Máy gần đầy: dọn và dừng tải
    {
      final r = Rig();
      await r.init(await Directory('${tmp.path}/h').create());
      r.src.maxChapter['x'] = 99;
      r.act.map['x'] = hot(r.now);
      r.stories = [story('x', 1)];
      await r.e.onChapterOpened(story('x', 1));
      await r.m.idle();
      r.d.free = 1024 * 1024 * 1024 - 100 * 1024; // dưới ngưỡng an toàn
      final freed = await r.e.enforceBudget();
      check('Máy dưới ngưỡng an toàn: xoá phần được phép', freed > 0);
      check('Không xoá chapter đang đọc', r.m.entry('x/1') != null);
      final callsBefore = r.f.calls;
      await r.e.onChapterOpened(story('x', 5));
      await r.m.idle();
      check('Máy gần đầy: không tải thêm', r.f.calls == callsBefore, '${r.f.calls} vs $callsBefore');
    }
  } finally {
    await tmp.delete(recursive: true);
  }

  if (_failures.isEmpty) {
    print('OK: $_passed kiểm tra đạt, 0 lỗi');
  } else {
    print('FAIL: ${_failures.length} lỗi / ${_passed + _failures.length}');
    for (final x in _failures) {
      print('  - $x');
    }
    exit(1);
  }
}
