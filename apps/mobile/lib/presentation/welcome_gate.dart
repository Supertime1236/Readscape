import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../application/notion_sync_controller.dart';
import '../application/notion_two_way_sync.dart';
import '../core/di/providers.dart';

/// Màn chọn "Đăng nhập Notion" hoặc "Khách" khi mới cài hoặc cài lại app.
class WelcomeGate extends ConsumerStatefulWidget {
  const WelcomeGate({super.key, required this.child});

  final Widget child;

  /// Đang ở màn chào (hoặc chưa kiểm tra xong): app không tự mở màn Đồng bộ Notion.
  static bool active = true;

  @override
  ConsumerState<WelcomeGate> createState() => _WelcomeGateState();
}

class _WelcomeGateState extends ConsumerState<WelcomeGate> {
  bool? _show;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _check();
  }

  // Cờ nằm trong file riêng của app: không bị Google sao lưu, gỡ app là mất,
  // nên cài lại sẽ thấy màn này.
  Future<File> _flag() async =>
      File('${(await getApplicationSupportDirectory()).path}/onboarded');

  Future<void> _check() async {
    try {
      final flag = await _flag();
      if (await flag.exists()) return _finish();
      // Người đang dùng bản cũ cập nhật lên: đã có dữ liệu thì không hỏi.
      final stories = await ref.read(storyRepositoryProvider).getAll();
      final config = await ref.read(notionConfigStoreProvider).load();
      if (stories.isNotEmpty || config.isConfigured) return _finish();
      if (mounted) setState(() => _show = true);
    } catch (_) {
      WelcomeGate.active = false;
      if (mounted) setState(() => _show = false);
    }
  }

  Future<void> _finish() async {
    try {
      await (await _flag()).writeAsString('1');
    } catch (_) {}
    WelcomeGate.active = false;
    if (mounted) setState(() => _show = false);
  }

  /// Sau khi đăng nhập: chọn database truyện rồi tải về máy.
  Future<void> _load() async {
    if (_busy || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final notifier = ref.read(notionSyncControllerProvider.notifier);
    var state = ref.read(notionSyncControllerProvider);

    if (state.config.databaseId == null) {
      // Database khớp mẫu nhất; bằng nhau thì lấy cái sửa gần đây nhất.
      final mapping = state.config.fieldMapping;
      final old = DateTime(1970);
      final dbs = [...state.databases]..sort((a, b) {
          final score = b.matchScore(mapping).compareTo(a.matchScore(mapping));
          return score != 0 ? score : (b.lastEdited ?? old).compareTo(a.lastEdited ?? old);
        });
      if (dbs.first.matchScore(mapping) < 2) {
        setState(() {
          _busy = false;
          _error = 'Không thấy database truyện. Hãy cấp quyền đúng trang chứa danh sách.';
        });
        return;
      }
      await notifier.selectDatabase(dbs.first);
      state = ref.read(notionSyncControllerProvider);
    }

    await ref.read(notionConfigStoreProvider).save(state.config);
    final result = await ref.read(notionTwoWaySyncProvider).sync();
    if (!mounted) return;
    if (result.ok) {
      // Đã đăng nhập thì bật tự đồng bộ, để link và chapter luôn được lưu lên Notion.
      final repo = ref.read(settingsRepositoryProvider);
      await repo.save((await repo.get()).copyWith(autoPushNotion: true));
      return _finish();
    }
    setState(() {
      _busy = false;
      _error = result.error;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_show == null) return const Scaffold();
    if (_show == false) return widget.child;

    final notion = ref.watch(notionSyncControllerProvider);
    final config = notion.config;
    final working = _busy || notion.connecting || notion.loadingDatabases;
    final ready = config.isConfigured ||
        ((config.token?.isNotEmpty ?? false) && notion.databases.isNotEmpty);
    if (ready && !working && _error == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    }
    final error = _error ?? notion.error;
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Chào mừng đến Readscape',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Đăng nhập Notion để tải lại danh sách truyện đã lưu.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                if (working) ...[
                  const Center(child: CircularProgressIndicator()),
                  const SizedBox(height: 12),
                  const Text('Đang tải dữ liệu…', textAlign: TextAlign.center),
                ] else ...[
                  if (error != null) ...[
                    Text(
                      error,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (config.isConfigured && error != null) ...[
                    FilledButton(onPressed: _load, child: const Text('Thử tải lại')),
                    const SizedBox(height: 8),
                  ],
                  FilledButton.icon(
                    onPressed: () {
                      setState(() => _error = null);
                      ref.read(notionSyncControllerProvider.notifier).startConnect();
                    },
                    icon: const Icon(Icons.login),
                    label: const Text('Đăng nhập bằng Notion'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: _finish,
                    child: const Text('Dùng với tư cách khách'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}