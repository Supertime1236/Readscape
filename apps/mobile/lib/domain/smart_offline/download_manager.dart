import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'image_policy.dart';
import 'smart_models.dart';
import 'storage_budget.dart';

enum _Dl { ok, failed, blockedNetwork, blockedStorage }

/// Hàng đợi tải chapter cho Smart Offline.
///
/// Đảm bảo: file ghi bằng `.part` rồi đổi tên; chapter chỉ "Hoàn tất" sau khi mọi trang
/// được kiểm tra lại; lỗi giữa chừng không để lại chapter nửa vời được coi là đã tải;
/// không tải trùng; có giới hạn số lần thử; dừng khi mất Wi-Fi hoặc hết dung lượng và
/// tiếp tục được mà không tải lại các trang đã có.
class DownloadManager {
  DownloadManager({
    required this.root,
    required this.fetcher,
    required this.gate,
    required this.storage,
    required this.budget,
    required this.mode,
    this.optimizer,
    DateTime Function()? clock,
    this.retryDelay = const Duration(seconds: 2),
    this.imageConcurrency = 3,
    this.maxImageRetries = 2,
    this.maxChapterAttempts = 3,
    this.minFreeToStart = 8 * 1024 * 1024,
    this.policy = const ImagePolicy(),
  }) : _clock = clock ?? DateTime.now;

  final Directory root;
  final ImageFetcher fetcher;
  final NetworkGate gate;
  final DeviceStorage storage;
  final StorageBudget Function() budget;
  final ImageMode Function() mode;
  final ImageOptimizerPort? optimizer;
  final Duration retryDelay;
  final int imageConcurrency;
  final int maxImageRetries;
  final int maxChapterAttempts;
  final int minFreeToStart;
  final ImagePolicy policy;
  final DateTime Function() _clock;

  final Map<String, SmartEntry> _entries = {};
  final List<ChapterJob> _queue = [];
  final Set<String> _active = {};
  final Set<String> _deleting = {};
  final StreamController<void> _changes = StreamController<void>.broadcast();
  Future<void> _saveChain = Future.value();
  bool _pumping = false;
  bool _manualPause = false;
  bool _blocked = false;
  Completer<void>? _idle;

  Stream<void> get changes => _changes.stream;
  List<SmartEntry> get entries => List.unmodifiable(_entries.values);
  SmartEntry? entry(String key) => _entries[key];
  bool get isBusy => _pumping || _queue.isNotEmpty;
  bool get isPaused => _manualPause || _blocked;
  Set<String> get activeKeys => Set.unmodifiable(_active);

  /// Tổng dung lượng các chapter đã hoàn tất.
  int get usedBytes =>
      _entries.values.where((e) => e.state == SmartState.completed).fold(0, (a, e) => a + e.bytes);

  File get _indexFile => File('${root.path}/index.json');

  Directory chapterDir(String storyId, int chapter) => Directory('${root.path}/$storyId/$chapter');

  // ---------------------------------------------------------------- khởi tạo

  Future<void> init() async {
    await root.create(recursive: true);
    if (await _indexFile.exists()) {
      try {
        final raw = jsonDecode(await _indexFile.readAsString()) as Map<String, dynamic>;
        for (final e in (raw['entries'] as List? ?? const [])) {
          final entry = SmartEntry.fromJson(e as Map<String, dynamic>);
          _entries[entry.key] = entry;
        }
      } catch (_) {
        // Chỉ mục hỏng: dựng lại từ các thư mục có meta.json hợp lệ.
        _entries.clear();
        await _rebuildFromDisk();
      }
    } else {
      await _rebuildFromDisk();
    }
    await _reconcile();
    await _save();
  }

