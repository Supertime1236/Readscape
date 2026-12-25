// Kiểm thử bộ quản lý tải với hệ thống file thật (thư mục tạm) và mạng giả.
// Chạy: dart test/smart_offline/download_manager_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../../lib/domain/smart_offline/download_manager.dart';
import '../../lib/domain/smart_offline/image_policy.dart';
import '../../lib/domain/smart_offline/smart_models.dart';
import '../../lib/domain/smart_offline/storage_budget.dart';

int _passed = 0;
final _failures = <String>[];
void check(String name, bool ok, [String detail = '']) {
  if (ok) {
    _passed++;
  } else {
    _failures.add('$name $detail');
  }
}

Uint8List jpeg(int size, [int seed = 1]) {
  final b = Uint8List(size);
  b[0] = 0xFF;
  b[1] = 0xD8;
  b[2] = 0xFF;
  for (var i = 3; i < size; i++) {
    b[i] = (i * seed) & 0xFF;
  }
  return b;
}

class FakeFetcher implements ImageFetcher {
  final Map<String, List<FetchResult Function()>> script = {};
  final Map<String, int> calls = {};
  FetchResult Function(String url)? fallback;
  void Function(String url)? onCall;

  @override
  Future<FetchResult> get(String url, {required String referer}) async {
    calls[url] = (calls[url] ?? 0) + 1;
    onCall?.call(url);
    final steps = script[url];
    if (steps != null && steps.isNotEmpty) return steps.removeAt(0)();
    return fallback != null ? fallback!(url) : FetchResult(200, jpeg(100 * 1024));
  }

  int get total => calls.values.fold(0, (a, b) => a + b);
}

class FakeGate implements NetworkGate {
  bool on = true;
  @override
  Future<bool> allowed() async => on;
}

class FakeStorage implements DeviceStorage {
  int free = 100 * 1024 * 1024 * 1024;
  @override
  Future<int> freeBytes() async => free;
}

class ShrinkOptimizer implements ImageOptimizerPort {
  ShrinkOptimizer(this.ratio, {this.throwError = false});
  final double ratio;
  final bool throwError;
  int calls = 0;
  @override
  Future<Uint8List?> optimize(Uint8List original, {required ImageFormat format, required int quality}) async {
    calls++;
    if (throwError) throw StateError('boom');
    final out = Uint8List((original.length * ratio).round());
    // Trả về WebP giả hợp lệ.
    final sig = [0x52, 0x49, 0x46, 0x46, 0, 0, 0, 0, 0x57, 0x45, 0x42, 0x50];
    for (var i = 0; i < sig.length && i < out.length; i++) {
      out[i] = sig[i];
    }
    return out;
  }
}

ChapterJob job(String story, int ch, {int pages = 5, double priority = 50, bool current = false}) => ChapterJob(
      storyId: story,
      chapter: ch,
      urls: [for (var i = 1; i <= pages; i++) 'https://cdn.x/$story/$ch/$i.jpg'],
      referer: 'https://x/$story',
      priority: priority,
      isCurrent: current,
    );

Future<(DownloadManager, FakeFetcher, FakeGate, FakeStorage, Directory)> make(
  Directory dir, {
  int limit = 1024 * 1024 * 1024,
  ImageOptimizerPort? optimizer,
  ImageMode m = ImageMode.saveStorage,
}) async {
  final f = FakeFetcher();
  final g = FakeGate();
  final s = FakeStorage();
  final root = Directory('${dir.path}/smart');
  final mgr = DownloadManager(
    root: root,
    fetcher: f,
    gate: g,
    storage: s,
    budget: () => StorageBudget(limitBytes: limit, safeFreeBytes: 1024 * 1024 * 1024),
    mode: () => m,
    optimizer: optimizer,
    retryDelay: Duration.zero,
  );
  await mgr.init();
  return (mgr, f, g, s, root);
}

