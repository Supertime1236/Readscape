import 'dart:async';

import 'package:flutter/material.dart';

import 'now_playing.dart';

// Mã phím media của Android.
const _playPause = 85, _next = 87, _previous = 88;

/// Bảng điều khiển nhạc đang phát ở app khác, không cần rời trang truyện.
Future<void> showMusicSheet(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => const SafeArea(child: _MusicSheet()),
    );

class _MusicSheet extends StatefulWidget {
  const _MusicSheet();

  @override
  State<_MusicSheet> createState() => _MusicSheetState();
}

class _MusicSheetState extends State<_MusicSheet> {
  String? _error;
  NowPlaying? _song;
  bool _denied = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _refresh();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _refresh());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    final r = await NowPlaying.read();
    if (mounted) {
      setState(() {
        _song = r.song;
        _denied = r.denied;
      });
    }
  }

  String _time(int ms) => '${ms ~/ 60000}:${(ms ~/ 1000 % 60).toString().padLeft(2, '0')}';

  List<Widget> _nowPlaying() {
    final song = _song;
    if (_denied) {
      return [
        const Text('Để hiện tên bài và tiến trình, cần cấp quyền "Truy cập thông báo".'),
        TextButton(
          onPressed: () => musicChannel.invokeMethod<void>('access'),
          child: const Text('Cấp quyền'),
        ),
      ];
    }
    if (song == null) return const [Text('Chưa có bài nào từ Spotify hoặc YouTube Music.')];
    final art = song.art;
    return [
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: art == null
            ? const Icon(Icons.music_note, size: 48)
            : ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.memory(art, width: 52, height: 52, gaplessPlayback: true),
              ),
        title: Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(song.artist, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      if (song.duration > 0) ...[
        LinearProgressIndicator(value: (song.position / song.duration).clamp(0.0, 1.0).toDouble()),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(_time(song.position)),
          Text(_time(song.duration)),
        ]),
      ],
      Text(
        song.next == null ? 'App nhạc không cho biết bài kế tiếp.' : 'Tiếp theo: ${song.next}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    ];
  }

  Future<void> _open(String package, String name) async {
    final ok = await musicChannel.invokeMethod<bool>('open', package) ?? false;
    if (!ok && mounted) setState(() => _error = 'Máy chưa cài $name.');
  }

  Widget _button(IconData icon, String tooltip, String method, Object arg) => IconButton.filledTonal(
        tooltip: tooltip,
        iconSize: 28,
        icon: Icon(icon),
        onPressed: () => musicChannel.invokeMethod<void>(method, arg),
      );

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ..._nowPlaying(),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            FilledButton(
              onPressed: () => _open('com.spotify.music', 'Spotify'),
              child: const Text('Mở Spotify'),
            ),
            FilledButton(
              onPressed: () => _open('com.google.android.apps.youtube.music', 'YouTube Music'),
              child: const Text('Mở YouTube Music'),
            ),
          ]),
          const SizedBox(height: 16),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            _button(Icons.volume_down, 'Giảm âm lượng', 'volume', false),
            _button(Icons.skip_previous, 'Bài trước', 'key', _previous),
            _button(Icons.play_arrow, 'Phát hoặc tạm dừng', 'key', _playPause),
            _button(Icons.skip_next, 'Bài sau', 'key', _next),
            _button(Icons.volume_up, 'Tăng âm lượng', 'volume', true),
          ]),
          if (_error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(_error!)),
        ]),
      );
}