  Future<void> _rebuildFromDisk() async {
    if (!await root.exists()) return;
    for (final story in root.listSync().whereType<Directory>()) {
      for (final ch in story.listSync().whereType<Directory>()) {
        final n = int.tryParse(ch.uri.pathSegments.where((s) => s.isNotEmpty).last);
        final meta = File('${ch.path}/meta.json');
        if (n == null || !await meta.exists()) continue;
        try {
          final m = jsonDecode(await meta.readAsString()) as Map<String, dynamic>;
          final id = story.uri.pathSegments.where((s) => s.isNotEmpty).last;
          _entries['$id/$n'] = SmartEntry(
            storyId: id,
            chapter: n,
            state: SmartState.completed,
            pages: (m['pages'] as int?) ?? 0,
            bytes: (m['bytes'] as int?) ?? 0,
          )..verifiedAt = _clock();
        } catch (_) {}
      }
    }
  }

  /// Đối chiếu chỉ mục với ổ đĩa sau khi khởi động lại.
  Future<void> _reconcile() async {
    for (final e in _entries.values.toList()) {
      switch (e.state) {
        case SmartState.downloading:
        case SmartState.optimizing:
        case SmartState.checking:
        case SmartState.waiting:
          // Ứng dụng bị đóng giữa chừng: giữ file đã tải, chờ được chạy tiếp.
          e.state = SmartState.paused;
        case SmartState.completed:
          if (!await _verifyChapter(e)) {
            e.state = SmartState.failed;
            e.lastError = 'Thiếu file sau khi khởi động lại';
            await _deleteDir(chapterDir(e.storyId, e.chapter));
          }
        case SmartState.paused:
        case SmartState.failed:
          break;
      }
    }
    // File .part bỏ dở không bao giờ dùng lại.
    for (final f in root.listSync(recursive: true).whereType<File>()) {
      if (f.path.endsWith('.part') || f.path.endsWith('.opt')) {
        try {
          await f.delete();
        } catch (_) {}
      }
    }
  }

  // ---------------------------------------------------------------- hàng đợi

  /// Đưa một chapter vào hàng đợi. Trả về false nếu bị bỏ qua (đã có, đang tải, hoặc thử quá nhiều).
  Future<bool> enqueue(ChapterJob job) async {
    if (job.urls.isEmpty) return false;
    final key = job.key;
    if (_deleting.contains(key)) return false;

    final existing = _entries[key];
    if (existing != null && existing.state == SmartState.completed && await _verifyChapter(existing)) {
      return false;
    }
    if (_active.contains(key)) return false;

    final queued = _queue.indexWhere((j) => j.key == key);
    if (queued >= 0) {
      // Đã trong hàng đợi: chỉ nâng cấp nếu chapter này vừa trở thành chapter đang đọc.
      if (job.isCurrent && !_queue[queued].isCurrent) _queue[queued] = job;
      return false;
    }

    if (existing != null && existing.state == SmartState.failed && existing.attempts >= maxChapterAttempts) {
      final last = existing.updatedAt ?? existing.createdAt;
      if (_clock().difference(last) < const Duration(hours: 24)) return false;
      existing.attempts = 0;
    }

    final entry = existing ??
        (_entries[key] = SmartEntry(storyId: job.storyId, chapter: job.chapter, createdAt: _clock()));
    if (entry.state != SmartState.paused) entry.state = SmartState.waiting;
    entry.pages = job.urls.length;
    entry.updatedAt = _clock();
    _queue.add(job);
    await _save();
    _notify();
    unawaited(_pump());
    return true;
  }

  ChapterJob? _nextJob() {
    if (_queue.isEmpty) return null;
    _queue.sort((a, b) {
      if (a.isCurrent != b.isCurrent) return a.isCurrent ? -1 : 1;
      final p = b.priority.compareTo(a.priority);
      if (p != 0) return p;
      return a.chapter.compareTo(b.chapter);
    });
    return _queue.first;
  }

  void pause() {
    _manualPause = true;
    for (final j in _queue) {
      final e = _entries[j.key];
      if (e != null && !_active.contains(j.key)) e.state = SmartState.paused;
    }
    _notify();
  }

  /// Chạy tiếp: gọi khi người dùng bấm tiếp tục hoặc khi Wi-Fi quay lại.
  Future<void> resume() async {
    _manualPause = false;
    _blocked = false;
    await _pump();
  }

