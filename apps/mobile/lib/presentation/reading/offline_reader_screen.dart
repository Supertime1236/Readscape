import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/providers.dart';
import 'music_sheet.dart';
import 'reading_tone.dart';

class OfflineReaderScreen extends ConsumerStatefulWidget {
  const OfflineReaderScreen({
    super.key,
    required this.storyId,
    required this.title,
    required this.chapter,
  });

  final String storyId;
  final String title;
  final int chapter;

  @override
  ConsumerState<OfflineReaderScreen> createState() => _OfflineReaderScreenState();
}

class _OfflineReaderScreenState extends ConsumerState<OfflineReaderScreen> {
  late int _chapter = widget.chapter;
  late Future<List<File>> _pages = _load();

  ReadingTone _tone = ReadingTone.light;

  @override
  void initState() {
    super.initState();
    ReadingTone.load().then((t) {
      if (mounted) setState(() => _tone = t);
    });
  }

  Future<List<File>> _load() =>
      ref.read(offlineServiceProvider).pages(widget.storyId, _chapter);

  Future<void> _go(int delta) async {
    final list = await ref.read(offlineServiceProvider).downloadedChapters(widget.storyId);
    final next = _chapter + delta;
    if (!list.contains(next)) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Chap $next chưa tải.')));
      }
      return;
    }
    setState(() {
      _chapter = next;
      _pages = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.title} · Chap $_chapter',
            maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: 'Nhạc',
            icon: const Icon(Icons.music_note),
            onPressed: () => showMusicSheet(context),
          ),
          TextButton(
            onPressed: () {
              setState(() => _tone = _tone.next);
              _tone.save();
            },
            child: Text(_tone.label),
          ),
          IconButton(icon: const Icon(Icons.chevron_left), onPressed: () => _go(-1)),
          IconButton(icon: const Icon(Icons.chevron_right), onPressed: () => _go(1)),
        ],
      ),
      body: FutureBuilder<List<File>>(
        future: _pages,
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final files = snap.data!;
          if (files.isEmpty) return const Center(child: Text('Chap này chưa tải.'));
          return ColorFiltered(
              colorFilter: ColorFilter.mode(_tone.color ?? Colors.white, BlendMode.multiply),
              child: InteractiveViewer(
            minScale: 1,
            maxScale: 4,
            child: Scrollbar(
              thumbVisibility: true,
              interactive: true,
              child: ListView.builder(
                primary: true,
                itemCount: files.length,
                itemBuilder: (_, i) => Image.file(files[i], fit: BoxFit.fitWidth),
              ),
            ),
          ));
        },
      ),
    );
  }
}