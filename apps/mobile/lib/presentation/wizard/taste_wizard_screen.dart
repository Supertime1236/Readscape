import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/reading_taste.dart';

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
                  for (var i = 0; i < _steps.length; i++) ...[
                    Text(_steps[i].$1, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      for (final o in _steps[i].$2)
                        FilterChip(
                          label: Text(o),
                          selected: _picked[i].contains(o),
                          onSelected: (on) =>
                              setState(() => on ? _picked[i].add(o) : _picked[i].remove(o)),
                        ),
                    ]),
                    const SizedBox(height: 20),
                  ],
                ]),
              ),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                onPressed: ready
                    ? () => _finish(ReadingTaste(
                        kinds: _picked[0], origins: _picked[1], elements: _picked[2]))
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