  /// Chờ đến khi hàng đợi trống (dùng cho kiểm thử).
  Future<void> idle() async {
    while (_pumping) {
      _idle ??= Completer<void>();
      await _idle!.future;
    }
  }

  Future<void> _pump() async {
    if (_pumping) return;
    _pumping = true;
    try {
      while (!_manualPause && !_blocked) {
        final job = _nextJob();
        if (job == null) break;
        if (!await gate.allowed()) {
          _blocked = true;
          for (final j in _queue) {
            _entries[j.key]?.state = SmartState.paused;
            _entries[j.key]?.lastError = 'Chờ Wi-Fi';
          }
          break;
        }
        final free = await storage.freeBytes();
        final avail = budget().available(usedSmartBytes: usedBytes, deviceFreeBytes: free);
        if (avail < minFreeToStart) {
          _blocked = true;
          for (final j in _queue) {
            _entries[j.key]?.state = SmartState.paused;
            _entries[j.key]?.lastError = 'Hết dung lượng cho phép';
          }
          break;
        }
        await _runJob(job);
      }
    } finally {
      _pumping = false;
      await _save();
      _notify();
      _idle?.complete();
      _idle = null;
    }
  }

  // ---------------------------------------------------------------- tải một chapter

  Future<void> _runJob(ChapterJob job) async {
    final key = job.key;
    final entry = _entries[key]!;
    _active.add(key);
    try {
      entry
        ..state = SmartState.checking
        ..lastError = null
        ..updatedAt = _clock();
      _notify();

      final dir = chapterDir(job.storyId, job.chapter);
      await dir.create(recursive: true);
      entry.state = SmartState.downloading;
      _notify();

      final n = job.urls.length;
      final ok = List<bool>.filled(n, false);
      var next = 0;
      var stop = false;
      _Dl? stopReason;
      var failures = 0;
      var runningBytes = 0;
      entry.donePages = 0;

      Future<void> worker() async {
        while (!stop) {
          final i = next++;
          if (i >= n) return;
          final r = await _downloadOne(job, dir, i, () => runningBytes, (b) => runningBytes += b);
          if (r == _Dl.ok) {
            ok[i] = true;
            entry.donePages++;
            _notify();
            if (entry.donePages % 5 == 0) unawaited(_save());
          } else if (r == _Dl.failed) {
            failures++;
          } else {
            stop = true;
            stopReason = r;
          }
        }
      }

      await Future.wait(List.generate(math.max(1, math.min(imageConcurrency, n)), (_) => worker()));

      if (stopReason != null) {
        // Dừng để chạy tiếp sau, KHÔNG tính là lần thử thất bại.
        entry
          ..state = SmartState.paused
          ..lastError = stopReason == _Dl.blockedNetwork ? 'Mất Wi-Fi' : 'Hết dung lượng cho phép'
          ..updatedAt = _clock();
        _blocked = true;
        return;
      }

      _queue.removeWhere((j) => j.key == key);

      if (failures > 0 || ok.any((v) => !v)) {
        entry
          ..attempts += 1
          ..state = SmartState.failed
          ..lastError = '$failures trang lỗi'
          ..updatedAt = _clock();
        // Không để chapter nửa vời trông như đã tải: xoá hẳn nếu hết lượt thử, nếu không giữ để lần sau tải tiếp.
        if (entry.attempts >= maxChapterAttempts) await _deleteDir(dir);
        return;
      }

      // Tối ưu ảnh (nếu có) rồi kiểm tra lại toàn bộ chapter.
      final m = mode();
      var optimized = 0;
      if (optimizer != null) {
        entry.state = SmartState.optimizing;
        _notify();
        optimized = await _optimizeDir(dir, m);
      }

      entry
        ..mode = m
        ..optimizedPages = optimized;
      if (!await _verifyDir(dir, n)) {
        entry
          ..attempts += 1
          ..state = SmartState.failed
          ..lastError = 'Kiểm tra file không đạt'
          ..updatedAt = _clock();
        await _deleteDir(dir);
        return;
      }
      final bytes = await _dirBytes(dir);
      await File('${dir.path}/meta.json').writeAsString(jsonEncode({
        'storyId': job.storyId,
        'chapter': job.chapter,
        'pages': n,
        'bytes': bytes,
        'mode': m.name,
        'optimizedPages': optimized,
        'kind': 'auto',
        'verifiedAt': _clock().toIso8601String(),
      }));
      entry
        ..pages = n
        ..bytes = bytes
        ..attempts = 0
        ..verifiedAt = _clock()
        ..updatedAt = _clock()
        ..state = SmartState.completed;
    } catch (e) {
      _queue.removeWhere((j) => j.key == key);
      entry
        ..attempts += 1
        ..state = SmartState.failed
        ..lastError = '$e'
        ..updatedAt = _clock();
    } finally {
      _active.remove(key);
      await _save();
      _notify();
    }
  }

