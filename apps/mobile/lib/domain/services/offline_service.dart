import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

enum OfflineQuality {
  sharp('Nét', 'Ảnh gốc, nặng nhất'),
  light('Nhẹ', 'WebP 800px, nhẹ hơn khoảng 60-80%'),
  ultra('Siêu nhẹ', 'WebP 600px, chữ nhỏ hơi mờ');

  const OfflineQuality(this.label, this.hint);
  final String label;
  final String hint;
}

class OfflineChapter {
  const OfflineChapter({
    required this.storyId,
    required this.chapter,
    required this.quality,
    required this.pages,
    required this.bytes,
    this.auto = false,
  });

  final String storyId;
  final int chapter;
  final OfflineQuality quality;
  final int pages;
  final int bytes;

  /// Chap do Smart Offline tự tải.
  final bool auto;

  String get key => '$storyId/$chapter';
}

class OfflineService {
  OfflineService({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  static const _meta = 'meta.json';
  static const _lightWidth = 800;
  static const _lightQuality = 50;
  static const _ultraWidth = 600;
  static const _ultraQuality = 30;

  // WebP không nén được ảnh cao quá 16383px nên ảnh dài phải cắt khúc.
  static const _maxHeight = 16000;
  static const _sliceHeight = 4000;

  Future<Directory> _root() async {
    final r = await getApplicationDocumentsDirectory();
    return Directory(p.join(r.path, 'offline'));
  }

  Future<Directory> _chapterDir(String storyId, int chapter) async {
    final d = Directory(p.join((await _root()).path, storyId, '$chapter'));
    await d.create(recursive: true);
    return d;
  }

  /// Cắt ảnh quá dài (sau khi thu về [width]) thành nhiều khúc PNG; ảnh thường giữ nguyên.
  Future<List<Uint8List>> _split(Uint8List src, int width) async {
    try {
      final buffer = await ui.ImmutableBuffer.fromUint8List(src);
      final info = await ui.ImageDescriptor.encoded(buffer);
      final w = info.width < width ? info.width : width;
      final h = (info.height * w / info.width).round();
      if (h <= _maxHeight) return [src];
      final codec = await info.instantiateCodec(targetWidth: w, targetHeight: h);
      final image = (await codec.getNextFrame()).image;
      final parts = <Uint8List>[];
      for (var y = 0; y < image.height; y += _sliceHeight) {
        final part = image.height - y < _sliceHeight ? image.height - y : _sliceHeight;
        final recorder = ui.PictureRecorder();
        ui.Canvas(recorder).drawImage(image, ui.Offset(0, -y.toDouble()), ui.Paint());
        final slice = await recorder.endRecording().toImage(image.width, part);
        final png = await slice.toByteData(format: ui.ImageByteFormat.png);
        slice.dispose();
        parts.add(png!.buffer.asUint8List());
      }
      image.dispose();
      return parts;
    } catch (_) {
      return [src];
    }
  }

  Future<(Uint8List, String)> _shrink(
      Uint8List src, String origExt, OfflineQuality level) async {
    for (final fmt in [CompressFormat.webp, CompressFormat.jpeg]) {
      try {
        final out = await FlutterImageCompress.compressWithList(
          src,
          minWidth: level == OfflineQuality.ultra ? _ultraWidth : _lightWidth,
          minHeight: 1, // chỉ giới hạn theo chiều rộng
          quality: level == OfflineQuality.ultra ? _ultraQuality : _lightQuality,
          format: fmt,
        );
        if (out.isNotEmpty && out.length < src.length) {
          return (out, fmt == CompressFormat.webp ? '.webp' : '.jpg');
        }
      } catch (_) {
        // WebP lỗi (ảnh quá cao...) thì thử JPEG
      }
    }
    return (src, origExt);
  }

  /// Thử 3 lần; lần cuối chỉ gửi tên miền làm Referer (một số máy chủ ảnh đòi vậy).
  Future<http.Response> _fetch(Uri uri, String referer) async {
    for (var attempt = 1;; attempt++) {
      try {
        final r = await _client.get(uri, headers: {
          'Referer': attempt < 3 ? referer : '${Uri.parse(referer).origin}/',
          'User-Agent': 'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36',
        }).timeout(const Duration(seconds: 30));
        if ((r.statusCode == 200 && r.bodyBytes.isNotEmpty) || attempt == 3) return r;
      } catch (_) {
        if (attempt == 3) rethrow;
      }
      await Future<void>.delayed(Duration(seconds: attempt));
    }
  }

  /// Tải một chap. Trả về số ảnh thành công.
  Future<int> download({
    required String storyId,
    required int chapter,
    required List<String> urls,
    required String referer,
    required OfflineQuality quality,
    void Function(int done, int total)? onProgress,
  }) async {
    // Tải lại với chất lượng khác thì làm mới từ đầu.
    await delete(storyId, chapter);
    final dir = await _chapterDir(storyId, chapter);
    var ok = 0;
    for (var i = 0; i < urls.length; i++) {
      final name = (i + 1).toString().padLeft(3, '0');
      try {
        final r = await _fetch(Uri.parse(urls[i]), referer);
        if (r.statusCode == 200 && r.bodyBytes.isNotEmpty) {
          var ext = p.extension(Uri.parse(urls[i]).path);
          if (ext.isEmpty) ext = '.jpg';
          if (quality == OfflineQuality.sharp) {
            await File(p.join(dir.path, '$name$ext')).writeAsBytes(r.bodyBytes);
          } else {
            final width = quality == OfflineQuality.ultra ? _ultraWidth : _lightWidth;
            final parts = await _split(r.bodyBytes, width);
            for (var k = 0; k < parts.length; k++) {
              final shrunk =
                  await _shrink(parts[k], parts.length == 1 ? ext : '.png', quality);
              final suffix = parts.length == 1 ? '' : '_${k.toString().padLeft(2, '0')}';
              await File(p.join(dir.path, '$name$suffix${shrunk.$2}')).writeAsBytes(shrunk.$1);
            }
          }
          ok++;
        }
      } catch (_) {}
      onProgress?.call(i + 1, urls.length);
    }
    if (ok == 0) {
      await dir.delete(recursive: true);
    } else {
      await File(p.join(dir.path, _meta)).writeAsString(jsonEncode({
        'quality': quality.name,
        'pages': ok,
        'at': DateTime.now().toIso8601String(),
      }));
    }
    return ok;
  }

  Future<Directory> _smartRoot() async =>
      Directory(p.join((await getApplicationDocumentsDirectory()).path, 'smart_offline'));

  static bool _isImage(File f) => !f.path.endsWith('.json') &&
      !f.path.endsWith('.part') &&
      !f.path.endsWith('.opt');

  static List<File> _images(Directory d) => !d.existsSync()
      ? []
      : (d.listSync().whereType<File>().where(_isImage).toList()
        ..sort((a, b) => a.path.compareTo(b.path)));

  /// Ảnh của một chap: bản tải tay trước, không có thì lấy bản Smart Offline.
  Future<List<File>> pages(String storyId, int chapter) async {
    final manual = _images(Directory(p.join((await _root()).path, storyId, '$chapter')));
    if (manual.isNotEmpty) return manual;
    final d = Directory(p.join((await _smartRoot()).path, storyId, '$chapter'));
    // meta.json chỉ có khi Smart Offline đã tải xong cả chap.
    return File(p.join(d.path, _meta)).existsSync() ? _images(d) : [];
  }

  /// Dung lượng một chap tải tay.
  Future<int> chapterBytes(String storyId, int chapter) async {
    var total = 0;
    for (final f in _images(Directory(p.join((await _root()).path, storyId, '$chapter')))) {
      total += await f.length();
    }
    return total;
  }

  Future<List<int>> downloadedChapters(String storyId) async =>
      [for (final c in await listAll(storyId: storyId)) c.chapter];

  /// Mọi chap đã tải (của một bộ nếu có [storyId]), gồm cả chap Smart Offline tự tải.
  Future<List<OfflineChapter>> listAll({String? storyId}) async {
    final found = <String, OfflineChapter>{};
    for (final auto in [false, true]) {
      final root = auto ? await _smartRoot() : await _root();
      if (!await root.exists()) continue;
      final stories = storyId != null
          ? [Directory(p.join(root.path, storyId))]
          : root.listSync().whereType<Directory>().toList();
      for (final s in stories) {
        if (!await s.exists()) continue;
        final id = p.basename(s.path);
        for (final c in s.listSync().whereType<Directory>()) {
          final n = int.tryParse(p.basename(c.path));
          if (n == null) continue;
          final meta = File(p.join(c.path, _meta));
          if (auto && !meta.existsSync()) continue;
          final images = _images(c);
          if (images.isEmpty) continue;
          var bytes = 0;
          for (final f in images) {
            bytes += await f.length();
          }
          var quality = OfflineQuality.light;
          try {
            final m = jsonDecode(await meta.readAsString()) as Map<String, dynamic>;
            quality = OfflineQuality.values.firstWhere(
              (q) => q.name == m['quality'],
              orElse: () => OfflineQuality.light,
            );
          } catch (_) {}
          final item = OfflineChapter(
            storyId: id,
            chapter: n,
            quality: quality,
            pages: images.length,
            bytes: bytes,
            auto: auto,
          );
          found.putIfAbsent(item.key, () => item);
        }
      }
    }
    return found.values.toList()
      ..sort((a, b) {
        final c = a.storyId.compareTo(b.storyId);
        return c != 0 ? c : a.chapter.compareTo(b.chapter);
      });
  }

  Future<void> delete(String storyId, int chapter) async {
    final d = Directory(p.join((await _root()).path, storyId, '$chapter'));
    if (await d.exists()) await d.delete(recursive: true);
  }

  Future<void> deleteMany(Iterable<OfflineChapter> items) async {
    for (final c in items) {
      await delete(c.storyId, c.chapter);
    }
    // Dọn thư mục bộ truyện đã rỗng.
    final root = await _root();
    if (!await root.exists()) return;
    for (final s in root.listSync().whereType<Directory>()) {
      if (s.listSync().isEmpty) await s.delete();
    }
  }

  static String fmt(int bytes) => bytes < 1024 * 1024
      ? '${(bytes / 1024).toStringAsFixed(0)} KB'
      : '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
}