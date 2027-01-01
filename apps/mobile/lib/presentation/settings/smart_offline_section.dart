import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/smart_offline/smart_offline_providers.dart';
import '../../application/smart_offline/smart_offline_settings.dart';
import '../../domain/smart_offline/image_policy.dart';
import '../../domain/smart_offline/smart_models.dart';
import '../../domain/smart_offline/smart_offline_engine.dart';
import '../theme.dart';
import '../widgets/icon_chip.dart';
import 'smart_offline_manage_screen.dart';
import '../widgets/soft_glass.dart';

String formatBytes(int b) {
  if (b < 1024 * 1024) return '${(b / 1024).toStringAsFixed(0)} KB';
  if (b < 1024 * 1024 * 1024) return '${(b / 1024 / 1024).toStringAsFixed(1)} MB';
  return '${(b / 1024 / 1024 / 1024).toStringAsFixed(2)} GB';
}

/// Mục "Smart Offline Download" trong Cài đặt.
class SmartOfflineSection extends ConsumerWidget {
  const SmartOfflineSection({super.key, this.embedded = false});

  /// Nằm trong thẻ của Settings: không vẽ thẻ và tiêu đề riêng.
  final bool embedded;

  static const _limitsMb = [500, 1024, 2048, 5120];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(smartOfflineSettingsProvider);
    final c = ref.read(smartOfflineSettingsProvider.notifier);
    final stats = ref.watch(smartStatsProvider).valueOrNull;
    final used = stats?.usedBytes ?? 0;
    final limitMb = s.limitBytes ~/ (1024 * 1024);
    final isCustom = !_limitsMb.contains(limitMb);

    final body = Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!embedded)
              ListTile(
              leading: const IconChip(icon: Icons.download_for_offline_outlined, color: Brand.sky),
              title: const Text('Smart Offline Download'),
              subtitle: const Text('Tự lưu chương đang đọc và các chương sắp đọc để đọc không cần mạng.'),
            ),
            SwitchListTile(
              title: const Text('Bật Smart Offline'),
              value: s.enabled,
              onChanged: c.setEnabled,
            ),
            ListTile(
              title: const Text('Tải trước khi đang đọc'),
              subtitle: Text('${s.preloadCount} chương kế tiếp'),
              trailing: SizedBox(
                width: 180,
                child: Slider(
                  value: s.preloadCount.toDouble(),
                  min: 0,
                  max: 10,
                  divisions: 10,
                  label: '${s.preloadCount}',
                  onChanged: s.enabled ? (v) => c.setPreload(v.round()) : null,
                ),
              ),
            ),
            SwitchListTile(
              title: const Text('Tự cập nhật truyện đang theo dõi'),
              subtitle: const Text('Tải chương mới của truyện đang đọc, ưu tiên bộ bạn hay đọc.'),
              value: s.autoFollowed,
              onChanged: s.enabled ? c.setAutoFollowed : null,
            ),
            SwitchListTile(
              title: const Text('Chỉ tải bằng Wi-Fi'),
              subtitle: Text(s.wifiOnly
                  ? 'Không bao giờ dùng dữ liệu di động để tự tải.'
                  : 'Cảnh báo: có thể tốn dữ liệu di động.'),
              value: s.wifiOnly,
              onChanged: s.enabled ? c.setWifiOnly : null,
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text('Tối ưu ảnh (chỉ áp dụng cho chương tải sau này)'),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SegmentedButton<ImageMode>(
                segments: const [
                  ButtonSegment(value: ImageMode.saveStorage, label: Text('Tiết kiệm')),
                  ButtonSegment(value: ImageMode.highQuality, label: Text('Chất lượng cao')),
                ],
                selected: {s.mode},
                onSelectionChanged: (v) => c.setMode(v.first),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Text(
                s.mode == ImageMode.saveStorage
                    ? 'Nén nhẹ để giảm dung lượng, không đổi độ phân giải.'
                    : 'Giữ chất lượng tối đa, chỉ nén khi giảm đáng kể. Không đổi độ phân giải.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            ListTile(
              title: const Text('Giới hạn dung lượng'),
              trailing: DropdownButton<int>(
                value: isCustom ? -1 : limitMb,
                onChanged: s.enabled
                    ? (v) async {
                        if (v == null) return;
                        if (v == -1) {
                          final mb = await _askCustom(context, limitMb);
                          if (mb != null) await c.setLimitMb(mb);
                        } else {
                          await c.setLimitMb(v);
                        }
                      }
                    : null,
                items: [
                  for (final mb in _limitsMb)
                    DropdownMenuItem(value: mb, child: Text(mb >= 1024 ? '${mb ~/ 1024} GB' : '$mb MB')),
                  DropdownMenuItem(value: -1, child: Text(isCustom ? '$limitMb MB' : 'Tuỳ chọn')),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LinearProgressIndicator(
                    value: s.limitBytes == 0 ? 0 : (used / s.limitBytes).clamp(0.0, 1.0),
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  const SizedBox(height: 6),
                  Text('Đã dùng ${formatBytes(used)} / ${formatBytes(s.limitBytes)}'),
                  Text(
                    '${stats?.comics ?? 0} truyện, ${stats?.chapters ?? 0} chương tự tải',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (stats?.progress != null) ...[
                    const SizedBox(height: 8),
                    Text('Đang tải: ${(stats!.progress! * 100).floor()}%'),
                    LinearProgressIndicator(value: stats.progress),
                  ],
                  if (stats != null && stats.byState.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final st in SmartState.values)
                            if ((stats.byState[st] ?? 0) > 0 && st != SmartState.completed)
                              Chip(
                                visualDensity: VisualDensity.compact,
                                label: Text('${st.label}: ${stats.byState[st]}'),
                              ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.folder_open),
              title: const Text('Quản lý nội dung Smart Offline'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SmartOfflineManageScreen()),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.delete_sweep_outlined),
              title: const Text('Xoá nội dung tự tải'),
              subtitle: const Text('Không ảnh hưởng đến Thư viện offline bạn tự tải.'),
              onTap: () => confirmDeleteAll(context, ref),
            ),
          ],
        ),
    );
    return embedded ? body : SoftCard(child: body);
  }

  static Future<int?> _askCustom(BuildContext context, int current) async {
    final c = TextEditingController(text: '$current');
    final v = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Giới hạn tuỳ chọn (MB)'),
        content: TextField(controller: c, keyboardType: TextInputType.number),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Huỷ')),
          FilledButton(onPressed: () => Navigator.pop(ctx, int.tryParse(c.text.trim())), child: const Text('Lưu')),
        ],
      ),
    );
    c.dispose();
    return v;
  }

  static Future<void> confirmDeleteAll(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xoá toàn bộ nội dung tự tải?'),
        content: const Text('Chỉ xoá các chương Smart Offline đã tự lưu. Thư viện offline của bạn được giữ nguyên.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Huỷ')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Xoá')),
        ],
      ),
    );
    if (ok != true) return;
    final m = await ref.read(smartManagerProvider.future);
    final keys = [for (final e in m.entries) e.key];
    final freed = await m.deleteEntries(keys);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Đã giải phóng ${formatBytes(freed)}.')));
    }
  }
}