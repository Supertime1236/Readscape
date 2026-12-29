import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/reading_taste.dart';

/// 3 câu hỏi chọn sở thích. Dùng khi mở app lần đầu và từ Cài đặt.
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
  int _step = 0;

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
    final (question, options) = _steps[_step];
    final picked = _picked[_step];
    final last = _step == _steps.length - 1;
    return Scaffold(
      appBar: AppBar(
        leading: _step == 0 ? null : BackButton(onPressed: () => setState(() => _step--)),
        title: Text('Sở thích ${_step + 1}/${_steps.length}'),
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
              LinearProgressIndicator(value: (_step + 1) / _steps.length),
              const SizedBox(height: 24),
              Text(question, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  child: Wrap(spacing: 10, runSpacing: 10, children: [
                    for (final o in options)
                      FilterChip(
                        label: Padding(padding: const EdgeInsets.all(8), child: Text(o)),
                        selected: picked.contains(o),
                        onSelected: (on) =>
                            setState(() => on ? picked.add(o) : picked.remove(o)),
                      ),
                  ]),
                ),
              ),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                // Hai câu đầu phải chọn ít nhất một.
                onPressed: !last && picked.isEmpty
                    ? null
                    : () => last
                        ? _finish(ReadingTaste(
                            kinds: _picked[0], origins: _picked[1], elements: _picked[2]))
                        : setState(() => _step++),
                child: Text(last ? 'Xong' : 'Tiếp tục'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
