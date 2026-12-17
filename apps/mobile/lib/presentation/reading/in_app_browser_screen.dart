import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

import '../../core/di/providers.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/story.dart';
import 'reader_scripts.dart';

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
///   needed — once you scroll to the end of the chapter (so just opening a
///   page never moves your progress); low-confidence ones still ask you to
///   confirm;
/// - floating previous/next chapter buttons, the scroll position of every
///   chapter is remembered, and the next chapter is warmed up in a hidden
///   WebView while you read.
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
  double _progress = 0;
  String? _toast;
  Timer? _timer;
  int _seconds = 0;

  static const _autoApplyThreshold = 0.8;

  late final StateController<bool> _browserActive;

  // Sites the main frame may navigate to. Seeded with the story's own site.
  // Anything else (ad redirects, popups, intent:// links) is blocked.
  final _allowedSites = <String>{};

  // Blocked main-frame requests, by host (latest URL wins). Shown from the
  // shield icon in the app bar.
  final _blocked = <String, Uri>{};

  // Per-page state; reset on every new URL.
  String? _nextUrl;
  String? _prevUrl;
  int? _nextChap;
  int? _prevChap;
  int? _pageChapter;
  double _pageConfidence = 0;
  bool _atEnd = false;
  bool _endApplied = false;

  // Hidden second WebView that warms up the next chapter (HTML, JS, first
  // images, Cloudflare check) so opening it is fast. The visible one covers it.
  WebViewController? _preload;
  String? _preloadedUrl;

  // Scroll position per page as a 0..1 ratio, kept in SharedPreferences.
  static const _scrollPrefsKey = 'bl_scroll_ratios';
  late final Future<Map<String, double>> _scrollStore = _loadScrollStore();
  final _pendingRatios = <String, double>{};
  Timer? _saveTimer;

  // Where you stopped, per story: the URL of the last chapter you finished.
  // Opened next time instead of sourceUrl, which can drift ahead of it.
  static const _resumePrefix = 'bl_resume_';

  // Hide ads between the chapter images (switch in the shield sheet).
  static const _hideAdsKey = 'bl_hide_ads';
  bool _hideAds = true;

  // Experimental: turn the white of chapter images black (SVG filter).
  static const _darkPagesKey = 'bl_dark_pages';
  bool _darkPages = false;
  int _adsHidden = 0;
  late final Future<void> _hideAdsReady = _loadHideAds();

  // Opening a chapter far ahead of what the story says you read: offer to go
  // back. Checked once per visit, on the first chapter page.
  bool _hintChecked = false;
  ({int chapter, String url})? _resumeHint;

  /// Registrable domain: m.site.com -> site.com, x.site.co.uk -> site.co.uk.
  static String _siteOf(String host) {
    final parts = host.toLowerCase().split('.');
    if (parts.length <= 2) return host.toLowerCase();
    final secondLevel = parts[parts.length - 2].length <= 3 && parts.last.length <= 2;
    return parts.sublist(parts.length - (secondLevel ? 3 : 2)).join('.');
  }

  void _showBlocked() {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          void change(VoidCallback fn) {
            setState(fn);
            setSheet(() {});
          }

          return SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SwitchListTile(
                  title: const Text('Tự ẩn quảng cáo trong chap'),
                  subtitle: Text(_hideAds ? 'Đã ẩn $_adsHidden mục ở trang này' : 'Đang tắt'),
                  value: _hideAds,
                  onChanged: (v) {
                    change(() => _hideAds = v);
                    _saveHideAds(v);
                    _controller.reload();
                  },
                ),
                SwitchListTile(
                  title: const Text('Nền trắng → đen (thử nghiệm)'),
                  subtitle: const Text('Đổi vùng trắng trong hình truyện thành đen. Có thể nặng máy.'),
                  value: _darkPages,
                  onChanged: (v) {
                    change(() => _darkPages = v);
                    _saveDarkPages(v);
                    _js('window.__blr&&window.__blr.setDark($v)');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.cleaning_services_outlined),
                  title: const Text('Xoá cache, cookie và dữ liệu web'),
                  subtitle: const Text('Chỉ của trình duyệt trong app, không đụng tới Chrome'),
                  onTap: () async {
                    await _clearWebData();
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                ),
                if (_blocked.isNotEmpty) ...[
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text('Trang muốn chuyển tới', style: Theme.of(ctx).textTheme.titleMedium),
                        ),
                        TextButton(
                          onPressed: () => change(_blocked.clear),
                          child: const Text('Từ chối hết'),
                        ),
                        FilledButton(
                          onPressed: () => change(() {
                            _allowedSites.addAll(_blocked.keys.map(_siteOf));
                            _blocked.clear();
                          }),
                          child: const Text('Cho phép hết'),
                        ),
                      ],
                    ),
                  ),
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        for (final e in _blocked.entries.toList())
                          ListTile(
                            dense: true,
                            title: Text(e.key),
                            subtitle: Text(e.value.toString(), maxLines: 1, overflow: TextOverflow.ellipsis),
                            trailing: TextButton(
                              child: const Text('Cho phép'),
                              onPressed: () {
                                change(() {
                                  _allowedSites.add(_siteOf(e.key));
                                  _blocked.remove(e.key);
                                });
                                _controller.loadRequest(e.value);
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _loadHideAds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _hideAds = prefs.getBool(_hideAdsKey) ?? true;
      _darkPages = prefs.getBool(_darkPagesKey) ?? false;
    } catch (_) {}
  }

  Future<void> _saveHideAds(bool v) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_hideAdsKey, v);
    } catch (_) {}
  }

  Future<void> _saveDarkPages(bool v) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_darkPagesKey, v);
    } catch (_) {}
  }

  /// The in-app browser keeps its own cookies/cache/storage, separate from
  /// Chrome's (it never writes to Chrome's history).
  Future<void> _clearWebData() async {
    await _controller.clearCache();
    await _controller.clearLocalStorage();
    await WebViewCookieManager().clearCookies();
    if (mounted) setState(() => _toast = 'Đã xoá cache và cookie của trình duyệt trong app.');
  }

  Future<void> _injectPage() async {
    await _hideAdsReady;
    if (!mounted) return;
    _js('window.__blrNoAds=${!_hideAds};window.__blrDark=$_darkPages;');
    _js(readerPageScript);
  }

  int? _chapterOf(String url) {
    try {
      return ref
          .read(urlImportServiceProvider)
          .import(rawUrl: url, pageTitle: null, matched: _activeStory)
          .detection
          .chapter;
    } catch (_) {
      return null;
    }
  }

  /// Opens the chapter you last finished. Falls back to sourceUrl when there
  /// is none, or when it no longer matches the progress the story shows
  /// (edited by hand or synced from Notion).
  Future<void> _start(String? sourceUrl) async {
    var url = sourceUrl;
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString('$_resumePrefix${_activeStory.id}');
      final expected = _activeStory.lastReadChapter ?? _activeStory.currentChapter;
      if (saved != null && expected != null && _chapterOf(saved) == expected) url = saved;
    } catch (_) {}
    if (!mounted || url == null) return;
    final host = Uri.tryParse(url)?.host;
    if (host != null && host.isNotEmpty) _allowedSites.add(_siteOf(host));
    _controller.loadRequest(Uri.parse(url));
  }

  /// Same URL with chapter [from] swapped for [to] (last match in the path).
  static String? _urlForChapter(String url, int from, int to) {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    final matches = RegExp('(?<![0-9])$from(?![0-9])').allMatches(uri.path).toList();
    if (matches.isEmpty) return null;
    final m = matches.last;
    return uri.replace(path: uri.path.replaceRange(m.start, m.end, '$to')).toString();
  }

  void _js(String code) {
    _controller.runJavaScript(code).catchError((_) {});
  }

  void _resetPage(String url) {
    _nextUrl = null;
    _prevUrl = null;
    _nextChap = null;
    _prevChap = null;
    _pageChapter = null;
    _pageConfidence = 0;
    _pendingChapter = null;
    _resumeHint = null;
    _adsHidden = 0;
    _atEnd = false;
    _endApplied = false;
    // The page we warmed up is now the visible one: free the hidden WebView.
    if (_preloadedUrl != null && _samePage(url, _preloadedUrl!)) {
      _preload?.loadRequest(Uri.parse('about:blank'));
      _preloadedUrl = null;
    }
  }

  static bool _samePage(String a, String b) {
    final x = Uri.tryParse(a);
    final y = Uri.tryParse(b);
    return x != null && y != null && x.host == y.host && x.path == y.path;
  }

  void _onMessage(String raw) {
    if (!mounted) return;
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      final url = m['url'] as String?;
      final current = _currentUrl;
      // Ignore messages from a page we already left.
      if (url == null || current == null || !_samePage(url, current)) return;
      if (m['t'] == 'links') {
        _onLinks(m);
      } else if (m['t'] == 'scroll') {
        _onScroll(m);
      } else if (m['t'] == 'ads') {
        final n = (m['n'] as num).toInt();
        if (n != _adsHidden) setState(() => _adsHidden = n);
      }
    } catch (_) {
      // malformed message from a page: ignore
    }
  }

  void _onLinks(Map<String, dynamic> m) {
    final next = _checkLink(m['next'] as String?, forward: true);
    final prev = _checkLink(m['prev'] as String?, forward: false);
    setState(() {
      _nextUrl = next?.url;
      _nextChap = next?.chapter;
      _prevUrl = prev?.url;
      _prevChap = prev?.chapter;
    });
  }

  /// A link the page offered as "next"/"previous" is only trusted when it
  /// stays on the allowed site and (if both chapters are known) really goes
  /// forward/backward.
  ({String url, int? chapter})? _checkLink(String? raw, {required bool forward}) {
    final uri = raw == null ? null : Uri.tryParse(raw);
    if (raw == null || uri == null) return null;
    if (_allowedSites.isNotEmpty && !_allowedSites.contains(_siteOf(uri.host))) return null;
    int? chapter;
    try {
      chapter = ref
          .read(urlImportServiceProvider)
          .import(rawUrl: raw, pageTitle: null, matched: _activeStory)
          .detection
          .chapter;
    } catch (_) {
      // not a recognisable chapter URL: still usable as a plain link
    }
    final here = _pageChapter;
    if (chapter != null && here != null && (forward ? chapter <= here : chapter >= here)) {
      return null;
    }
    return (url: raw, chapter: chapter);
  }

  void _onScroll(Map<String, dynamic> m) {
    final y = (m['y'] as num).toDouble();
    final max = (m['max'] as num).toDouble();
    final vh = (m['vh'] as num).toDouble();
    if (max <= vh) return; // shorter than two screens: not a chapter body
    final r = (y / max).clamp(0.0, 1.0).toDouble();
    final atEnd = r >= 0.9;
    if (atEnd != _atEnd) setState(() => _atEnd = atEnd);
    _rememberScroll(m['url'] as String, r);
    if (r >= 0.5) _maybePreload();
    if (atEnd) _maybeMarkRead();
  }

  /// Reached the end of a chapter we are sure about: save it as read.
  void _maybeMarkRead() {
    final chapter = _pageChapter;
    if (_endApplied || chapter == null || _pageConfidence < _autoApplyThreshold) return;
    _endApplied = true;
    final done = _activeStory.lastReadChapter;
    if (done != null && done >= chapter) return; // re-reading: never go backwards
    _applyChapter(chapter, silent: true);
  }

  void _maybePreload() {
    final next = _nextUrl;
    if (next == null || next == _preloadedUrl) return;
    _preloadedUrl = next;
    final existing = _preload;
    if (existing != null) {
      existing.loadRequest(Uri.parse(next));
      return;
    }
    late final WebViewController c;
    c = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          // Warm-up only: never follow redirects or ads from this one.
          onNavigationRequest: (r) => r.isMainFrame && !_samePage(r.url, _preloadedUrl ?? '')
              ? NavigationDecision.prevent
              : NavigationDecision.navigate,
          // Once it has loaded, drop the hidden WebView: its files stay in
          // the shared cache, and a second WebView would make scrolling janky.
          onPageFinished: (_) => Timer(const Duration(seconds: 6), () {
            if (mounted && identical(_preload, c)) setState(() => _preload = null);
          }),
        ),
      )
      ..loadRequest(Uri.parse(next));
    setState(() => _preload = c);
  }

  void _go(String url) {
    setState(() => _loading = true);
    _controller.loadRequest(Uri.parse(url));
  }

  // ---- remembered scroll positions ---------------------------------------

  static String _scrollKey(String url) => url.split('#').first;

  Future<Map<String, double>> _loadScrollStore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_scrollPrefsKey);
      if (raw == null) return {};
      final m = jsonDecode(raw) as Map<String, dynamic>;
      return {for (final e in m.entries) e.key: (e.value as num).toDouble()};
    } catch (_) {
      return {};
    }
  }

  void _rememberScroll(String url, double ratio) {
    if (ratio <= 0.02) return; // a page that just loaded must not wipe the saved spot
    _pendingRatios[_scrollKey(url)] = ratio;
    _saveTimer ??= Timer(const Duration(seconds: 2), _flushScroll);
  }

  Future<void> _flushScroll() async {
    _saveTimer = null;
    if (_pendingRatios.isEmpty) return;
    final pending = Map<String, double>.of(_pendingRatios);
    _pendingRatios.clear();
    final store = await _scrollStore;
    for (final e in pending.entries) {
      store.remove(e.key);
      // Finished chapters restart from the top next time.
      if (e.value < 0.9) store[e.key] = e.value;
    }
    while (store.length > 150) {
      store.remove(store.keys.first);
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_scrollPrefsKey, jsonEncode(store));
    } catch (_) {
      // losing a scroll position is harmless
    }
  }

  Future<void> _restoreScroll(String url) async {
    final ratio = (await _scrollStore)[_scrollKey(url)];
    if (ratio == null || !mounted || _currentUrl != url) return;
    _js('window.__blr&&window.__blr.restore($ratio)');
  }

  NavigationDecision _onNavigationRequest(NavigationRequest request) {
    if (!request.isMainFrame) return NavigationDecision.navigate;
    final uri = Uri.tryParse(request.url);
    if (uri == null) return NavigationDecision.prevent;
    if (uri.scheme == 'about') return NavigationDecision.navigate;
    // intent://, market://, javascript: ... open other apps or run code.
    if (uri.scheme != 'http' && uri.scheme != 'https') return NavigationDecision.prevent;
    if (_allowedSites.isEmpty || _allowedSites.contains(_siteOf(uri.host))) {
      return NavigationDecision.navigate;
    }
    if (mounted && _blocked[uri.host]?.toString() != uri.toString()) {
      setState(() => _blocked[uri.host] = uri);
    }
    return NavigationDecision.prevent;
  }

  @override
  void initState() {
    super.initState();
    _activeStory = widget.initialStory;

    // This tab is now the one in focus — it owns the "currently reading"
    // story and the reading timer until it's closed.
    // Riverpod forbids changing providers while the tree is building
    // (initState/dispose), so do it right after.
    _browserActive = ref.read(inAppBrowserActiveProvider.notifier);
    Future(() {
      if (!mounted) return;
      ref.read(activeStoryIdProvider.notifier).state = _activeStory.id;
      _browserActive.state = true;
    });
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
    final startHost = startUrl == null ? null : Uri.tryParse(startUrl)?.host;
    if (startHost != null && startHost.isNotEmpty) _allowedSites.add(_siteOf(startHost));
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel('Reader', onMessageReceived: (m) => _onMessage(m.message))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            _js(readerEarlyScript);
            if (mounted) {
              setState(() {
                _loading = true;
                _progress = 0;
              });
            }
          },
          onProgress: (p) {
            if (mounted) setState(() => _progress = p / 100);
          },
          onNavigationRequest: _onNavigationRequest,
          onPageFinished: (url) => _onUrlChanged(url, finished: true),
          // Sites that change chapter without a full page load (single-page
          // apps) never fire onPageFinished, so also watch the URL itself.
          onUrlChange: (change) {
            final url = change.url;
            if (url != null && url != _currentUrl) _onUrlChanged(url);
          },
        ),
      );
    _start(startUrl);
    unawaited(_scrollStore); // start reading saved positions now
    unawaited(_hideAdsReady);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _saveTimer?.cancel();
    _flushScroll();
    Future(() => _browserActive.state = false);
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

  Future<void> _onUrlChanged(String url, {bool finished = false}) async {
    if (!mounted) return;
    final newPage = url != _currentUrl;
    setState(() {
      if (finished) _loading = false;
      _currentUrl = url;
      if (newPage) _resetPage(url);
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
      _pageChapter = chapter;
      _pageConfidence = confidence;

      if (chapter != null && chapter != alreadyAt && confidence >= _autoApplyThreshold) {
        // High confidence — applied by _maybeMarkRead once you reach the end
        // of the chapter, no tap required.
        setState(() => _pendingChapter = null);
      } else if (chapter != null && chapter != alreadyAt) {
        // Low confidence — show it but wait for a manual confirm.
        setState(() {
          _pendingChapter = chapter;
          _pendingConfidence = confidence;
        });
      } else {
        setState(() => _pendingChapter = null);
      }

      // Story says "read up to 26" but this page is chapter 29: offer to go back.
      final last = _activeStory.lastReadChapter;
      if (finished && !_hintChecked && chapter != null) {
        _hintChecked = true;
        if (last != null && chapter > last && confidence >= _autoApplyThreshold) {
          final back = _urlForChapter(url, chapter, last);
          if (back != null) setState(() => _resumeHint = (chapter: last, url: back));
        }
      }
    } catch (_) {
      // Not every URL the WebView hits is a chapter page (ads, redirects,
      // the site's homepage) — silently skip those instead of showing an
      // error for normal browsing.
      if (mounted) setState(() => _pendingChapter = null);
    }
    if (!mounted) return;
    _injectPage();
    if (finished) _restoreScroll(url);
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
      final applied = await ref.read(libraryControllerProvider.notifier).applyUrlImport(
            result: result,
            title: _activeStory.title,
            chapter: chapter,
            status: StoryStatus.reading,
          );
      // Library and Notion show lastReadChapter first, so set it too.
      final updated = applied.copyWith(lastReadChapter: chapter);
      await ref.read(libraryControllerProvider.notifier).save(updated);
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('$_resumePrefix${updated.id}', url);
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        _activeStory = updated;
        _pendingChapter = null;
        _toast = 'Đã lưu chapter $chapter.';
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
      }
    }
  }

  Widget _navBubbles() {
    final prev = _prevUrl;
    final next = _nextUrl;
    return Row(
      children: [
        if (prev != null)
          _NavBubble(
            icon: Icons.chevron_left,
            label: _prevChap == null ? 'Chap trước' : 'Chap $_prevChap',
            onTap: () => _go(prev),
          ),
        const Spacer(),
        if (next != null)
          _NavBubble(
            icon: Icons.chevron_right,
            iconAfter: true,
            highlighted: _atEnd,
            label: _nextChap == null ? 'Chap sau' : 'Chap $_nextChap',
            onTap: () => _go(next),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Slim bar: more room for the page.
      appBar: AppBar(
        toolbarHeight: 40,
        leadingWidth: 44,
        titleSpacing: 0,
        title: Text(
          _activeStory.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            tooltip: 'Quảng cáo & trang bị chặn',
            visualDensity: VisualDensity.compact,
            icon: Badge(
              isLabelVisible: _blocked.isNotEmpty,
              label: Text('${_blocked.length}'),
              child: const Icon(Icons.shield_outlined, size: 20),
            ),
            onPressed: _showBlocked,
          ),
          IconButton(
            tooltip: 'Mở bằng Chrome ngoài',
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.open_in_browser, size: 20),
            onPressed: _currentUrl == null
                ? null
                : () => launchUrl(Uri.parse(_currentUrl!), mode: LaunchMode.externalApplication),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_loading)
            LinearProgressIndicator(value: _progress == 0 ? null : _progress, minHeight: 3),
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
          if (_resumeHint != null)
            Material(
              color: Theme.of(context).colorScheme.tertiaryContainer,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Bạn đã đọc đến chap ${_resumeHint!.chapter}, trang này là chap ${_pageChapter ?? '?'}.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    FilledButton(
                      onPressed: () {
                        final h = _resumeHint!;
                        setState(() => _resumeHint = null);
                        _go(h.url);
                      },
                      child: Text('Về chap ${_resumeHint!.chapter}'),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 16),
                      onPressed: () => setState(() => _resumeHint = null),
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Warm-up WebView for the next chapter, hidden under the main one.
                if (_preload == null)
                  const SizedBox.shrink()
                else
                  Positioned(
                    left: 0,
                    top: 0,
                    right: 0,
                    height: 400,
                    child: WebViewWidget(controller: _preload!),
                  ),
                // Hybrid composition: noticeably smoother scrolling than the default.
                Positioned.fill(
                  child: WebViewWidget.fromPlatformCreationParams(
                    params: AndroidWebViewWidgetCreationParams(
                      controller: _controller.platform,
                      displayWithHybridComposition: true,
                    ),
                  ),
                ),
                Positioned(left: 12, right: 12, bottom: 12, child: _navBubbles()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Small pill button floating over the page. The "next" one lights up once
/// you reach the end of the chapter.
class _NavBubble extends StatelessWidget {
  const _NavBubble({
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconAfter = false,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool iconAfter;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = highlighted ? scheme.onPrimary : scheme.onSurface;
    final parts = <Widget>[
      Icon(icon, size: 18, color: fg),
      Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg)),
    ];
    return Material(
      color: highlighted ? scheme.primary : scheme.surfaceContainerHighest.withValues(alpha: 0.85),
      shape: const StadiumBorder(),
      elevation: 2,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: iconAfter ? parts.reversed.toList() : parts,
          ),
        ),
      ),
    );
  }
}