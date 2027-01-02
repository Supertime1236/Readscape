import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/di/providers.dart';
import '../theme.dart';
import '../widgets/bl_art.dart';

typedef _Month = ({int chapters, String story, String couple, List<String> tags});

/// Thẻ tổng kết gu đọc trong tháng, chia sẻ được dưới dạng ảnh.
class TasteCardScreen extends ConsumerStatefulWidget {
  const TasteCardScreen({super.key});

  @override
  ConsumerState<TasteCardScreen> createState() => _TasteCardScreenState();
}

class _TasteCardScreenState extends ConsumerState<TasteCardScreen> {
  final _card = GlobalKey();
  late final Future<_Month> _data = _load();

  Future<_Month> _load() async {
    final now = DateTime.now();
    final stories = await ref.read(storiesProvider.future);
    final history = ref.read(historyRepositoryProvider);
    var total = 0, best = 0;
    var topStory = '', topId = '';
    final tags = <String, int>{};
    for (final s in stories) {
      final n = (await history.forStory(s.id))
          .where((h) => h.readAt.year == now.year && h.readAt.month == now.month)
          .map((h) => h.chapter)
          .toSet()
          .length;
      if (n == 0) continue;
      total += n;
      for (final t in s.tags) {
        tags[t] = (tags[t] ?? 0) + n;
      }
      if (n > best) {
        best = n;
        topStory = s.title;
        topId = s.id;
      }
    }
    var couple = '';
    if (topId.isNotEmpty) {
      final cast = await ref.read(characterRepositoryProvider).watchForStory(topId).first;
      // Hai nhân vật đầu danh sách, thường là cặp chính.
      if (cast.length >= 2) couple = '${cast[0].name} × ${cast[1].name}';
    }
    final top = tags.keys.toList()..sort((a, b) => tags[b]!.compareTo(tags[a]!));
    return (chapters: total, story: topStory, couple: couple, tags: top.take(3).toList());
  }

  Future<void> _share() async {
    final box = _card.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (box == null) return;
    final image = await box.toImage(pixelRatio: 3);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (bytes == null) return;
    final file = File('${(await getTemporaryDirectory()).path}/gu_doc.png');
    await file.writeAsBytes(bytes.buffer.asUint8List());
    await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
  }

  Widget _line(String label, String value) => value.isEmpty
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Column(children: [
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
            Text(value,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
          ]),
        );

  @override
  Widget build(BuildContext context) {
    final month = DateTime.now().month;
    return Scaffold(
      appBar: AppBar(title: const Text('Thẻ gu đọc')),
      body: FutureBuilder<_Month>(
        future: _data,
        builder: (context, snap) {
          final d = snap.data;
          if (d == null) return const Center(child: CircularProgressIndicator());
          return ListView(padding: const EdgeInsets.all(24), children: [
            RepaintBoundary(
              key: _card,
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF2B1B4E), Brand.violet, Brand.magenta],
                  ),
                ),
                child: Column(children: [
                  Text('Gu đọc tháng $month',
                      style: const TextStyle(color: Colors.white, fontSize: 22)),
                  const SizedBox(height: 12),
                  const CoupleArt(),
                  _line('Số chapter đã đọc', '${d.chapters}'),
                  _line('Bộ đọc nhiều nhất', d.story),
                  _line('Cặp đôi của tháng', d.couple),
                  _line('Mô-típ hay đọc', d.tags.join(' • ')),
                  const SizedBox(height: 18),
                  const Text('Readscape', style: TextStyle(color: Colors.white60)),
                ]),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _share,
              icon: const Icon(Icons.ios_share),
              label: const Text('Chia sẻ ảnh'),
            ),
          ]);
        },
      ),
    );
  }
}
