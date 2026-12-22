import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../domain/services/update_service.dart';

/// Tải APK của bản mới ngay trong app (có thanh tiến trình) rồi mở trình cài đặt
/// của Android. Bản mới cài đè lên, dữ liệu giữ nguyên, bạn chỉ bấm "Cài đặt".
/// Lỗi thì quay về cách cũ: mở link tải bằng trình duyệt.
Future<void> downloadAndInstallApk(BuildContext context, UpdateInfo info) async {
  final url = info.apkUrl;
  if (url == null) return;

  final nav = Navigator.of(context, rootNavigator: true);
  final messenger = ScaffoldMessenger.of(context);
  final progress = ValueNotifier<double?>(null);
  final client = http.Client();
  var cancelled = false;
  var dialogOpen = true;

  void closeDialog() {
    if (dialogOpen) {
      dialogOpen = false;
      nav.pop();
    }
  }

  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      title: Text('Đang tải bản ${info.version}'),
      content: ValueListenableBuilder<double?>(
        valueListenable: progress,
        builder: (_, v, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LinearProgressIndicator(value: v),
            const SizedBox(height: 10),
            Text(v == null ? 'Đang kết nối…' : '${(v * 100).round()}%'),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            cancelled = true;
            client.close();
            closeDialog();
          },
          child: const Text('Huỷ'),
        ),
      ],
    ),
  );

  try {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/readscape-update.apk');
    final response = await client.send(http.Request('GET', Uri.parse(url)));
    if (response.statusCode != 200) throw HttpException('HTTP ${response.statusCode}');

    final total = response.contentLength;
    var received = 0;
    final sink = file.openWrite();
    await for (final chunk in response.stream) {
      sink.add(chunk);
      received += chunk.length;
      if (total != null && total > 0) progress.value = received / total;
    }
    await sink.close();
    if (cancelled) return;

    closeDialog();
    final result = await OpenFilex.open(file.path, type: 'application/vnd.android.package-archive');
    if (result.type != ResultType.done) {
      messenger.showSnackBar(
        SnackBar(content: Text('Không mở được trình cài đặt: ${result.message}')),
      );
    }
  } catch (_) {
    if (cancelled) return;
    closeDialog();
    messenger.showSnackBar(
      const SnackBar(content: Text('Tải trong app lỗi, đang mở trình duyệt để tải.')),
    );
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } finally {
    client.close();
    progress.dispose();
  }
}