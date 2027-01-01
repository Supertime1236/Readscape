import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/smart_offline/smart_offline_providers.dart';
import '../../core/di/providers.dart';
import '../../domain/models/story.dart';
import '../../domain/smart_offline/smart_models.dart';
import 'smart_offline_section.dart';

/// Danh sách chương Smart Offline theo từng bộ truyện, có trạng thái, dung lượng và nút xoá.
class SmartOfflineManageScreen extends ConsumerWidget {
  const SmartOfflineManageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(smartStatsProvider); // làm mới khi hàng đợi đổi
    final manager = ref.watch(smartManagerProvider).valueOrNull;
    final stories = ref.watch(storiesProvider).valueOrNull ?? const <Story>[];
    final titles = {for (final s in stories) s.id: s.title};

    final groups = <String, List<SmartEntry>>{};
    for (final e in manager?.entries ?? const <SmartEntry>[]) {
      groups.putIfAbsent(e.storyId, () => []).add(e);
    }
    for (final l in groups.values) {
      l.sort((a, b) => a.chapter.compareTo(b.chapter));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Offline'),
        actions: [
          if (manager != null)
            IconButton(
              tooltip: manager.isPaused ? 'Tiếp tục tải' : 'Tạm dừng tải',
              icon: Icon(manager.isPaused ? Icons.play_arrow : Icons.pause),
              onPressed: () async {
                if (manager.isPaused) {
                  await manager.resume();
                } else {
                  manager.pause();
                }
              },
            ),
        ],
      ),
      body: manager == null
          ? const Center(child: CircularProgressIndicator())
          : groups.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('Chưa có chương nào được tự lưu.', textAlign: TextAlign.center),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                  children: [
                    for (final g in groups.entries) ...[
                      Padding(
                        padding: const EdgeInsets.only(top: 16, bottom: 4),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                titles[g.key] ?? 'Bộ đã xoá',
                                style: Theme.of(context).textTheme.titleSmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            TextButton(
                              onPressed: () => manager.deleteEntries([for (final e in g.value) e.key]),
                              child: const Text('Xoá cả bộ'),
                            ),
                          ],
                        ),
                      ),
                      for (final e in g.value)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(_icon(e.state)),
                          title: Text('Chap ${e.chapter}'),
                          subtitle: Text([
                            e.state.label,
                            if (e.state != SmartState.completed) '${(e.progress * 100).floor()}%',
                            if (e.state == SmartState.completed) formatBytes(e.bytes),
                            if (e.state == SmartState.completed && e.optimizedPages > 0) 'đã tối ưu',
                            if (e.state != SmartState.completed && e.lastError != null) e.lastError!,
                          ].join(' · ')),
                          trailing: IconButton(
                            tooltip: 'Xoá chương này',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => manager.deleteEntries([e.key]),
                          ),
                        ),
                    ],
                  ],
                ),
    );
  }

  IconData _icon(SmartState s) => switch (s) {
        SmartState.completed => Icons.download_done,
        SmartState.failed => Icons.error_outline,
        SmartState.paused => Icons.pause_circle_outline,
        SmartState.waiting => Icons.hourglass_empty,
        _ => Icons.downloading,
      };
}
