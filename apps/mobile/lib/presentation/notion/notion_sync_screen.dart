import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/notion_sync_controller.dart';
import '../../domain/models/enums.dart';

// Known values taken directly from the user's own Notion database, so the
// mapping editor below doesn't need to "discover" them via an extra API call.
const _kKnownStatusValues = [
  'Chờ chap mới',
  'Drop',
  "I'll watch later",
  'Not started',
  'Ongoing',
  'Completed',
];

const _kKnownFinalStatusValues = [
  'Drop',
  'Unknown',
  'Hiatus',
  'Completed (Main story)',
  'Ongoing sidestories',
  'Continue',
  'Fully completed',
];

const _kKnownCategories = ['Manga', 'Anime', 'Live-action'];

class NotionSyncScreen extends ConsumerStatefulWidget {
  const NotionSyncScreen({super.key});

  @override
  ConsumerState<NotionSyncScreen> createState() => _NotionSyncScreenState();
}

class _NotionSyncScreenState extends ConsumerState<NotionSyncScreen> {
  final _tokenController = TextEditingController();
  final _databaseIdController = TextEditingController();
  bool _obscureToken = true;
  bool _controllersInitialized = false;

  @override
  void dispose() {
    _tokenController.dispose();
    _databaseIdController.dispose();
    super.dispose();
  }

