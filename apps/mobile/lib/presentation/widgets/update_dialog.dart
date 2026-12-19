import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../domain/services/update_service.dart';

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
            // The browser downloads the APK; tap it to install over the current app.
            launchUrl(Uri.parse(info.downloadUrl), mode: LaunchMode.externalApplication);
            Navigator.pop(ctx);
          },
          child: Text(info.apkUrl == null ? 'Mở trang tải' : 'Tải về'),
        ),
      ],
    ),
  );
}