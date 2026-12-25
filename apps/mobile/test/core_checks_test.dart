// Kiểm tra phần lõi Smart Offline bằng Dart thuần (không cần Flutter).
// Chạy: dart run test/smart_offline/core_checks_test.dart  (hoặc flutter test).
import 'dart:typed_data';

import 'package:bl_reading_manager/domain/smart_offline/chapter_allocation.dart';
import 'package:bl_reading_manager/domain/smart_offline/chapter_url.dart';
import 'package:bl_reading_manager/domain/smart_offline/html_images.dart';
import 'package:bl_reading_manager/domain/smart_offline/image_policy.dart';
import 'package:bl_reading_manager/domain/smart_offline/network_policy.dart';
import 'package:bl_reading_manager/domain/smart_offline/priority_score.dart';
import 'package:bl_reading_manager/domain/smart_offline/reading_activity.dart';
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

bool near(double a, double b, [double eps = 0.06]) => (a - b).abs() <= eps;

void main() {
  final now = DateTime(2026, 12, 20, 12);
  const scorer = PriorityScorer();

  // --- R: phân rã mũ ---
  for (final e in {1: 90.6, 7: 50.0, 14: 25.0, 21: 12.5}.entries) {
    final r = scorer.recency(now.subtract(Duration(days: e.key)), now);
    check('R(${e.key}d)=${e.value}', near(r, e.value), 'got $r');
  }
  check('R chưa từng đọc = 0', scorer.recency(null, now) == 0);
  check('R vừa đọc = 100', near(scorer.recency(now, now), 100));
  final r8 = scorer.recency(now.subtract(const Duration(days: 8)), now);
  final r9 = scorer.recency(now.subtract(const Duration(days: 9)), now);
  check('Giảm dần, không cắt ở 7 ngày', r8 < 50 && r8 > 40 && r9 < r8 && r9 > 0);

  // --- P tổng hợp ---
  final fresh = scorer.score(
    ReadingActivity(
      lastValidReadAt: now,
      validSessions30d: 15,
      chaptersRead30d: 30,
      openedSessions30d: 15,
    ),
    now,
  );
  check('P tối đa = 100', near(fresh.score, 100));
  final stale = scorer.score(
    ReadingActivity(
      lastValidReadAt: now.subtract(const Duration(days: 21)),
      validSessions30d: 3,
      chaptersRead30d: 6,
      openedSessions30d: 4,
    ),
    now,
  );
  // 0.4*12.5 + 0.3*20 + 0.2*20 + 0.1*75 = 5 + 6 + 4 + 7.5 = 22.5
  check('P ví dụ = 22.5', near(stale.score, 22.5, 0.1), 'got ${stale.score}');
  check('P trong 0..100', stale.score >= 0 && stale.score <= 100);
  final bounce = scorer.score(
    ReadingActivity(lastValidReadAt: null, validSessions30d: 0, chaptersRead30d: 0, openedSessions30d: 10),
    now,
  );
  check('Mở rồi thoát liên tục không có điểm', bounce.score == 0);

  // --- Phiên hợp lệ ---
  const rules = ValidSessionRules();
  final t0 = DateTime(2026, 12, 20, 10);
  SessionLite sess(int seconds, {bool completed = false}) => SessionLite(
        storyId: 'a',
        startedAt: t0,
        lastSeenAt: t0.add(Duration(seconds: seconds)),
        completed: completed,
      );
  check('Mở 5 giây rồi thoát: không hợp lệ', !rules.isValid(sess(5), const []));
  check('Mở 60 giây không đọc gì: không hợp lệ', !rules.isValid(sess(60), const []));
  check('Ở lại 2 phút: hợp lệ', rules.isValid(sess(120), const []));
  check('Đánh dấu hoàn thành: hợp lệ', rules.isValid(sess(10, completed: true), const []));
  check(
    'Có chapter trong lịch sử: hợp lệ',
    rules.isValid(sess(30), [HistoryLite(storyId: 'a', chapter: 3, readAt: t0.add(const Duration(seconds: 20)))]),
  );
  check(
    'Lịch sử của truyện khác không tính',
    !rules.isValid(sess(30), [HistoryLite(storyId: 'b', chapter: 3, readAt: t0.add(const Duration(seconds: 20)))]),
  );
  check('Treo máy 5 giờ được tính tối đa 30 phút', rules.dwell(sess(5 * 3600)) == const Duration(minutes: 30));

  // --- Gom hoạt động ---
  final act = buildActivity(
    storyId: 'a',
    now: now,
    sessions: [
      SessionLite(storyId: 'a', startedAt: now.subtract(const Duration(days: 2)), lastSeenAt: now.subtract(const Duration(days: 2)).add(const Duration(minutes: 10))),
      SessionLite(storyId: 'a', startedAt: now.subtract(const Duration(days: 1)), lastSeenAt: now.subtract(const Duration(days: 1)).add(const Duration(seconds: 4))),
      SessionLite(storyId: 'a', startedAt: now.subtract(const Duration(days: 45)), lastSeenAt: now.subtract(const Duration(days: 45)).add(const Duration(minutes: 20))),
      SessionLite(storyId: 'b', startedAt: now, lastSeenAt: now.add(const Duration(minutes: 30))),
    ],
    history: [
      HistoryLite(storyId: 'a', chapter: 1, readAt: now.subtract(const Duration(days: 2))),
      HistoryLite(storyId: 'a', chapter: 2, readAt: now.subtract(const Duration(days: 2))),
      HistoryLite(storyId: 'a', chapter: 2, readAt: now.subtract(const Duration(days: 2))),
      HistoryLite(storyId: 'a', chapter: 9, readAt: now.subtract(const Duration(days: 60))),
    ],
  );
  check('Hoạt động: phiên mở 30 ngày = 2', act.openedSessions30d == 2, '${act.openedSessions30d}');
  check('Hoạt động: phiên hợp lệ 30 ngày = 1', act.validSessions30d == 1, '${act.validSessions30d}');
  check('Hoạt động: chapter khác nhau 30 ngày = 2', act.chaptersRead30d == 2, '${act.chaptersRead30d}');
  check(
    'Hoạt động: lần đọc gần nhất là 2 ngày trước',
    act.lastValidReadAt != null && now.difference(act.lastValidReadAt!).inHours >= 47 && now.difference(act.lastValidReadAt!).inHours <= 49,
  );

  // --- Phân bổ chapter ---
  const alloc = ChapterAllocation();
  check('Rank 0..5 base', [for (var i = 0; i < 7; i++) alloc.baseForRank(i)].join(',') == '5,4,3,2,1,1,1');
  check('Hệ số 100/80/50/25/0',
      alloc.factorForScore(75) == 1 && alloc.factorForScore(74.9) == 0.8 && alloc.factorForScore(50) == 0.8 &&
      alloc.factorForScore(49.9) == 0.5 && alloc.factorForScore(30) == 0.5 && alloc.factorForScore(29.9) == 0.25 &&
      alloc.factorForScore(15) == 0.25 && alloc.factorForScore(14.9) == 0);
  final comics = [
    for (var i = 0; i < 7; i++) ScoredComic(id: 'c$i', score: 95.0 - i, followed: true),
  ];
  final t = alloc.allocate(comics);
  check('Điểm cao: 5,4,3,2,1,1,1', [for (var i = 0; i < 7; i++) t['c$i']].join(',') == '5,4,3,2,1,1,1', '${t.values.toList()}');
  final mid = alloc.allocate([
    for (var i = 0; i < 5; i++) ScoredComic(id: 'm$i', score: 60.0 - i, followed: true),
  ]);
  check('Điểm 50-74 (80%): 4,3,2,2,1', [for (var i = 0; i < 5; i++) mid['m$i']].join(',') == '4,3,2,2,1', '${mid.values.toList()}');
  final low = alloc.allocate([ScoredComic(id: 'x', score: 10, followed: true)]);
  check('Dưới 15 điểm: dừng tải', low['x'] == 0);
  final unf = alloc.allocate([
    const ScoredComic(id: 'u', score: 99, followed: false),
    const ScoredComic(id: 'f', score: 50, followed: true),
  ]);
  check('Bỏ theo dõi: 0 chapter, người sau lên hạng 1', unf['u'] == 0 && unf['f'] == 4, '$unf');
  check('Tăng điểm thì lên hạng',
      alloc.allocate([const ScoredComic(id: 'a', score: 40, followed: true), const ScoredComic(id: 'b', score: 80, followed: true)])['b'] == 5);
  check('Áp lực bộ nhớ giảm mục tiêu',
      alloc.scaleForPressure({'a': 4}, 0.9)['a'] == 3 && alloc.scaleForPressure({'a': 4}, 0.96)['a'] == 2 && alloc.scaleForPressure({'a': 4}, 0.5)['a'] == 4);

  // --- Dung lượng ---
  const gb = 1024 * 1024 * 1024;
  const budget = StorageBudget(limitBytes: 1 * gb, safeFreeBytes: 1 * gb);
  check('Còn chỗ theo giới hạn', budget.available(usedSmartBytes: 300 * 1024 * 1024, deviceFreeBytes: 50 * gb) == 1 * gb - 300 * 1024 * 1024);
  check('Giới hạn theo máy gần đầy', budget.available(usedSmartBytes: 0, deviceFreeBytes: gb + 100) == 100);
  check('Máy dưới ngưỡng an toàn: 0', budget.available(usedSmartBytes: 0, deviceFreeBytes: gb ~/ 2) == 0);
  check('Vượt giới hạn: 0', budget.available(usedSmartBytes: 2 * gb, deviceFreeBytes: 50 * gb) == 0);
  check('canDownload', budget.canDownload(10, usedSmartBytes: 0, deviceFreeBytes: 50 * gb) && !budget.canDownload(2 * gb, usedSmartBytes: 0, deviceFreeBytes: 50 * gb));

  EvictionCandidate cand(String k, int mb, double p, int daysAgo, {bool prot = false, bool manual = false}) => EvictionCandidate(
        key: k, bytes: mb * 1024 * 1024, priority: p, lastOpenedAt: now.subtract(Duration(days: daysAgo)), protected: prot, manual: manual);
  final plan = planEviction([
    cand('hi-new', 50, 90, 1),
    cand('lo-old', 40, 5, 30),
    cand('lo-new', 40, 5, 2),
    cand('reading', 40, 1, 40, prot: true),
    cand('manual', 40, 0, 99, manual: true),
  ], 60 * 1024 * 1024);
  check('Xoá ưu tiên thấp và cũ trước', plan.keys.join(',') == 'lo-old,lo-new', plan.keys.join(','));
  check('Không xoá mục đang dùng hay thư viện thủ công', !plan.keys.contains('reading') && !plan.keys.contains('manual'));
  check('Đủ dung lượng thì satisfied', plan.satisfied && plan.freedBytes >= 60 * 1024 * 1024);
  final big = planEviction([cand('a', 10, 5, 1), cand('m', 500, 0, 9, manual: true)], 100 * 1024 * 1024);
  check('Không đủ phần được phép thì báo chưa đủ', !big.satisfied && big.keys.join(',') == 'a');
  check('Không cần giải phóng thì không xoá', planEviction([cand('a', 10, 5, 1)], 0).keys.isEmpty);

  // --- Mạng ---
  check('Wi-Fi + Internet: cho phép', autoDownloadAllowed(kinds: {NetKind.wifi}, internetReachable: true, wifiOnly: true));
  check('Chỉ dữ liệu di động: chặn', !autoDownloadAllowed(kinds: {NetKind.mobile}, internetReachable: true, wifiOnly: true));
  check('Wi-Fi không có Internet: chặn', !autoDownloadAllowed(kinds: {NetKind.wifi}, internetReachable: false, wifiOnly: true));
  check('VPN trên dữ liệu di động: chặn', !autoDownloadAllowed(kinds: {NetKind.vpn, NetKind.mobile}, internetReachable: true, wifiOnly: true));
  check('Không có mạng: chặn', !autoDownloadAllowed(kinds: {NetKind.none}, internetReachable: false, wifiOnly: true));
  check('Tắt Wi-Fi only: cho phép di động', autoDownloadAllowed(kinds: {NetKind.mobile}, internetReachable: true, wifiOnly: false));

  // --- Ảnh ---
  Uint8List b(List<int> v) => Uint8List.fromList(v);
  check('Nhận JPEG', sniffFormat(b([0xFF, 0xD8, 0xFF, 0xE0, 0, 0])) == ImageFormat.jpeg);
  check('Nhận PNG', sniffFormat(b([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0])) == ImageFormat.png);
  check('Nhận WebP', sniffFormat(b([0x52, 0x49, 0x46, 0x46, 0, 0, 0, 0, 0x57, 0x45, 0x42, 0x50])) == ImageFormat.webp);
  check('Nhận GIF', sniffFormat(b([0x47, 0x49, 0x46, 0x38, 0x39, 0x61])) == ImageFormat.gif);
  check('HTML không phải ảnh', sniffFormat(Uint8List.fromList('<html><body>403</body></html>'.codeUnits)) == ImageFormat.unknown);
  check('File rỗng không phải ảnh', sniffFormat(Uint8List(0)) == ImageFormat.unknown);
  const pol = ImagePolicy();
  check('Nén JPEG lớn', pol.shouldAttempt(format: ImageFormat.jpeg, mode: ImageMode.saveStorage, bytes: 500000, alreadyOptimized: false));
  check('Không nén lại ảnh đã nén', !pol.shouldAttempt(format: ImageFormat.jpeg, mode: ImageMode.saveStorage, bytes: 500000, alreadyOptimized: true));
  check('Bỏ qua WebP/GIF/ảnh nhỏ', !pol.shouldAttempt(format: ImageFormat.webp, mode: ImageMode.saveStorage, bytes: 500000, alreadyOptimized: false) &&
      !pol.shouldAttempt(format: ImageFormat.gif, mode: ImageMode.saveStorage, bytes: 500000, alreadyOptimized: false) &&
      !pol.shouldAttempt(format: ImageFormat.png, mode: ImageMode.saveStorage, bytes: 1000, alreadyOptimized: false));
  check('Tiết kiệm: giữ nếu nhỏ hơn 8%', pol.keepOptimized(mode: ImageMode.saveStorage, originalBytes: 1000, optimizedBytes: 900) &&
      !pol.keepOptimized(mode: ImageMode.saveStorage, originalBytes: 1000, optimizedBytes: 950));
  check('Chất lượng cao: ngưỡng 10%', pol.keepOptimized(mode: ImageMode.highQuality, originalBytes: 1000, optimizedBytes: 900) &&
      !pol.keepOptimized(mode: ImageMode.highQuality, originalBytes: 1000, optimizedBytes: 920));
  check('Bản nén lớn hơn thì giữ gốc', !pol.keepOptimized(mode: ImageMode.saveStorage, originalBytes: 1000, optimizedBytes: 1200));
  check('Chất lượng cao > tiết kiệm', pol.qualityFor(ImageMode.highQuality) > pol.qualityFor(ImageMode.saveStorage));

  // --- Link chapter ---
  check('chapter-10 -> 11', deriveChapterUrl('https://x.com/manga/abc/chapter-10', 10, 11) == 'https://x.com/manga/abc/chapter-11');
  check('Giữ query', deriveChapterUrl('https://x.com/read/ch/10/?a=1', 10, 13) == 'https://x.com/read/ch/13/?a=1');
  check('Không nhầm số dài hơn', deriveChapterUrl('https://x.com/m/110/chapter-1', 1, 2) == 'https://x.com/m/110/chapter-2');
  check('Lấy lần xuất hiện cuối', deriveChapterUrl('https://x.com/m/10/chapter-10', 10, 11) == 'https://x.com/m/10/chapter-11');
  check('Không có số chapter thì null', deriveChapterUrl('https://x.com/m/abc', 10, 11) == null);

  // --- Ảnh trong HTML ---
  const html = '''
    <img src="/logo.png"><img src="https://ads.exoclick.com/x.jpg">
    <img data-src="https://cdn.x.com/p/001.jpg" src="data:image/gif;base64,AAA">
    <img src='https://cdn.x.com/p/002.webp'><img src="002.png"><img src="https://cdn.x.com/p/001.jpg">
  ''';
  final imgs = extractImageUrls(html, 'https://x.com/read/chapter-1/');
  check('Lấy 3 ảnh, bỏ logo/quảng cáo/trùng', imgs.length == 3, '$imgs');
  check('Ưu tiên data-src và giải đường dẫn tương đối',
      imgs.isNotEmpty && imgs[0] == 'https://cdn.x.com/p/001.jpg' && imgs.contains('https://x.com/read/chapter-1/002.png'), '$imgs');
  check('Ít hơn 3 ảnh thì coi là không phải trang đọc', extractImageUrls('<img src="a.jpg"><img src="b.jpg">', 'https://x.com/').isEmpty);

  // --- Đọc kết quả JavaScript ---
  check('JS Android (bọc 2 lớp)', smartParseJsUrlList('"[\\"https://a/1.jpg\\",\\"https://a/2.jpg\\"]"').length == 2);
  check('JS iOS (1 lớp)', smartParseJsUrlList('["https://a/1.jpg"]').length == 1);
  check('JS rác -> rỗng', smartParseJsUrlList('abc').isEmpty && smartParseJsUrlList(null).isEmpty);

  if (_failures.isEmpty) {
    print('OK: $_passed kiểm tra đạt, 0 lỗi');
  } else {
    print('FAIL: ${_failures.length} lỗi / ${_passed + _failures.length} kiểm tra');
    for (final f in _failures) {
      print('  - $f');
    }
    throw StateError('Smart Offline core checks failed');
  }
}
