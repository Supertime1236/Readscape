import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/di/providers.dart';
import 'settings_widgets.dart';

class BackupScreen extends ConsumerWidget {
  const BackupScreen({super.key});

  /// Writes one JSON file with everything and opens the share sheet, so it
  /// can be saved to Drive, sent to yourself, etc.
  Future<void> _backup(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final json = await ref.read(exportRepositoryProvider).exportLibraryJson();
      final d = DateTime.now();
      String two(int n) => n.toString().padLeft(2, '0');
      final name = 'readscape-backup-${d.year}${two(d.month)}${two(d.day)}-${two(d.hour)}${two(d.minute)}.json';
      final file = File('${Directory.systemTemp.path}/$name');
      await file.writeAsString(json);
      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path, mimeType: 'application/json')], subject: 'Sao lưu Readscape'),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Sao lưu bị lỗi: $e')));
    }
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final picked = await FilePicker.platform.pickFiles(type: FileType.any, withData: true);
    final bytes = picked?.files.single.bytes;
    if (bytes == null || !context.mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Khôi phục dữ liệu?'),
        content: const Text(
          'Dữ liệu trong file sẽ được gộp vào app. Truyện, nhân vật... trùng mã sẽ lấy bản trong file; '
          'những gì file không có vẫn giữ nguyên.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hủy')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Khôi phục')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(exportRepositoryProvider).importLibraryJson(utf8.decode(bytes));
      messenger.showSnackBar(const SnackBar(content: Text('Đã khôi phục dữ liệu.')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('File không hợp lệ hoặc khôi phục bị lỗi: $e')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => SettingsPage(
        title: 'Sao lưu & khôi phục',
        children: [
          GlassCard(children: [
            const ListTile(
              title: Text('Xuất dữ liệu'),
              subtitle: Text('Truyện, nhân vật, lịch sử đọc, phiên đọc, cảnh đã lưu và vị trí '
                  'đọc trong một file JSON. Không gồm cài đặt và API key.'),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: FilledButton.icon(
                onPressed: () => _backup(context, ref),
                icon: const Icon(Icons.ios_share),
                label: const Text('Tạo file và chia sẻ'),
              ),
            ),
          ]),
          GlassCard(children: [
            const ListTile(
              title: Text('Khôi phục dữ liệu'),
              subtitle: Text('Dữ liệu trong file được gộp vào app. Mục trùng ID lấy bản trong '
                  'file, mục không có trong file vẫn giữ nguyên.'),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: FilledButton.tonalIcon(
                onPressed: () => _restore(context, ref),
                icon: const Icon(Icons.restore),
                label: const Text('Chọn file JSON'),
              ),
            ),
          ]),
        ],
      );
}