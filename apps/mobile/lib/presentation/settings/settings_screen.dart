// lib/presentation/settings/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/notion_sync_controller.dart';
import '../../application/notion_two_way_sync.dart';
import '../../core/di/providers.dart';
import '../../domain/models/records.dart';
import '../../domain/services/update_service.dart';
import '../../application/app_palette.dart';
import '../notion/notion_sync_screen.dart';
import '../theme.dart';
import '../wizard/taste_wizard_screen.dart';
import '../widgets/update_dialog.dart';
import 'about_screen.dart';
import 'backup_screen.dart';
import 'cloud_ai_dialog.dart';
import 'google_backup_tile.dart';
import 'settings_widgets.dart';
import 'smart_offline_section.dart';

void _save(WidgetRef ref, UserSettings settings) =>
    ref.read(settingsRepositoryProvider).save(settings);

void _open(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

const _chevron = Icon(Icons.chevron_right);

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _deleteHistory(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xoá toàn bộ lịch sử đọc?'),
        content: const Text('Chỉ xoá danh sách lịch sử đọc. Thư viện, chapter đã đọc, ghi chú và '
            'thống kê phiên đọc vẫn giữ nguyên. Không thể hoàn tác.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Huỷ')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Xoá')),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(historyRepositoryProvider).deleteAll();
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Đã xoá lịch sử đọc.')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(settingsProvider);
    final s = async.valueOrNull;
    if (s == null) {
      return Scaffold(
        body: Center(
          child: async.hasError ? Text('${async.error}') : const CircularProgressIndicator(),
        ),
      );
    }
    final notion = ref.watch(notionSyncControllerProvider).config;
    final minutes = s.dailyMinutesLimit;

    Widget minuteChip(int n, String label) => ChoiceChip(
          label: Text(label),
          selected: minutes == n,
          onSelected: (_) => _save(ref, s.copyWith(dailyMinutesLimit: n)),
        );

    return SettingsPage(
      title: 'Cài đặt',
      children: [
        const GroupTitle('Đọc truyện'),
        GlassCard(children: [
          ListTile(
            title: const Text('Thời gian đọc mỗi ngày'),
            subtitle: Text(minutes == 0 ? 'Không giới hạn' : '$minutes phút'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(spacing: 8, runSpacing: 4, children: [
              for (final n in [15, 30, 45, 60, 90, 120]) minuteChip(n, '$n phút'),
              minuteChip(0, 'Không giới hạn'),
              ActionChip(
                label: const Text('Tùy chọn'),
                onPressed: () async {
                  final n = await askNumber(context, 'Số phút mỗi ngày', minutes, 'phút');
                  if (n != null && n >= 0) _save(ref, s.copyWith(dailyMinutesLimit: n));
                },
              ),
            ]),
          ),
          const ListTile(
            title: Text('Nhận diện đang đọc'),
            subtitle: Text('Tự động chỉ áp dụng khi có extension trên PC gửi xác nhận.'),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SegmentedButton<String>(
              // Giá trị cũ "askEveryTime" vẫn giữ trong dữ liệu, chỉ không chọn ô nào.
              emptySelectionAllowed: true,
              segments: const [
                ButtonSegment(value: 'manual', label: Text('Thủ công')),
                ButtonSegment(value: 'automatic', label: Text('Tự động')),
              ],
              selected: {
                if (s.readingDetection == 'manual' || s.readingDetection == 'automatic')
                  s.readingDetection,
              },
              onSelectionChanged: (v) {
                if (v.isNotEmpty) _save(ref, s.copyWith(readingDetection: v.first));
              },
            ),
          ),
          ListTile(
            title: const Text('Sở thích đề xuất'),
            subtitle: const Text('Dòng, nước và yếu tố hiện ở Trang chủ.'),
            trailing: _chevron,
            onTap: () => _open(context, const TasteWizardScreen()),
          ),
          ListTile(
            title: const Text('Cài đặt đọc chi tiết'),
            trailing: _chevron,
            onTap: () => _open(context, const _ReadingDetailScreen()),
          ),
        ]),
        const GroupTitle('Trí tuệ nhân tạo & đọc ngoại tuyến'),
        GlassCard(children: [
          SwitchListTile(
            title: const Text('Tự động nhận diện thông tin truyện'),
            subtitle: const Text('Cho AI dùng tên truyện, chapter và ghi chú.'),
            value: s.allowAiMetadata,
            onChanged: (v) => _save(ref, s.copyWith(allowAiMetadata: v)),
          ),
          SwitchListTile(
            title: const Text('Hỗ trợ nhận diện nội dung trang đọc'),
            subtitle: const Text('Hiện chưa có tính năng nào gửi nội dung trang.'),
            value: s.allowAiPageText,
            onChanged: (v) => _save(ref, s.copyWith(allowAiPageText: v)),
          ),
          ListTile(
            title: const Text('Kết nối dịch vụ AI bên ngoài'),
            subtitle: Text(s.allowCloudAi ? 'Đang bật' : 'Đang tắt'),
            trailing: _chevron,
            onTap: () => showCloudAiDialog(context),
          ),
        ]),
        const GlassCard(children: [
          Expander(
            icon: Icons.download_for_offline_outlined,
            title: 'Tải truyện thông minh',
            children: [SmartOfflineSection(embedded: true)],
          ),
        ]),
        const GroupTitle('Đồng bộ'),
        GlassCard(children: [
          Expander(
            icon: Icons.sync,
            title: 'Notion',
            children: [
              ListTile(
                title: const Text('Trạng thái'),
                subtitle: Text(notion.isConfigured
                    ? 'Đã chọn database ${notion.databaseTitle ?? ''}'
                    : 'Chưa kết nối đầy đủ'),
              ),
              SwitchListTile(
                title: const Text('Tự động đồng bộ 2 chiều'),
                subtitle: const Text('Chapter, trạng thái, link. Cùng sửa thì lấy bản mới hơn.'),
                value: s.autoPushNotion,
                onChanged: (v) => _save(ref, s.copyWith(autoPushNotion: v)),
              ),
              const _NotionSyncNowTile(),
              ListTile(
                leading: const Icon(Icons.tune),
                title: const Text('Quản lý kết nối & nhập truyện'),
                trailing: _chevron,
                onTap: () => _open(context, const NotionSyncScreen()),
              ),
            ],
          ),
        ]),
        const GlassCard(children: [
          Expander(icon: Icons.add_to_drive, title: 'Google Drive', children: [GoogleBackupTile()]),
        ]),
        const GroupTitle('Dữ liệu'),
        GlassCard(children: [
          for (final (icon, title) in const [
            (Icons.ios_share, 'Xuất dữ liệu'),
            (Icons.restore, 'Khôi phục dữ liệu'),
          ])
            ListTile(
              leading: Icon(icon),
              title: Text(title),
              trailing: _chevron,
              onTap: () => _open(context, const BackupScreen()),
            ),
        ]),
        GlassCard(children: [
          ListTile(
            leading: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error),
            title: const Text('Xoá lịch sử đọc'),
            subtitle: const Text('Thư viện truyện vẫn giữ nguyên.'),
            onTap: () => _deleteHistory(context, ref),
          ),
        ]),
        const GroupTitle('Ứng dụng'),
        GlassCard(children: [
          const ListTile(title: Text('Thông tin ứng dụng')),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: _UpdateButton(),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Giới thiệu ứng dụng'),
            trailing: _chevron,
            onTap: () => _open(context, const AboutScreen()),
          ),
        ]),
        const GroupTitle('Giao diện'),
        GlassCard(children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(spacing: 8, runSpacing: 4, children: [
              for (final p in AppPalette.values)
                ChoiceChip(
                  avatar: CircleAvatar(
                      backgroundColor: p == AppPalette.amoled ? Colors.black : p.seed),
                  label: Text(p.label),
                  selected: ref.watch(paletteProvider) == p,
                  onSelected: (_) => ref.read(paletteProvider.notifier).choose(p),
                ),
            ]),
          ),
        ]),
        const GroupTitle('Quyền riêng tư'),
        const GlassCard(children: [
          ListTile(
            title: Text('Dữ liệu ứng dụng'),
            subtitle: Text('Thư viện, ghi chú và lịch sử được lưu trên máy. App không thu thập '
                'lịch sử Chrome: trên Android, app chỉ nhận link bạn chia sẻ hoặc mở qua '
                'blreader://open?url=... Trình duyệt trong app đọc trang đang mở để nhận chapter '
                'và ảnh. Tên truyện được gửi tới các trang tra cứu để tìm bìa và chap mới. Notion '
                'và Google Drive chỉ nhận dữ liệu khi bạn kết nối.'),
          ),
          ListTile(
            title: Text('Dữ liệu khi dùng AI'),
            subtitle: Text('Khi Cloud AI bật và bạn dùng tính năng AI, app có thể gửi tên truyện, '
                'số chapter, câu hỏi, ghi chú, thông tin nhân vật và bookmark. Nếu bạn nhập cả '
                'Endpoint và API key, dữ liệu đến dịch vụ đó và key được gửi kèm để xác thực. Nếu '
                'không, dữ liệu đi qua máy chủ trung gian của Readscape tới dịch vụ AI (khi bản '
                'cài có AI dựng sẵn). Key lưu trên máy, không nằm trong file sao lưu. Việc lưu '
                'trữ ở phía dịch vụ theo chính sách của họ. Tắt Cloud AI thì xử lý trên máy.'),
          ),
        ]),
      ],
    );
  }
}

