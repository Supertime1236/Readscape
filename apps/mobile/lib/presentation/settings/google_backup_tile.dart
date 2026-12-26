import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/providers.dart';
import '../../domain/services/google_backup.dart';

class GoogleBackupTile extends ConsumerStatefulWidget {
  const GoogleBackupTile({super.key});

  @override
  ConsumerState<GoogleBackupTile> createState() => _GoogleBackupTileState();
}

class _GoogleBackupTileState extends ConsumerState<GoogleBackupTile> {
  String? _email;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final email = await GoogleBackup.email();
    if (mounted) setState(() => _email = email);
  }

  Future<void> _run(Future<String> Function() action) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      messenger.showSnackBar(SnackBar(content: Text(await action())));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Google bị lỗi: $e')));
    }
    if (!mounted) return;
    setState(() => _busy = false);
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.read(exportRepositoryProvider);
    return ListTile(
      leading: const Icon(Icons.cloud_sync_outlined),
      title: Text(_email == null ? 'Đăng nhập Google' : 'Sao lưu Google Drive ngay'),
      subtitle: Text(_email ?? 'Lưu dữ liệu vào Drive của bạn, cài lại vẫn lấy được.'),
      enabled: !_busy,
      trailing: _email == null
          ? null
          : IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Đăng xuất',
              onPressed: _busy
                  ? null
                  : () => _run(() async {
                        await GoogleBackup.disconnect();
                        return 'Đã đăng xuất.';
                      }),
            ),
      onTap: () => _run(() async {
        if (_email == null) {
          await GoogleBackup.connect(repo);
          return 'Đã đăng nhập và đồng bộ dữ liệu.';
        }
        return await GoogleBackup.upload(repo)
            ? 'Đã sao lưu lên Drive.'
            : 'Chưa sao lưu được: thư viện trống hoặc cần đăng nhập lại.';
      }),
    );
  }
}