  Future<_Dl> _downloadOne(
    ChapterJob job,
    Directory dir,
    int index,
    int Function() runningBytes,
    void Function(int) addBytes,
  ) async {
    final name = (index + 1).toString().padLeft(3, '0');
    // Đã có từ lần chạy trước và còn hợp lệ: bỏ qua, không tải lại.
    for (final f in dir.listSync().whereType<File>()) {
      final base = f.uri.pathSegments.last;
      if (base.startsWith('$name.') && !base.endsWith('.part') && !base.endsWith('.opt')) {
        if (await _validImageFile(f)) {
          addBytes(await f.length());
          return _Dl.ok;
        }
        await f.delete();
      }
    }

    for (var attempt = 0; attempt <= maxImageRetries; attempt++) {
      if (!await gate.allowed()) return _Dl.blockedNetwork;
      final free = await storage.freeBytes();
      final avail = budget().available(usedSmartBytes: usedBytes + runningBytes(), deviceFreeBytes: free);
      if (avail <= 0) return _Dl.blockedStorage;
      try {
        final r = await fetcher.get(job.urls[index], referer: job.referer);
        if (r.statusCode == 200 && r.bytes.isNotEmpty) {
          final format = sniffFormat(r.bytes);
          // Trang lỗi/HTML/ảnh hỏng trả về 200 không được tính là ảnh.
          if (format != ImageFormat.unknown) {
            if (r.bytes.length > avail) return _Dl.blockedStorage;
            final part = File('${dir.path}/$name.part');
            await part.writeAsBytes(r.bytes, flush: true);
            await part.rename('${dir.path}/$name${extensionFor(format)}');
            addBytes(r.bytes.length);
            return _Dl.ok;
          }
        }
      } catch (_) {
        // Hết thời gian, mất kết nối, URL hết hạn: thử lại.
      }
      if (attempt < maxImageRetries && retryDelay > Duration.zero) {
        await Future<void>.delayed(retryDelay * (attempt + 1));
      }
    }
    return _Dl.failed;
  }

