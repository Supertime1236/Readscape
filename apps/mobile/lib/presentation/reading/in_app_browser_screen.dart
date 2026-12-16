import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/di/providers.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/story.dart';

/// Reads [initialStory] inside the app's own browser tab (not real Chrome —
/// Chrome doesn't expose any API for a third-party app to read its tabs, by
/// design). Because this WebView belongs to the app, it's allowed to read
/// its own current URL as navigation happens:
/// - the "currently reading" story (used by the Reading screen) switches to
///   match this tab the moment it opens, and switches again automatically
///   if you navigate to a URL that belongs to a different tracked story;
/// - the reading timer only counts time while this screen is actually open
///   (focused), not whenever the app happens to be running;
/// - high-confidence chapter detections apply automatically — no tap
///   needed — low-confidence ones still ask you to confirm.
class InAppBrowserScreen extends ConsumerStatefulWidget {
  const InAppBrowserScreen({super.key, required this.initialStory});

  final Story initialStory;

  @override
  ConsumerState<InAppBrowserScreen> createState() => _InAppBrowserScreenState();
}

class _InAppBrowserScreenState extends ConsumerState<InAppBrowserScreen> {
  late final WebViewController _controller;
  late Story _activeStory;
  String? _currentUrl;
  int? _pendingChapter;
  double _pendingConfidence = 0;
  bool _loading = true;
  String? _toast;
  Timer? _timer;
  int _seconds = 0;

  static const _autoApplyThreshold = 0.8;

  @override
  void initState() {
    super.initState();
    _activeStory = widget.initialStory;

    // This tab is now the one in focus — it owns the "currently reading"
    // story and the reading timer until it's closed.
    ref.read(activeStoryIdProvider.notifier).state = _activeStory.id;
    ref.read(inAppBrowserActiveProvider.notifier).state = true;
    ref.read(readingNotificationServiceProvider).init();

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _seconds++;
      if (_seconds % 60 == 0) {
        ref.read(readingServiceProvider).addMinutes(1);
      }
      if (_seconds % 30 == 0) {
        _updateNotification();
      }
    });

    final startUrl = _activeStory.sourceUrl;
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            if (mounted) setState(() => _loading = true);
          },
          onPageFinished: (url) => _onUrlChanged(url),
          // Sites that change chapter without a full page load (single-page
          // apps) never fire onPageFinished, so also watch the URL itself.
          onUrlChange: (change) {
            final url = change.url;
            if (url != null && url != _currentUrl) _onUrlChanged(url);
          },
        ),
      );
    if (startUrl != null) {
      _controller.loadRequest(Uri.parse(startUrl));
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    ref.read(inAppBrowserActiveProvider.notifier).state = false;
    ref.read(readingNotificationServiceProvider).cancel();
    super.dispose();
  }

  void _updateNotification() {
    final mm = (_seconds ~/ 60).toString().padLeft(2, '0');
    final ss = (_seconds % 60).toString().padLeft(2, '0');
    ref.read(readingNotificationServiceProvider).showOngoing(
          title: 'Đang đọc: ${_activeStory.title}',
          body: 'Đã đọc $mm:$ss · Chạm để quay lại app',
        );
  }

  Future<void> _onUrlChanged(String url) async {
    if (!mounted) return;
    setState(() {
      _loading = false;
      _currentUrl = url;
    });

    String? pageTitle;
    try {
      pageTitle = await _controller.getTitle();
    } catch (_) {
      // some pages (about:blank, certain redirects) don't expose a title
    }

    // If this URL is already tied to a DIFFERENT story than the one we
    // started on, switch tracking to it — this is the "switched reading
    // tabs" case. Only trusts an exact saved Source URL match (never a
    // fuzzy title guess), so normal browsing/ads never cause a false
    // switch.
    final byUrl = await ref.read(storyRepositoryProvider).findBySourceUrl(url);
    if (byUrl != null && byUrl.id != _activeStory.id) {
      setState(() {
        _activeStory = byUrl;
        _toast = 'Đã chuyển sang theo dõi "${byUrl.title}".';
        _pendingChapter = null;
      });
      ref.read(activeStoryIdProvider.notifier).state = byUrl.id;
    }

    try {
      final result = ref
          .read(urlImportServiceProvider)
          .import(rawUrl: url, pageTitle: pageTitle, matched: _activeStory);
      if (!mounted) return;

      final chapter = result.detection.chapter;
      final confidence = result.detection.confidence;
      final alreadyAt = _activeStory.lastReadChapter ?? _activeStory.currentChapter;

      if (chapter != null && chapter != alreadyAt && confidence >= _autoApplyThreshold) {
        // High confidence — apply immediately, no tap required.
        await _applyChapter(chapter, silent: false);
      } else if (chapter != null && chapter != alreadyAt) {
        // Low confidence — show it but wait for a manual confirm.
        setState(() {
          _pendingChapter = chapter;
          _pendingConfidence = confidence;
        });
      } else {
        setState(() => _pendingChapter = null);
      }
    } catch (_) {
      // Not every URL the WebView hits is a chapter page (ads, redirects,
      // the site's homepage) — silently skip those instead of showing an
      // error for normal browsing.
      if (mounted) setState(() => _pendingChapter = null);
    }
  }

  Future<void> _applyChapter(int chapter, {required bool silent}) async {
    final url = _currentUrl;
    if (url == null) return;
    try {
      String? pageTitle;
      try {
        pageTitle = await _controller.getTitle();
      } catch (_) {}
      final result = ref
          .read(urlImportServiceProvider)
          .import(rawUrl: url, pageTitle: pageTitle, matched: _activeStory);
      final updated = await ref.read(libraryControllerProvider.notifier).applyUrlImport(
            result: result,
            title: _activeStory.title,
            chapter: chapter,
            status: StoryStatus.reading,
          );
      if (!mounted) return;
      setState(() {
        _activeStory = updated;
        _pendingChapter = null;
        _toast = 'Đã tự động cập nhật chapter $chapter.';
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_activeStory.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: 'Mở bằng Chrome ngoài',
            icon: const Icon(Icons.open_in_browser),
            onPressed: _currentUrl == null
                ? null
                : () => launchUrl(Uri.parse(_currentUrl!), mode: LaunchMode.externalApplication),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_loading) const LinearProgressIndicator(minHeight: 2),
          if (_toast != null)
            Material(
              color: Theme.of(context).colorScheme.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Row(
                  children: [
                    Expanded(child: Text(_toast!, style: Theme.of(context).textTheme.bodySmall)),
                    IconButton(
                      icon: const Icon(Icons.close, size: 16),
                      onPressed: () => setState(() => _toast = null),
                    ),
                  ],
                ),
              ),
            ),
          if (_pendingChapter != null)
            Material(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Phát hiện chapter $_pendingChapter (chưa chắc chắn '
                        '${(_pendingConfidence * 100).round()}%)',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    FilledButton(
                      onPressed: () => _applyChapter(_pendingChapter!, silent: false),
                      child: const Text('Cập nhật'),
                    ),
                  ],
                ),
              ),
            ),
          Expanded(child: WebViewWidget(controller: _controller)),
        ],
      ),
    );
  }
}