  Future<void> _pasteToken() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text == null || text.isEmpty) return;
    _tokenController.text = text;
    await ref.read(notionSyncControllerProvider.notifier).updateToken(text);
  }

  Future<void> _pasteDatabaseId() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text == null || text.isEmpty) return;
    _databaseIdController.text = text;
    await ref.read(notionSyncControllerProvider.notifier).updateDatabaseId(text);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notionSyncControllerProvider);
    final controller = ref.read(notionSyncControllerProvider.notifier);

    if (state.configLoaded && !_controllersInitialized) {
      _tokenController.text = state.config.token ?? '';
      _databaseIdController.text = state.config.databaseId ?? '';
      _controllersInitialized = true;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Đồng bộ Notion')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // --- Step 1: connection ---
          _SectionCard(
            title: '1. Kết nối',
            children: [
              TextField(
                controller: _tokenController,
                obscureText: _obscureToken,
                decoration: InputDecoration(
                  labelText: 'Token',
                  hintText: 'secret_... hoặc ntn_...',
                  border: const OutlineInputBorder(),
                  isDense: true,
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Dán từ clipboard',
                        icon: const Icon(Icons.paste),
                        onPressed: _pasteToken,
                      ),
                      IconButton(
                        tooltip: _obscureToken ? 'Hiện' : 'Ẩn',
                        icon: Icon(_obscureToken ? Icons.visibility : Icons.visibility_off),
                        onPressed: () => setState(() => _obscureToken = !_obscureToken),
                      ),
                    ],
                  ),
                ),
                onChanged: controller.updateToken,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _databaseIdController,
                decoration: InputDecoration(
                  labelText: 'Database ID',
                  border: const OutlineInputBorder(),
                  isDense: true,
                  suffixIcon: IconButton(
                    tooltip: 'Dán từ clipboard',
                    icon: const Icon(Icons.paste),
                    onPressed: _pasteDatabaseId,
                  ),
                ),
                onChanged: controller.updateDatabaseId,
              ),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Token được lưu trên máy, kể cả khi gỡ cài đặt app vẫn giữ lại được '
                  'nếu điện thoại có bật sao lưu Google.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // --- Step 2: filter ---
          _SectionCard(
            title: '2. Chỉ nhập những mục là',
            children: [
              Wrap(
                spacing: 8,
                children: _kKnownCategories.map((c) {
                  final selected = state.config.includedCategories.contains(c);
                  return FilterChip(
                    label: Text(c),
                    selected: selected,
                    onSelected: (v) {
                      final next = Set<String>.from(state.config.includedCategories);
                      if (v) {
                        next.add(c);
                      } else {
                        next.remove(c);
                      }
                      controller.updateIncludedCategories(next);
                    },
                  );
                }).toList(),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // --- Advanced mapping, tucked away ---
          Card(
            margin: EdgeInsets.zero,
            child: ExpansionTile(
              title: const Text('Tuỳ chỉnh trạng thái (không bắt buộc)'),
              subtitle: const Text('App đã tự đoán sẵn, chỉ sửa nếu thấy sai'),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              children: [
                Text(
                  '"Status" (trạng thái đọc của bạn) được ưu tiên trước; chỉ khi bạn chưa '
                  'đặt Status thì app mới dùng "Final status" (trạng thái của tác phẩm).',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                Text('Status — của bạn', style: Theme.of(context).textTheme.labelLarge),
                ..._kKnownStatusValues.map(
                  (v) => _StatusMappingRow(
                    notionValue: v,
                    current: state.config.statusMapping[v] ?? StoryStatus.planToRead,
                    onChanged: (s) => controller.updateStatusMapping(v, s),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Final status — của tác phẩm/tác giả',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                ..._kKnownFinalStatusValues.map(
                  (v) => _StatusMappingRow(
                    notionValue: v,
                    current: state.config.finalStatusMapping[v] ?? StoryStatus.planToRead,
                    onChanged: (s) => controller.updateFinalStatusMapping(v, s),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // --- Step 3: fetch ---
          if (state.error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                state.error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          FilledButton.icon(
            onPressed: state.loading ? null : controller.fetchPreview,
            icon: state.loading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.cloud_download),
            label: Text(state.loading ? 'Đang tải...' : '3. Lấy danh sách từ Notion'),
          ),
          if (state.config.lastSyncedAt != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Lần đồng bộ gần nhất: ${state.config.lastSyncedAt}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),

          // --- Step 4: preview & import ---
          if (state.drafts.isNotEmpty) ...[
            const Divider(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${state.drafts.length} mục '
                  '(${state.drafts.where((d) => d.isNew).length} mới, '
                  '${state.drafts.where((d) => !d.isNew).length} đã có)',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Row(
                  children: [
                    TextButton(
                      onPressed: () => controller.selectAll(true),
                      child: const Text('Chọn tất cả'),
                    ),
                    TextButton(
                      onPressed: () => controller.selectAll(false),
                      child: const Text('Bỏ chọn'),
                    ),
                  ],
                ),
              ],
            ),
            ...state.drafts.asMap().entries.map((entry) {
              final i = entry.key;
              final d = entry.value;
              return CheckboxListTile(
                dense: true,
                value: d.selected,
                onChanged: (v) => controller.toggleDraft(i, v ?? false),
                title: Text(d.title),
                subtitle: Text(
                  [
                    d.isNew ? 'Mới' : 'Cập nhật',
                    d.mappedStatus.label,
                    if (d.chapters != null) 'Chapter ${d.chapters}',
                    if (d.chapterChanged)
                      '(hiện tại: ${d.existing!.lastReadChapter ?? d.existing!.currentChapter ?? '—'})',
                  ].join(' • '),
                ),
              );
            }),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: state.importing
                  ? null
                  : () async {
                      final count = await controller.importSelected();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Đã nhập $count truyện vào thư viện.')),
                        );
                      }
                    },
              icon: state.importing
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.library_add),
              label: Text(
                state.importing
                    ? 'Đang nhập...'
                    : '4. Nhập ${state.drafts.where((d) => d.selected).length} mục đã chọn',
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _StatusMappingRow extends StatelessWidget {
  const _StatusMappingRow({
    required this.notionValue,
    required this.current,
    required this.onChanged,
  });

  final String notionValue;
  final StoryStatus current;
  final ValueChanged<StoryStatus> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(notionValue, style: Theme.of(context).textTheme.bodySmall)),
          DropdownButton<StoryStatus>(
            value: current,
            isDense: true,
            items: StoryStatus.values
                .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
                .toList(),
            onChanged: (s) {
              if (s != null) onChanged(s);
            },
          ),
        ],
      ),
    );
  }
}
