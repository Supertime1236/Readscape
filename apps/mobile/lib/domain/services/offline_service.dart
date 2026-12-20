import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

enum OfflineQuality {
  sharp('Nét', 'Ảnh gốc, nặng nhất'),
  light('Nhẹ', 'WebP 800px, nhẹ hơn khoảng 60-80%');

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
  });

  final String storyId;
  final int chapter;
  final OfflineQuality quality;
  final int pages;
  final int bytes;

  String get key => '$storyId/$chapter';
}

class OfflineService {
  OfflineService({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  static const _meta = 'meta.json';
  static const _lightWidth = 800;
  static const _lightQuality = 50;

  Future<Directory> _root() async {
    final r = await getApplicationDocumentsDirectory();
    return Directory(p.join(r.path, 'offline'));
  }

  Future<Directory> _chapterDir(String storyId, int chapter) async {
    final d = Directory(p.join((await _root()).path, storyId, '$chapter'));
    await d.create(recursive: true);
    return d;
  }

  Future<(Uint8List, String)> _shrink(Uint8List src, String origExt) async {
    for (final fmt in [CompressFormat.webp, CompressFormat.jpeg]) {
      try {
        final out = await FlutterImageCompress.compressWithList(
          src,
          minWidth: _lightWidth,
          minHeight: 1, // chỉ giới hạn theo chiều rộng
          quality: _lightQuality,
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
        final r = await _client.get(Uri.parse(urls[i]), headers: {
          'Referer': referer,
          'User-Agent': 'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36',
        }).timeout(const Duration(seconds: 30));
        if (r.statusCode == 200 && r.bodyBytes.isNotEmpty) {
          var ext = p.extension(Uri.parse(urls[i]).path);
          if (ext.isEmpty) ext = '.jpg';
          var bytes = r.bodyBytes;
          if (quality == OfflineQuality.light) {
            final shrunk = await _shrink(bytes, ext);
            bytes = shrunk.$1;
            ext = shrunk.$2;
          }
          await File(p.join(dir.path, '$name$ext')).writeAsBytes(bytes);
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

  Future<List<File>> pages(String storyId, int chapter) async {
    final dir = await _chapterDir(storyId, chapter);
    return dir
        .listSync()
        .whereType<File>()
        .where((f) => p.basename(f.path) != _meta)
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));
  }

  Future<List<int>> downloadedChapters(String storyId) async {
    final d = Directory(p.join((await _root()).path, storyId));
    if (!await d.exists()) return [];
    return d
        .listSync()
        .whereType<Directory>()
        .map((e) => int.tryParse(p.basename(e.path)))
        .whereType<int>()
        .toList()
      ..sort();
  }

  /// Mọi chap đã tải (của một bộ nếu có [storyId]), kèm chất lượng và dung lượng.
  Future<List<OfflineChapter>> listAll({String? storyId}) async {
    final root = await _root();
    if (!await root.exists()) return [];
    final stories = storyId != null
        ? [Directory(p.join(root.path, storyId))]
        : root.listSync().whereType<Directory>().toList();
    final out = <OfflineChapter>[];
    for (final s in stories) {
      if (!await s.exists()) continue;
      final id = p.basename(s.path);
      for (final c in s.listSync().whereType<Directory>()) {
        final n = int.tryParse(p.basename(c.path));
        if (n == null) continue;
        var bytes = 0, count = 0;
        var quality = OfflineQuality.light;
        for (final f in c.listSync().whereType<File>()) {
          bytes += await f.length();
          if (p.basename(f.path) == _meta) {
            try {
              final m = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
              quality = OfflineQuality.values.firstWhere(
                (q) => q.name == m['quality'],
                orElse: () => OfflineQuality.light,
              );
            } catch (_) {}
          } else {
            count++;
          }
        }
        if (count == 0) continue;
        out.add(OfflineChapter(
          storyId: id,
          chapter: n,
          quality: quality,
          pages: count,
          bytes: bytes,
        ));
      }
    }
    out.sort((a, b) {
      final c = a.storyId.compareTo(b.storyId);
      return c != 0 ? c : a.chapter.compareTo(b.chapter);
    });
    return out;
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