  Future<int> _optimizeDir(Directory dir, ImageMode m) async {
    var optimized = 0;
    final marker = File('${dir.path}/optimized.json');
    final done = <String>{};
    if (await marker.exists()) {
      try {
        done.addAll(((jsonDecode(await marker.readAsString()) as Map<String, dynamic>)['files'] as List).cast<String>());
      } catch (_) {}
    }
    final files = dir
        .listSync()
        .whereType<File>()
        .where((f) => RegExp(r'[/\\]\d{3}\.[a-z]+$').hasMatch(f.path))
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));

    for (final f in files) {
      final base = f.uri.pathSegments.last;
      final bytes = Uint8List.fromList(await f.readAsBytes());
      final format = sniffFormat(bytes);
      final already = done.contains(base);
      if (already) optimized++;
      if (!policy.shouldAttempt(format: format, mode: m, bytes: bytes.length, alreadyOptimized: already)) {
        continue;
      }
      try {
        final out = await optimizer!.optimize(bytes, format: format, quality: policy.qualityFor(m));
        if (out != null &&
            sniffFormat(out) != ImageFormat.unknown &&
            policy.keepOptimized(mode: m, originalBytes: bytes.length, optimizedBytes: out.length)) {
          final stem = base.substring(0, base.lastIndexOf('.'));
          final tmp = File('${dir.path}/$stem.opt');
          await tmp.writeAsBytes(out, flush: true);
          final target = '${dir.path}/$stem${extensionFor(sniffFormat(out))}';
          await tmp.rename(target);
          if (target.split('/').last != base) await f.delete();
          done.add('$stem${extensionFor(sniffFormat(out))}');
          optimized++;
        } else {
          // Không đáng nén: đánh dấu đã xử lý để lần sau không thử lại.
          done.add(base);
        }
      } catch (_) {
        // Lỗi nén: giữ ảnh gốc.
      }
    }
    await marker.writeAsString(jsonEncode({'files': done.toList()}));
    return optimized;
  }

  // ---------------------------------------------------------------- kiểm tra / xoá

  Future<bool> _validImageFile(File f) async {
    try {
      if (await f.length() == 0) return false;
      final raf = await f.open();
      final head = await raf.read(16);
      await raf.close();
      return sniffFormat(Uint8List.fromList(head)) != ImageFormat.unknown;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _verifyDir(Directory dir, int expectedPages) async {
    if (!await dir.exists()) return false;
    final pages = dir
        .listSync()
        .whereType<File>()
        .where((f) => RegExp(r'[/\\]\d{3}\.[a-z]+$').hasMatch(f.path))
        .toList();
    if (pages.length != expectedPages) return false;
    for (final f in pages) {
      if (!await _validImageFile(f)) return false;
    }
    return true;
  }

  Future<bool> _verifyChapter(SmartEntry e) async {
    final dir = chapterDir(e.storyId, e.chapter);
    return await File('${dir.path}/meta.json').exists() && await _verifyDir(dir, e.pages);
  }

  Future<int> _dirBytes(Directory dir) async {
    var total = 0;
    for (final f in dir.listSync().whereType<File>()) {
      if (f.path.endsWith('meta.json') || f.path.endsWith('optimized.json')) continue;
      total += await f.length();
    }
    return total;
  }

  Future<void> _deleteDir(Directory dir) async {
    try {
      if (await dir.exists()) await dir.delete(recursive: true);
    } catch (_) {}
  }

  void touch(String key) {
    final e = _entries[key];
    if (e != null) {
      e.lastOpenedAt = _clock();
      unawaited(_save());
    }
  }

  /// Xoá chapter tự tải. Bỏ qua chapter đang tải, đang xếp hàng, đang được xoá, hoặc nằm trong [protectedKeys].
  /// Chỉ xoá trong thư mục Smart Offline, không bao giờ đụng tới Thư viện offline.
  Future<int> deleteEntries(Iterable<String> keys, {Set<String> protectedKeys = const {}}) async {
    var freed = 0;
    for (final key in keys) {
      if (protectedKeys.contains(key) || _active.contains(key) || _deleting.contains(key)) continue;
      if (_queue.any((j) => j.key == key)) continue;
      final e = _entries[key];
      if (e == null) continue;
      _deleting.add(key);
      try {
        freed += e.bytes;
        await _deleteDir(chapterDir(e.storyId, e.chapter));
        _entries.remove(key);
        // Dọn thư mục bộ truyện nếu đã rỗng.
        final storyDir = Directory('${root.path}/${e.storyId}');
        if (await storyDir.exists() && storyDir.listSync().isEmpty) await storyDir.delete();
      } finally {
        _deleting.remove(key);
      }
    }
    await _save();
    _notify();
    return freed;
  }

  // ---------------------------------------------------------------- lưu chỉ mục

  Future<void> _save() {
    _saveChain = _saveChain.then((_) async {
      try {
        await root.create(recursive: true);
        final tmp = File('${root.path}/index.json.tmp');
        await tmp.writeAsString(jsonEncode({
          'version': 1,
          'entries': _entries.values.map((e) => e.toJson()).toList(),
        }), flush: true);
        await tmp.rename(_indexFile.path);
      } catch (_) {}
    });
    return _saveChain;
  }

  void _notify() {
    if (!_changes.isClosed) _changes.add(null);
  }

  Future<void> dispose() async {
    await _save();
    await _changes.close();
  }
}