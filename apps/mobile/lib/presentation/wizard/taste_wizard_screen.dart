import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/reading_taste.dart';
import '../../domain/models/tag_catalog.dart';
import '../widgets/bl_art.dart';

/// Chọn sở thích trên một màn hình. Dùng khi mở app lần đầu và từ Cài đặt.
class TasteWizardScreen extends ConsumerStatefulWidget {
  const TasteWizardScreen({super.key, this.onDone});

  /// Gọi sau khi lưu. Để trống thì trang tự đóng.
  final VoidCallback? onDone;

  @override
  ConsumerState<TasteWizardScreen> createState() => _TasteWizardScreenState();
}

class _TasteWizardScreenState extends ConsumerState<TasteWizardScreen> {
  late final ReadingTaste _old = ref.read(tasteProvider).valueOrNull ?? const ReadingTaste();
  late final _picked = [{..._old.kinds}, {..._old.origins}, {..._old.elements}];
  late final _tags = {..._old.tags};

  static final _steps = [
    ('Bạn thích đọc dòng nào?', [...tasteKinds.keys]),
    ('Truyện của nước nào?', [...tasteOrigins.keys]),
    ('Yếu tố bạn thích? (bỏ trống = tất cả)', [...tasteElements.keys]),
  ];

  Future<void> _finish(ReadingTaste taste) async {
    await saveTaste(taste);
    ref.invalidate(tasteProvider);
    if (!mounted) return;
    widget.onDone != null ? widget.onDone!() : Navigator.of(context).pop();
  }

  /// Một nhóm thu gọn được: tên nhóm, các mục đã chọn, mở ra mới thấy hết.
  Widget _group(int n, String title, List<String> options, Set<String> picked,
      {bool open = false}) {
    final chosen = options.where(picked.contains).toList();
    return Card(
      child: ExpansionTile(
        initiallyExpanded: open,
        shape: const Border(),
        leading: HeartBadge(index: n),
        title: Text(title),
        subtitle: chosen.isEmpty
            ? null
            : Text(chosen.join(', '), maxLines: 1, overflow: TextOverflow.ellipsis),
        childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(spacing: 8, runSpacing: 4, children: [
            for (final o in options)
              FilterChip(
                label: Text(o),
                selected: picked.contains(o),
                onSelected: (on) => setState(() => on ? picked.add(o) : picked.remove(o)),
              ),
          ]),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Dòng và nước phải chọn ít nhất một.
    final ready = _picked[0].isNotEmpty && _picked[1].isNotEmpty;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sở thích'),
        actions: [
          TextButton(onPressed: () => _finish(_old), child: const Text('Bỏ qua')),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ListView(children: [
                  const CoupleArt(),
                  const SizedBox(height: 12),
                  for (var i = 0; i < _steps.length; i++)
                    _group(i, _steps[i].$1, _steps[i].$2, _picked[i], open: i < 2),
                  // Thể loại đã có ở câu "Yếu tố" nên không hỏi lại.
                  for (final (n, g) in tagCatalog.entries.where((e) => e.key != 'Thể loại').indexed)
                    _group(n + _steps.length, g.key, g.value, _tags),
                ]),
              ),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                onPressed: ready
                    ? () => _finish(ReadingTaste(
                        kinds: _picked[0], origins: _picked[1], elements: _picked[2], tags: _tags))
                    : null,
                child: const Text('Xong'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