class _ReadingDetailScreen extends ConsumerWidget {
  const _ReadingDetailScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider).valueOrNull;
    return SettingsPage(
      title: 'Cài đặt đọc chi tiết',
      children: [
        if (s != null)
          GlassCard(children: [
            ListTile(
              title: const Text('Giới hạn chapter mỗi ngày'),
              subtitle: Text(s.dailyChapterLimit == 0
                  ? 'Không giới hạn'
                  : '${s.dailyChapterLimit} chapter'),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Wrap(spacing: 8, children: [
                for (final n in [1, 2, 3, 5, 10])
                  ChoiceChip(
                    label: Text('$n'),
                    selected: s.dailyChapterLimit == n,
                    onSelected: (_) => _save(ref, s.copyWith(dailyChapterLimit: n)),
                  ),
                ActionChip(
                  label: const Text('Tùy chọn'),
                  onPressed: () async {
                    final n = await askNumber(
                        context, 'Giới hạn chapter', s.dailyChapterLimit, 'chapter');
                    if (n != null && n >= 0) _save(ref, s.copyWith(dailyChapterLimit: n));
                  },
                ),
              ]),
            ),
          ]),
      ],
    );
  }
}

class _UpdateButton extends StatefulWidget {
  const _UpdateButton();

  @override
  State<_UpdateButton> createState() => _UpdateButtonState();
}

