import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/cover_repair_controller.dart';

class CoverRepairDialog extends ConsumerStatefulWidget {
  const CoverRepairDialog({super.key});

  @override
  ConsumerState<CoverRepairDialog> createState() => _CoverRepairDialogState();
}

class _CoverRepairDialogState extends ConsumerState<CoverRepairDialog> {
  @override
  void initState() {
    super.initState();
    // Start from a clean state each time the dialog is opened (unless a
    // run is still going on in the background).
    Future.microtask(() {
      if (!ref.read(coverRepairProvider).running) {
        ref.read(coverRepairProvider.notifier).reset();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(coverRepairProvider);
    final controller = ref.read(coverRepairProvider.notifier);

    final Widget body;
    final List<Widget> actions;

    if (state.running) {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LinearProgressIndicator(value: state.total == 0 ? null : state.done / state.total),
          const SizedBox(height: 12),
          Text('Đã xử lý ${state.done}/${state.total} · tìm được ${state.found} ảnh'),
          if (state.current != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                state.current!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
        ],
      );
      actions = [TextButton(onPressed: controller.cancel, child: const Text('Dừng'))];
    } else if (state.finished) {
      body = Text(
        state.total == 0
            ? 'Bộ nào cũng đã có ảnh bìa rồi.'
            : '${state.cancelled ? 'Đã dừng. ' : 'Xong. '}Tìm được ${state.found} ảnh cho '
                '${state.done}/${state.total} bộ chưa có ảnh.'
                '${state.found < state.done ? '\nBộ còn thiếu có thể chọn ảnh thủ công: '
                    'mở bộ truyện → bấm vào avatar.' : ''}',
      );
      actions = [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Đóng')),
      ];
    } else {
      body = const Text(
        'Tìm lại ảnh bìa cho tất cả bộ đang chưa có ảnh (AniList, MangaUpdates, MangaDex).\n\n'
        'Nếu Cloud AI đang bật, khi tìm theo tên không ra thì AI sẽ gợi ý tên gốc / tên tiếng '
        'Anh của bộ để tìm lại chính xác hơn. Có thể mất vài phút nếu thư viện lớn.',
      );
      actions = [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
        FilledButton(onPressed: controller.start, child: const Text('Bắt đầu')),
      ];
    }

    return AlertDialog(
      title: const Text('Tìm lại ảnh bìa'),
      content: body,
      actions: actions,
    );
  }
}