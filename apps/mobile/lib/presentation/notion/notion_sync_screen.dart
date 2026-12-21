import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/notion_sync_controller.dart';
import '../../domain/models/enums.dart';
import '../theme.dart';
import 'notion_database_picker_screen.dart';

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

  /// Đang hiển thị trên màn hình hay không (để app.dart biết có cần mở lại
  /// màn này khi Notion gọi về app).
  static bool visible = false;

  @override
  ConsumerState<NotionSyncScreen> createState() => _NotionSyncScreenState();
}

class _NotionSyncScreenState extends ConsumerState<NotionSyncScreen> {
  @override
  void initState() {
    super.initState();
    NotionSyncScreen.visible = true;
  }

  @override
  void dispose() {
    NotionSyncScreen.visible = false;
    super.dispose();
  }

  void _openPicker() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const NotionDatabasePickerScreen()),
    );
  }

  Future<void> _confirmDisconnect() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ngắt kết nối Notion?'),
        content: const Text(
          'App sẽ xoá token Notion khỏi máy. Truyện đã nhập vào thư viện vẫn được giữ.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Huỷ'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Ngắt kết nối'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(notionSyncControllerProvider.notifier).disconnect();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notionSyncControllerProvider);
    final controller = ref.read(notionSyncControllerProvider.notifier);

    // Sau khi đăng nhập xong, tự mở màn chọn database.
    ref.listen<int>(
      notionSyncControllerProvider.select((s) => s.pickerRequest),
      (prev, next) {
        if (next != (prev ?? 0)) _openPicker();
      },
    );

    final config = state.config;
    final hasToken = (config.token ?? '').isNotEmpty;
    final busy = state.connecting || state.loadingDatabases;

    return Scaffold(
      appBar: AppBar(title: const Text('Đồng bộ Notion')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _NotionHero(),
          const SizedBox(height: 8),
          // --- Step 1: connection ---
          _SectionCard(
            title: '1. Kết nối',
            children: [
              if (!hasToken) ...[
                Text(
                  'Đăng nhập Notion để app lấy danh sách truyện của bạn. '
                  'Nếu bạn dùng tài khoản Google, hãy chọn "Tiếp tục với Google" '
                  'trên trang Notion, rồi tick chọn trang hoặc database chứa danh sách truyện.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: busy ? null : controller.startConnect,
                  icon: state.connecting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.link),
                  label: Text(state.connecting ? 'Đang kết nối...' : 'Kết nối Notion'),
                ),
              ] else ...[
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.check_circle, color: Colors.green),
                  title: Text(
                    config.workspaceName == null
                        ? 'Đã kết nối Notion'
                        : 'Đã kết nối: ${config.workspaceName}',
                  ),
                  subtitle: Text(
                    (config.databaseId ?? '').isEmpty
                        ? 'Chưa chọn database'
                        : 'Database: ${config.databaseTitle ?? config.databaseId}',
                  ),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: busy ? null : () => controller.loadDatabases(),
                      icon: state.loadingDatabases
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.table_chart_outlined),
                      label: Text(
                        (config.databaseId ?? '').isEmpty ? 'Chọn database' : 'Đổi database',
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: busy ? null : controller.startConnect,
                      icon: const Icon(Icons.add_link),
                      label: const Text('Cấp quyền thêm'),
                    ),
                    TextButton.icon(
                      onPressed: busy ? null : _confirmDisconnect,
                      icon: const Icon(Icons.link_off),
                      label: const Text('Ngắt kết nối'),
                    ),
                  ],
                ),
              ],
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Token được lưu mã hoá trong bộ nhớ an toàn của máy. '
                  'Nếu đổi máy hoặc cài lại app, bạn chỉ cần bấm "Kết nối Notion" lại.',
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


/// Hình đầu trang: logo Readscape nối với Notion.
class _NotionHero extends StatelessWidget {
  const _NotionHero();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 84,
            height: 84,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Brand.magenta, Brand.violet],
              ),
            ),
            child: Image.asset('assets/images/logo.png'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                gradient: const LinearGradient(colors: [Brand.magenta, Brand.sun]),
              ),
            ),
          ),
          Container(
            width: 84,
            height: 84,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFF6F1FF),
              borderRadius: BorderRadius.circular(26),
            ),
            child: const Text(
              'N',
              style: TextStyle(color: Brand.ink, fontSize: 40, fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }
}