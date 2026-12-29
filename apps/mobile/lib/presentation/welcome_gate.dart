import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../application/reading_taste.dart';
import '../core/di/providers.dart';
import '../domain/services/google_backup.dart';
import '../domain/services/new_chapter_checker.dart';
import 'reading/in_app_browser_screen.dart';
import 'wizard/taste_wizard_screen.dart';

/// Màn chọn "Đăng nhập Google" hoặc "Khách" khi mới cài hoặc cài lại app.
/// Đồng thời tự sao lưu lên Drive mỗi khi rời app.
class WelcomeGate extends ConsumerStatefulWidget {
  const WelcomeGate({super.key, required this.child});

  final Widget child;

  /// Đang ở màn chào (hoặc chưa kiểm tra xong): app không tự mở màn Đồng bộ Notion.
  static bool active = true;

  /// Widget test bỏ qua màn chào, vì nó cần plugin đọc file thật.
  @visibleForTesting
  static bool skipForTest = false;

  @override
  ConsumerState<WelcomeGate> createState() => _WelcomeGateState();
}

class _WelcomeGateState extends ConsumerState<WelcomeGate> with WidgetsBindingObserver {
  bool? _show;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (WelcomeGate.skipForTest) {
      WelcomeGate.active = false;
      _show = false;
    } else {
      _checkNewChapters();
      _check();
      WidgetsBinding.instance.addPostFrameCallback((_) => _openFromWidget());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) _autoBackup();
    if (state == AppLifecycleState.resumed && !WelcomeGate.skipForTest) _openFromWidget();
    if (state == AppLifecycleState.resumed && !WelcomeGate.skipForTest) _checkNewChapters();
  }

  static const _widget = MethodChannel('readscape/widget');

  /// Mở app từ widget "Đọc tiếp": vào thẳng truyện đang đọc dở.
  Future<void> _openFromWidget() async {
    try {
      if (await _widget.invokeMethod<bool>('takeResume') != true) return;
      final stories = await ref.read(storyRepositoryProvider).getAll();
      final read = stories.where((s) => s.lastReadAt != null).toList()
        ..sort((a, b) => b.lastReadAt!.compareTo(a.lastReadAt!));
      if (read.isEmpty || !mounted) return;
      await Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => InAppBrowserScreen(initialStory: read.first)));
    } catch (_) {}
  }

  Future<void> _checkNewChapters() async {
    try {
      final stories = await ref.read(storyRepositoryProvider).getAll();
      if (!mounted) return;
      await NewChapterChecker.check(stories, ref.read(readingNotificationServiceProvider));
    } catch (_) {}
  }

  Future<void> _autoBackup() async {
    try {
      await GoogleBackup.upload(ref.read(exportRepositoryProvider));
    } catch (_) {
      // Mất mạng: lần rời app sau sẽ lưu lại.
    }
  }

  // Cờ nằm ngoài vùng Android tự sao lưu, nên cài lại sẽ thấy màn này.
  Future<File> _flag() async =>
      File('${(await getApplicationSupportDirectory()).path}/onboarded');

  Future<void> _check() async {
    try {
      if (await (await _flag()).exists()) return _finish();
      final stories = await ref.read(storyRepositoryProvider).getAll();
      if (stories.isNotEmpty) return _finish();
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

  Future<void> _signIn() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await GoogleBackup.connect(ref.read(exportRepositoryProvider));
      await _finish();
    } catch (e) {
      if (mounted) setState(() => _error = 'Đăng nhập không thành công: $e');
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    // Đổi truyện đang đọc thì cập nhật chữ trên widget.
    ref.listen(currentStoryProvider, (_, story) {
      if (story == null || WelcomeGate.skipForTest) return;
      final chapter = story.lastReadChapter ?? story.currentChapter;
      _widget
          .invokeMethod<void>('setStory',
              chapter == null ? story.title : '${story.title} · Chap $chapter')
          .catchError((_) {});
    });
    if (_show == null) return const Scaffold();
    if (_show == false) {
      if (WelcomeGate.skipForTest) return widget.child;
      final taste = ref.watch(tasteProvider);
      // Chưa chọn sở thích (kể cả người dùng cũ): hỏi một lần.
      return taste.hasValue && taste.value == null
          ? TasteWizardScreen(onDone: () {})
          : widget.child;
    }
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
                  'Đăng nhập Google để lấy lại danh sách truyện đã lưu.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                if (_busy)
                  const Center(child: CircularProgressIndicator())
                else ...[
                  if (_error != null) ...[
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                    const SizedBox(height: 16),
                  ],
                  FilledButton.icon(
                    onPressed: _signIn,
                    icon: const Icon(Icons.login),
                    label: const Text('Đăng nhập bằng Google'),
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