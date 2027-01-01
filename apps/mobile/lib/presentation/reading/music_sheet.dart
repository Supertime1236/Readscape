import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const _channel = MethodChannel('readscape/music');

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

  Future<void> _open(String package, String name) async {
    final ok = await _channel.invokeMethod<bool>('open', package) ?? false;
    if (!ok && mounted) setState(() => _error = 'Máy chưa cài $name.');
  }

  Widget _button(IconData icon, String tooltip, String method, Object arg) => IconButton.filledTonal(
        tooltip: tooltip,
        iconSize: 28,
        icon: Icon(icon),
        onPressed: () => _channel.invokeMethod<void>(method, arg),
      );

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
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