class _UpdateButtonState extends State<_UpdateButton> {
  bool _busy = false;

  Future<void> _checkUpdate(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(const SnackBar(content: Text('Đang kiểm tra bản mới trên GitHub...')));
    try {
      final info = await UpdateService().latestIfNewer();
      messenger.hideCurrentSnackBar();
      if (info == null) {
        messenger.showSnackBar(const SnackBar(content: Text('Bạn đang dùng bản mới nhất.')));
        return;
      }
      if (context.mounted) await showUpdateDialog(context, info, canSkip: false);
    } catch (e) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(content: Text('Không kiểm tra được: $e')));
    }
  }

  @override
  Widget build(BuildContext context) => FilledButton.tonalIcon(
        onPressed: _busy
            ? null
            : () async {
                setState(() => _busy = true);
                await _checkUpdate(context);
                if (mounted) setState(() => _busy = false);
              },
        icon: _busy
            ? const SizedBox(
                width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.system_update_alt),
        label: const Text('Kiểm tra cập nhật'),
      );
}

/// "Đồng bộ Notion ngay": runs the two-way sync on demand and shows what it did.
class _NotionSyncNowTile extends ConsumerStatefulWidget {
  const _NotionSyncNowTile();

  @override
  ConsumerState<_NotionSyncNowTile> createState() => _NotionSyncNowTileState();
}

class _NotionSyncNowTileState extends ConsumerState<_NotionSyncNowTile> {
  bool _busy = false;

  Future<void> _run() async {
    setState(() => _busy = true);
    final result = await ref.read(notionTwoWaySyncProvider).sync();
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.ok ? 'Notion: ${result.summary}' : result.summary),
        duration: const Duration(seconds: 6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final last = ref.watch(notionSyncLastResultProvider);
    final subtitle = last == null
        ? 'Lấy thay đổi từ Notion về và đẩy thay đổi trong app lên Notion.'
        : 'Lần gần nhất ${TimeOfDay.fromDateTime(last.at).format(context)}: ${last.summary}';
    return ListTile(
      leading: const Icon(Icons.sync_alt),
      title: const Text('Đồng bộ Notion ngay'),
      subtitle: Text(subtitle),
      trailing: _busy
          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
          : null,
      onTap: _busy ? null : _run,
    );
  }
}