Future<void> main() async {
  final tmp = await Directory.systemTemp.createTemp('smart_test_');
  try {
    // 1. Tải trọn một chapter
    {
      final d = await Directory('${tmp.path}/t1').create();
      final (m, f, _, _, root) = await make(d);
      await m.enqueue(job('s1', 10, current: true));
      await m.idle();
      final e = m.entry('s1/10')!;
      check('Chapter hoàn tất', e.state == SmartState.completed, '${e.state} ${e.lastError}');
      check('Có đủ 5 file ảnh', Directory('${root.path}/s1/10').listSync().where((x) => x.path.endsWith('.jpg')).length == 5);
      check('Có meta.json', File('${root.path}/s1/10/meta.json').existsSync());
      check('Dung lượng đúng', e.bytes == 5 * 100 * 1024, '${e.bytes}');
      check('Không còn file .part', root.listSync(recursive: true).whereType<File>().every((x) => !x.path.endsWith('.part')));
      check('Gọi mạng đúng 5 lần', f.total == 5, '${f.total}');

      // 2. Không tải trùng
      final again = await m.enqueue(job('s1', 10));
      await m.idle();
      check('Không tải lại chapter đã có', !again && f.total == 5, '${f.total}');

      // 3. Khởi động lại vẫn nhớ
      final (m2, f2, _, _, _) = await make(d);
      check('Sau khởi động lại vẫn hoàn tất', m2.entry('s1/10')?.state == SmartState.completed);
      check('Khởi động lại không tải lại', !(await m2.enqueue(job('s1', 10))) && f2.total == 0);
    }

    // 4. Phản hồi 200 nhưng là HTML: không được tính là ảnh
    {
      final d = await Directory('${tmp.path}/t4').create();
      final (m, f, _, _, root) = await make(d);
      f.script['https://cdn.x/s2/1/3.jpg'] = [
        for (var i = 0; i < 3; i++) () => FetchResult(200, Uint8List.fromList(utf8.encode('<html>403 Forbidden</html>'))),
      ];
      await m.enqueue(job('s2', 1));
      await m.idle();
      final e = m.entry('s2/1')!;
      check('Trang HTML giả ảnh -> chapter lỗi', e.state == SmartState.failed, '${e.state}');
      check('Chapter lỗi không có meta.json', !File('${root.path}/s2/1/meta.json').existsSync());
      check('Không tính là đã tải', e.state != SmartState.completed && m.usedBytes == 0);
      check('Có thử lại ảnh lỗi 3 lần', f.calls['https://cdn.x/s2/1/3.jpg'] == 3, '${f.calls['https://cdn.x/s2/1/3.jpg']}');
    }

    // 5. Lỗi tạm thời rồi thành công (HTTP 500, timeout)
    {
      final d = await Directory('${tmp.path}/t5').create();
      final (m, f, _, _, _) = await make(d);
      f.script['https://cdn.x/s3/1/2.jpg'] = [
        () => FetchResult(500, Uint8List(0)),
        () => throw TimeoutException_(),
      ];
      await m.enqueue(job('s3', 1));
      await m.idle();
      check('Thử lại rồi thành công', m.entry('s3/1')!.state == SmartState.completed, '${m.entry('s3/1')!.state}');
    }

    // 6. Mất Wi-Fi giữa chừng rồi có lại
    {
      final d = await Directory('${tmp.path}/t6').create();
      final (m, f, g, _, root) = await make(d);
      var seen = 0;
      f.onCall = (_) {
        seen++;
        if (seen == 2) g.on = false;
      };
      await m.enqueue(job('s4', 7, pages: 6));
      await m.idle();
      var e = m.entry('s4/7')!;
      check('Mất Wi-Fi -> tạm dừng', e.state == SmartState.paused, '${e.state}');
      check('Tạm dừng chưa tính là hoàn tất', !File('${root.path}/s4/7/meta.json').existsSync() && m.usedBytes == 0);
      final before = f.total;
      g.on = true;
      f.onCall = null;
      await m.resume();
      await m.idle();
      e = m.entry('s4/7')!;
      check('Có Wi-Fi lại -> hoàn tất', e.state == SmartState.completed, '${e.state}');
      check('Không tải lại trang đã có', f.total - before <= 6 - 1, 'tải thêm ${f.total - before}');
      check('Chạy tiếp không tăng số lần thử lỗi', e.attempts == 0);
    }

    // 7. Giới hạn dung lượng
    {
      final d = await Directory('${tmp.path}/t7').create();
      final (m, _, _, _, root) = await make(d, limit: 250 * 1024);
      await m.enqueue(job('s5', 1, pages: 6));
      await m.idle();
      final e = m.entry('s5/1')!;
      check('Vượt giới hạn -> tạm dừng, không hoàn tất', e.state == SmartState.paused, '${e.state}');
      check('Không vượt giới hạn quá một trang', _dirSize(Directory('${root.path}/s5/1')) <= 250 * 1024 + 100 * 1024, '${_dirSize(Directory('${root.path}/s5/1'))}');
    }
    {
      final d = await Directory('${tmp.path}/t7b').create();
      final (m, f, _, s, _) = await make(d);
      s.free = 1024 * 1024 * 1024 + 1024; // chỉ cao hơn ngưỡng an toàn 1 KB
      await m.enqueue(job('s6', 1));
      await m.idle();
      check('Máy gần đầy -> không tải', m.entry('s6/1')!.state == SmartState.paused && f.total == 0, '${m.entry('s6/1')!.state} ${f.total}');
    }

    // 8. Thứ tự ưu tiên
    {
      final d = await Directory('${tmp.path}/t8').create();
      final (m, f, g, _, _) = await make(d);
      g.on = false;
      await m.enqueue(job('low', 1, pages: 1, priority: 10));
      await m.enqueue(job('high', 1, pages: 1, priority: 90));
      await m.enqueue(job('cur', 1, pages: 1, priority: 5, current: true));
      await m.idle();
      final order = <String>[];
      f.onCall = (u) => order.add(u.split('/')[3]);
      g.on = true;
      await m.resume();
      await m.idle();
      check('Đang đọc, rồi điểm cao, rồi điểm thấp', order.join(',') == 'cur,high,low', order.join(','));
    }

    // 9. Nén ảnh
    {
      final d = await Directory('${tmp.path}/t9').create();
      final opt = ShrinkOptimizer(0.5);
      final (m, f, _, _, root) = await make(d, optimizer: opt);
      await m.enqueue(job('s7', 1, pages: 3));
      await m.idle();
      final e = m.entry('s7/1')!;
      check('Nén: hoàn tất', e.state == SmartState.completed, '${e.state}');
      check('Nén: cả 3 ảnh được tối ưu', e.optimizedPages == 3 && opt.calls == 3, '${e.optimizedPages} ${opt.calls}');
      check('Nén: dung lượng giảm', e.bytes < 3 * 100 * 1024 * 0.6, '${e.bytes}');
      check('Nén: chỉ còn một bản mỗi trang', Directory('${root.path}/s7/1').listSync().where((x) => RegExp(r'/\d{3}\.').hasMatch(x.path)).length == 3);
      check('Nén: ghi nhận chế độ', e.mode == ImageMode.saveStorage);
      f.total; // dùng biến
    }
    {
      final d = await Directory('${tmp.path}/t9b').create();
      final opt = ShrinkOptimizer(1.3);
      final (m, _, _, _, root) = await make(d, optimizer: opt);
      await m.enqueue(job('s8', 1, pages: 2));
      await m.idle();
      final e = m.entry('s8/1')!;
      check('Bản nén lớn hơn -> giữ ảnh gốc', e.optimizedPages == 0 && e.bytes == 2 * 100 * 1024, '${e.optimizedPages} ${e.bytes}');
      check('Giữ ảnh gốc: vẫn là .jpg', Directory('${root.path}/s8/1').listSync().any((x) => x.path.endsWith('001.jpg')));
    }
    {
      final d = await Directory('${tmp.path}/t9c').create();
      final (m, _, _, _, _) = await make(d, optimizer: ShrinkOptimizer(0.5, throwError: true));
      await m.enqueue(job('s9', 1, pages: 2));
      await m.idle();
      final e = m.entry('s9/1')!;
      check('Nén lỗi -> vẫn hoàn tất bằng ảnh gốc', e.state == SmartState.completed && e.optimizedPages == 0, '${e.state}');
    }
    {
      // Không nén lại ảnh đã nén: chạy lại _optimizeDir qua việc tải lại chapter bị xoá meta
      final d = await Directory('${tmp.path}/t9d').create();
      final opt = ShrinkOptimizer(0.5);
      final (m, _, _, _, root) = await make(d, optimizer: opt);
      await m.enqueue(job('s10', 1, pages: 2));
      await m.idle();
      final first = opt.calls;
      // Mô phỏng app chết đúng lúc đang tối ưu: chưa có meta.json, trạng thái dở dang.
      File('${root.path}/s10/1/meta.json').deleteSync();
      final idx = jsonDecode(File('${root.path}/index.json').readAsStringSync()) as Map<String, dynamic>;
      for (final e in idx['entries'] as List) {
        (e as Map<String, dynamic>)['state'] = 'optimizing';
      }
      File('${root.path}/index.json').writeAsStringSync(jsonEncode(idx));
      final (m2, _, _, _, _) = await make(d, optimizer: opt);
      await m2.enqueue(job('s10', 1, pages: 2));
      await m2.idle();
      check('Không nén lại ảnh đã nén', opt.calls == first, 'calls ${opt.calls} vs $first');
    }

    // 10. Xoá an toàn
    {
      final d = await Directory('${tmp.path}/t10').create();
      final (m, _, _, _, root) = await make(d);
      await m.enqueue(job('a', 1, pages: 2));
      await m.enqueue(job('a', 2, pages: 2));
      await m.idle();
      // Thư viện offline thủ công nằm ngoài thư mục Smart Offline và không được đụng tới.
      final manual = Directory('${d.path}/offline/a/1')..createSync(recursive: true);
      File('${manual.path}/001.jpg').writeAsBytesSync(jpeg(1000));
      final freed = await m.deleteEntries(['a/1', 'a/2'], protectedKeys: {'a/2'});
      check('Xoá chapter không được bảo vệ', m.entry('a/1') == null && !Directory('${root.path}/a/1').existsSync());
      check('Không xoá chapter được bảo vệ', m.entry('a/2') != null && Directory('${root.path}/a/2').existsSync());
      check('Báo đúng số byte giải phóng', freed == 2 * 100 * 1024, '$freed');
      check('Thư viện offline thủ công còn nguyên', File('${manual.path}/001.jpg').existsSync());
      await m.deleteEntries(['a/2']);
      check('Xoá hết thì dọn thư mục bộ truyện', !Directory('${root.path}/a').existsSync());
    }

    // 11. Đóng app giữa chừng
    {
      final d = await Directory('${tmp.path}/t11').create();
      final (m, f, g, _, root) = await make(d);
      var seen = 0;
      f.onCall = (_) {
        seen++;
        if (seen == 3) g.on = false;
      };
      await m.enqueue(job('z', 1, pages: 8));
      await m.idle();
      // Mô phỏng chết tiến trình: tạo file .part rác và để trạng thái đang tải.
      File('${root.path}/z/1/007.part').writeAsBytesSync([1, 2, 3]);
      final (m2, f2, _, _, _) = await make(d);
      final e = m2.entry('z/1')!;
      check('Khởi động lại: không tin trạng thái dở dang', e.state == SmartState.paused, '${e.state}');
      check('Khởi động lại: dọn file .part', !File('${root.path}/z/1/007.part').existsSync());
      await m2.enqueue(job('z', 1, pages: 8));
      await m2.idle();
      check('Khởi động lại: tải tiếp phần còn lại', m2.entry('z/1')!.state == SmartState.completed && f2.total <= 8 - 2, 'tải ${f2.total}');
    }

    // 12. Chỉ mục hỏng
    {
      final d = await Directory('${tmp.path}/t12').create();
      final (m, _, _, _, root) = await make(d);
      await m.enqueue(job('q', 1, pages: 2));
      await m.idle();
      File('${root.path}/index.json').writeAsStringSync('{{{ hỏng');
      final (m2, _, _, _, _) = await make(d);
      check('Chỉ mục hỏng -> dựng lại từ ổ đĩa', m2.entry('q/1')?.state == SmartState.completed);
    }

    // 13. Chapter hoàn tất nhưng bị mất file -> không còn báo hoàn tất
    {
      final d = await Directory('${tmp.path}/t13').create();
      final (m, _, _, _, root) = await make(d);
      await m.enqueue(job('w', 1, pages: 3));
      await m.idle();
      File('${root.path}/w/1/002.jpg').deleteSync();
      final (m2, _, _, _, _) = await make(d);
      check('Mất file -> không còn là Hoàn tất', m2.entry('w/1')?.state != SmartState.completed);
    }

    // 14. Giới hạn số lần thử, không lặp vô hạn
    {
      final d = await Directory('${tmp.path}/t14').create();
      final (m, f, _, _, _) = await make(d);
      f.fallback = (_) => FetchResult(404, Uint8List(0));
      for (var i = 0; i < 6; i++) {
        await m.enqueue(job('bad', 1, pages: 1));
        await m.idle();
      }
      check('Dừng sau 3 lượt thử', m.entry('bad/1')!.attempts == 3, '${m.entry('bad/1')!.attempts}');
      final calls = f.total;
      await m.enqueue(job('bad', 1, pages: 1));
      await m.idle();
      check('Không thử lại ngay khi đã hết lượt', f.total == calls);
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

class TimeoutException_ implements Exception {}

int _dirSize(Directory d) => d.existsSync() ? d.listSync().whereType<File>().fold(0, (a, f) => a + f.lengthSync()) : 0;
