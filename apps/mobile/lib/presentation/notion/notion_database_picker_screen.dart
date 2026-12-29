import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/notion_sync_controller.dart';
import '../../domain/notion/notion_models.dart';
import '../widgets/soft_glass.dart';

/// Chọn database chứa danh sách truyện trong số những database
/// người dùng đã cấp quyền cho app.
class NotionDatabasePickerScreen extends ConsumerWidget {
  const NotionDatabasePickerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notionSyncControllerProvider);
    final controller = ref.read(notionSyncControllerProvider.notifier);
    final mapping = state.config.fieldMapping;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chọn database'),
        actions: [
          IconButton(
            tooltip: 'Tải lại danh sách',
            icon: const Icon(Icons.refresh),
            onPressed: state.loadingDatabases ? null : () => controller.loadDatabases(),
          ),
        ],
      ),
      body: state.loadingDatabases
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Chọn database chứa danh sách truyện của bạn. '
                  'Database giống mẫu "Manhwa/Manhua Track" nhất được xếp lên đầu.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                if (state.databases.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Text('Chưa có database nào được chia sẻ cho app.'),
                  ),
                ...state.databases.map((db) {
                  final score = db.matchScore(mapping);
                  final selected = db.id == state.config.databaseId;
                  return SoftCard(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: Icon(
                        selected ? Icons.radio_button_checked : Icons.table_chart_outlined,
                      ),
                      title: Text(db.title),
                      subtitle: Text(
                        'Khớp $score/${NotionDatabaseInfo.mappingColumnCount} cột của mẫu',
                      ),
                      trailing: score >= 5
                          ? Chip(
                              label: const Text('Có thể là danh sách truyện'),
                              visualDensity: VisualDensity.compact,
                              labelStyle: theme.textTheme.labelSmall,
                            )
                          : null,
                      onTap: () async {
                        await controller.selectDatabase(db);
                        if (context.mounted) Navigator.of(context).pop();
                      },
                    ),
                  );
                }),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    controller.startConnect();
                  },
                  icon: const Icon(Icons.add_link),
                  label: const Text('Không thấy? Cấp quyền thêm trên Notion'),
                ),
              ],
            ),
    );
  }
}