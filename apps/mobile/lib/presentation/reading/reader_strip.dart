import 'dart:async';

import 'package:flutter/material.dart';

import 'music_sheet.dart';
import 'now_playing.dart';

/// Dải mỏng khi thanh trên bị giấu: đồng hồ bên trái, nhạc bên phải.
/// Chừa phần giữa cho camera.
class ReaderStrip extends StatefulWidget {
  const ReaderStrip({super.key, required this.seconds});
  final ValueNotifier<int> seconds;

  @override
  State<ReaderStrip> createState() => _ReaderStripState();
}

class _ReaderStripState extends State<ReaderStrip> {
  String _title = '';
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _refresh();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) => _refresh());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    final title = (await NowPlaying.read()).song?.title ?? '';
    if (mounted && title != _title) setState(() => _title = title);
  }

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontSize: 11, fontWeight: FontWeight.w600);
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(children: [
          ValueListenableBuilder<int>(
            valueListenable: widget.seconds,
            builder: (_, t, _) => Text(
              '${(t ~/ 60).toString().padLeft(2, '0')}:${(t % 60).toString().padLeft(2, '0')}',
              style: style,
            ),
          ),
          const Spacer(flex: 3),
          Expanded(
            flex: 4,
            child: InkWell(
              onTap: () => showMusicSheet(context),
              child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                const Icon(Icons.music_note, size: 14),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(_title, maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
                ),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}
