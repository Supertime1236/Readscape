import 'dart:typed_data';

import 'package:flutter/services.dart';

const musicChannel = MethodChannel('readscape/music');

/// Bài đang phát trong Spotify hoặc YouTube Music.
class NowPlaying {
  const NowPlaying(this.title, this.artist, this.duration, this.position, this.next, this.art);
  final String title, artist;
  final int duration, position;
  final String? next;
  final Uint8List? art;

  /// [denied] = chưa cấp quyền truy cập thông báo.
  static Future<({bool denied, NowPlaying? song})> read() async {
    try {
      final m = await musicChannel.invokeMapMethod<String, Object?>('now');
      if (m == null) return (denied: false, song: null);
      if (m['denied'] == true) return (denied: true, song: null);
      return (
        denied: false,
        song: NowPlaying(
          m['title'] as String? ?? '',
          m['artist'] as String? ?? '',
          (m['duration'] as num?)?.toInt() ?? 0,
          (m['position'] as num?)?.toInt() ?? 0,
          m['next'] as String?,
          m['art'] as Uint8List?,
        ),
      );
    } catch (_) {
      return (denied: false, song: null);
    }
  }
}
