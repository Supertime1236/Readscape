import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/notion_two_way_sync.dart';
import '../application/reading_timer_controller.dart';
import '../core/di/providers.dart';
import '../core/system_overlay.dart';
import '../domain/services/update_service.dart';
import '../domain/models/enums.dart';
import '../domain/models/story.dart';
import 'home/home_screen.dart';
import 'library/library_screen.dart';
import 'reading/reading_screen.dart';
import 'settings/settings_screen.dart';
import 'widgets/update_dialog.dart';
import 'statistics/statistics_screen.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> with WidgetsBindingObserver {
  bool _overlayVisible = false;
  String? _lastPushedKey;
  Timer? _syncDebounce;
  Timer? _syncPeriodic;

  /// Looks for a newer release on GitHub (at most every 12 hours).
  Future<void> _checkForUpdate() async {
    final info = await UpdateService().checkOnStartup();
    if (info == null || !mounted) return;
    await showUpdateDialog(context, info);
  }

  static const _pages = [
    HomeScreen(),
    LibraryScreen(),
    ReadingScreen(),
    StatisticsScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startAutoSync();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkForUpdate());
    if (!Platform.isAndroid) return;

    SystemOverlayController.init();
    SystemOverlayController.onChapterDelta = _applyChapterDelta;
    SystemOverlayController.onToggleTimer = () => ref.read(readingTimerProvider.notifier).toggle();
    SystemOverlayController.onClosed = () {
      if (!mounted) return;
      setState(() => _overlayVisible = false);
      _lastPushedKey = null;
    };

    // If the app process was kept alive while the bubble was already up
    // (e.g. after a hot restart), pick its state back up, and prompt for
    // notification permission on Android 13+ if needed.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncVisibilityFromNative();
      unawaited(ref.read(readingNotificationServiceProvider).requestPermission());
    });
  }

  @override
  void dispose() {
    _syncDebounce?.cancel();
    _syncPeriodic?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    SystemOverlayController.onChapterDelta = null;
    SystemOverlayController.onToggleTimer = null;
    SystemOverlayController.onClosed = null;
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Pull whatever changed in Notion while the app was in the background.
      _autoSync();
      if (Platform.isAndroid) _syncVisibilityFromNative();
    }
  }

  Future<void> _syncVisibilityFromNative() async {
    final showing = await SystemOverlayController.isShowing();
    if (!mounted) return;
    setState(() => _overlayVisible = showing);
    if (showing) _pushBubble(force: true);
  }

  void _applyChapterDelta(int delta) {
    final story = ref.read(currentStoryProvider);
    if (story == null) return;
    final current = story.lastReadChapter ?? story.currentChapter ?? 0;
    final next = current + delta < 0 ? 0 : current + delta;
    ref.read(libraryControllerProvider.notifier).save(
          story.copyWith(
            currentChapter: next,
            lastReadChapter: next,
            status: StoryStatus.reading,
          ),
        );
    // No need to push to the bubble here: saving changes the story, which
    // triggers the listener in build() below, which pushes the new value.
  }

  BubbleState _currentBubbleState() {
    final story = ref.read(currentStoryProvider);
    final timer = ref.read(readingTimerProvider);
    final custom = story?.customStatusLabel?.trim() ?? '';
    return BubbleState(
      title: story?.title ?? 'Chưa chọn truyện',
      chapter: story?.lastReadChapter ?? story?.currentChapter ?? 0,
      status: custom.isNotEmpty ? custom : (story?.status.label ?? 'Đang đọc'),
      elapsedSeconds: timer.seconds,
      running: timer.running,
    );
  }

  /// Sends the bubble its latest state — but only if it's visible and
  /// something it actually displays has changed (the bubble ticks its own
  /// clock, so a changing second count alone never triggers a push).
  Future<void> _pushBubble({bool force = false}) async {
    if (!Platform.isAndroid || !_overlayVisible) return;
    final state = _currentBubbleState();
    if (!force && state.key == _lastPushedKey) return;
    _lastPushedKey = state.key;
    await SystemOverlayController.show(state);
  }

  Future<void> _toggleOverlay() async {
    if (!Platform.isAndroid) return;

    if (_overlayVisible) {
      await SystemOverlayController.hide();
      if (!mounted) return;
      setState(() => _overlayVisible = false);
      _lastPushedKey = null;
      return;
    }

    var granted = await SystemOverlayController.hasPermission();
    if (!granted) {
      await SystemOverlayController.requestPermission();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Hãy bật quyền "Hiển thị trên các ứng dụng khác" cho app, rồi quay lại bấm nút này lần nữa.',
          ),
        ),
      );
      granted = await SystemOverlayController.hasPermission();
      if (!granted) return;
    }

    setState(() => _overlayVisible = true);
    await _pushBubble(force: true);
  }

  // ---------------------------------------------------- Notion auto-sync

  void _startAutoSync() {
    // Shortly after launch, then every few minutes while the app is open.
    Future<void>.delayed(const Duration(seconds: 4), _autoSync);
    _syncPeriodic = Timer.periodic(const Duration(minutes: 5), (_) => _autoSync());
  }

  /// Runs a two-way sync when "Tự động đồng bộ với Notion" is on. Skips quietly
  /// if one just ran or Notion isn't connected.
  Future<void> _autoSync({Duration minGap = const Duration(minutes: 2)}) async {
    final settings = ref.read(settingsProvider).valueOrNull;
    if (settings == null || !settings.autoPushNotion) return;
    final result = await ref.read(notionTwoWaySyncProvider).syncIfDue(minGap: minGap);
    if (result != null && result.changedAnything && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Notion: ${result.summary}'),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  /// A local edit (chapter, status...) was saved: push it a few seconds later
  /// instead of on every keystroke/tap.
  void _scheduleDebouncedSync() {
    _syncDebounce?.cancel();
    _syncDebounce = Timer(
      const Duration(seconds: 8),
      () => _autoSync(minGap: const Duration(seconds: 20)),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<List<Story>>>(storiesProvider, (_, _) => _scheduleDebouncedSync());
    // Keep the bubble live: whenever the current story (title / chapter /
    // status) or the clock's running state changes, push it down. The
    // clock's *seconds* are deliberately not watched here — the bubble
    // counts those itself, so we never spam the native side every second.
    ref.listen<Story?>(currentStoryProvider, (_, __) => _pushBubble());
    ref.listen<bool>(
      readingTimerProvider.select((s) => s.running),
      (_, __) => _pushBubble(force: true),
    );

    final index = ref.watch(shellTabIndexProvider);

    return Scaffold(
      body: IndexedStack(index: index, children: _pages),
      floatingActionButton: Platform.isAndroid && index != 1
          ? FloatingActionButton.small(
              onPressed: _toggleOverlay,
              tooltip: _overlayVisible ? 'Tắt bong bóng nổi' : 'Bật bong bóng nổi',
              child: Icon(_overlayVisible ? Icons.cancel_outlined : Icons.bubble_chart_outlined),
            )
          : null,
      // Floating pill-shaped bar with a bubble around the selected tab.
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: NavigationBar(
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        selectedIndex: index,
        onDestinationSelected: (i) => ref.read(shellTabIndexProvider.notifier).state = i,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Trang chủ',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Thư viện',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_stories_outlined),
            selectedIcon: Icon(Icons.auto_stories),
            label: 'Đang đọc',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Thống kê',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Cài đặt',
          ),
        ],
            ),
          ),
        ),
      ),
    );
  }
}