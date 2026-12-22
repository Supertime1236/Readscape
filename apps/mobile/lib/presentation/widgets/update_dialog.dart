import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../domain/services/update_service.dart';
import 'apk_installer.dart';

/// "A new version is out" dialog. [canSkip] adds "Bỏ qua bản này" (used for the
/// automatic check at startup, so the same version is not offered again).
Future<void> showUpdateDialog(BuildContext context, UpdateInfo info, {bool canSkip = true}) {
  final notes = info.notes.length > 800 ? '${info.notes.substring(0, 800)}…' : info.notes;
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Có bản mới ${info.version}'),
      content: SingleChildScrollView(
        child: Text(
          notes.isEmpty ? 'Có bản cập nhật mới trên GitHub.' : notes,
          style: Theme.of(ctx).textTheme.bodyMedium,
        ),
      ),
      actions: [
        if (canSkip)
          TextButton(
            onPressed: () {
              UpdateService().skip(info.version);
              Navigator.pop(ctx);
            },
            child: const Text('Bỏ qua bản này'),
          ),
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Để sau')),
        FilledButton(
          onPressed: () {
            Navigator.pop(ctx);
            if (info.apkUrl != null) {
              // Tải ngay trong app rồi mở trình cài đặt, bạn chỉ cần bấm Cài đặt.
              downloadAndInstallApk(context, info);
            } else {
              launchUrl(Uri.parse(info.pageUrl), mode: LaunchMode.externalApplication);
            }
          },
          child: Text(info.apkUrl == null ? 'Mở trang tải' : 'Tải về'),
        ),
      ],
    ),
  );
}