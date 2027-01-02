import 'dart:async';
import 'dart:convert';
import 'ad_hosts.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

import '../../core/di/providers.dart';
import '../../domain/smart_offline/html_images.dart';
import '../../application/smart_offline/smart_offline_providers.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/records.dart';
import '../../domain/models/story.dart';
import '../../domain/services/offline_service.dart';
import '../../domain/services/url_import_service.dart';
import 'emotions.dart';
import 'music_sheet.dart';
import 'now_playing.dart';
import 'reader_strip.dart';
import 'reader_scripts.dart';
import 'reading_tone.dart';

/// Resolves the active chapter of a WebView page from its [url], [pageTitle],
/// and optional DOM [pageHeading], marking [isReliable] when confidence meets
/// [threshold] or when page context ([hasChapterNav] / [storyImageCount])
/// confirms an adjacent numeric chapter URL.
({UrlImportResult result, int? chapter, double confidence, bool isReliable})
    resolveWebViewChapter({
  required UrlImportService importer,
  required Story story,
  required String url,
  String? pageTitle,
  String? pageHeading,
  bool hasChapterNav = false,
  int storyImageCount = 0,
  double threshold = 0.8,
}) {
  var best = importer.import(rawUrl: url, pageTitle: pageTitle, matched: story);
  if ((best.detection.chapter == null || best.detection.confidence < threshold) &&
      (pageHeading ?? '').trim().isNotEmpty) {
    final fallback = importer.import(
      rawUrl: url,
      pageTitle: pageHeading!.trim(),
      matched: story,
    );
    if (fallback.detection.chapter != null &&
        fallback.detection.confidence > best.detection.confidence) {
      best = fallback;
    }
  }
  final chapter = best.detection.chapter;
  final confidence = best.detection.confidence;
  final alreadyAt = story.lastReadChapter ?? story.currentChapter;
  final reasonableJump = alreadyAt == null || chapter == null || (chapter - alreadyAt).abs() <= 100;
  final isReliable = chapter != null &&
      (confidence >= threshold || ((hasChapterNav || storyImageCount >= 3) && reasonableJump));
  return (result: best, chapter: chapter, confidence: confidence, isReliable: isReliable);
}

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
  const InAppBrowserScreen({
    super.key,
    required this.initialStory,
    this.startUrl,
    this.onExitUrl,
    this.startRatio,
    this.searchMode = false,
    
  });

  final Story initialStory;

  /// Open this page instead of the saved resume point (used by bookmarks),
  /// scrolled to [startRatio] (0..1) once it has loaded.
  final String? startUrl;
  final double? startRatio;
  final bool searchMode;
  final Future<void> Function(String url)? onExitUrl;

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
  final _readSeconds = ValueNotifier<int>(0); // chỉ vẽ lại ô đồng hồ mỗi giây
  bool _barHidden = false;
  double _lastY = 0;
  // Chốt chỗ đọc dở ngay khi mở trang, trước khi cú kéo mới ghi đè lên.
  ({String key, Future<double?> ratio})? _savedAtOpen;
  double? _resumeRatio; // chỗ đọc dở của trang này, nếu chưa quay lại được
  static const _device = MethodChannel('readscape/reader');

  /// Bật/tắt giữ sáng màn hình và cuộn bằng nút âm lượng.
  void _setReading(bool on) {
    _device.setMethodCallHandler(on
        ? (call) async {
            if (call.method != 'volume') return;
            final direction = call.arguments == true ? 1 : -1;
            _js('window.scrollBy({top: $direction * window.innerHeight * 0.8, behavior: "smooth"})');
          }
        : null);
    unawaited(_device.invokeMethod<void>('setReading', on).catchError((_) {}));
  }

  /// Ẩn/hiện thanh trên cùng cả thanh trạng thái và điều hướng của Android.
  void _setBarHidden(bool hide) {
    _barHidden = hide;
    SystemChrome.setEnabledSystemUIMode(
        hide ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge);
  }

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
  String? _pageHeading;
  String? _lastPageTitle;
  int _storyImageCount = 0;
  String? _smartKey;
  bool _atEnd = false;
  bool _endApplied = false;
  double _scrollRatio = 0; // 0..1, last reported position on this page
  bool _usedStartRatio = false;
  bool _exiting = false;
  bool _searchLocked = false;

  // Offline download: quality picked in the sheet, used when the page
  // answers with its list of story image URLs.
  OfflineQuality _dlQuality = OfflineQuality.light;
  bool _downloading = false;
  // Chỉ nhận danh sách ảnh ngay sau khi người dùng bấm tải.
  bool _awaitingImages = false;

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

  // Clean Image Reader: show only static story image(s) + site attribution.
  static const _cleanReaderKey = 'bl_clean_reader';
  bool _cleanReader = false;
  // Auto-scroll: 1 = Chậm, 2 = Vừa, 3 = Nhanh.
  static const _autoScrollSpeedKey = 'bl_auto_scroll_speed';
  int _autoScrollSpeed = 2;
  bool _autoScrolling = false;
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
                  title: const Text('Chỉ xem ảnh truyện (Clean Reader)'),
                  subtitle: const Text('Ẩn phần thừa của web, chỉ giữ ảnh tĩnh và tên trang nguồn'),
                  value: _cleanReader,
                  onChanged: (v) {
                    change(() => _cleanReader = v);
                    _saveBoolPref(_cleanReaderKey, v);
                    _js('window.__blr&&window.__blr.setClean($v)');
                  },
                ),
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
      _dim = (prefs.getInt(_dimKey) ?? 0).clamp(0, 1);
      _tapScroll = prefs.getBool(_tapScrollKey) ?? true;
      _tone = await ReadingTone.load();
      _applyTone();
      _readStoryPrefs(prefs);
      if (mounted) setState(() {});
    } catch (_) {}
  }

  Future<void> _saveBoolPref(String key, bool v) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(key, v);
    } catch (_) {}
  }

  Future<void> _saveIntPref(String key, int v) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(key, v);
    } catch (_) {}
  }

  static const _tapScrollKey = 'bl_tap_scroll';
  bool _tapScroll = true;

  // Mỗi truyện nhớ riêng; chưa chỉnh lần nào thì theo lựa chọn gần nhất.
  String _own(String key) => '${key}_${_activeStory.id}';

  void _readStoryPrefs(SharedPreferences prefs) {
    _cleanReader = prefs.getBool(_own(_cleanReaderKey)) ??
        prefs.getBool(_cleanReaderKey) ??
        false;
    _autoScrollSpeed = (prefs.getInt(_own(_autoScrollSpeedKey)) ??
            prefs.getInt(_autoScrollSpeedKey) ??
            2)
        .clamp(1, 3);
  }

  Future<void> _saveHideAds(bool v) => _saveBoolPref(_hideAdsKey, v);

  void _toggleCleanReader() {
    final next = !_cleanReader;
    setState(() => _cleanReader = next);
    _saveBoolPref(_cleanReaderKey, next);
    _saveBoolPref(_own(_cleanReaderKey), next);
    _js('window.__blr&&window.__blr.setClean($next)');
  }

  void _toggleAutoScroll() {
    final next = !_autoScrolling;
    setState(() => _autoScrolling = next);
    _js('window.__blr&&window.__blr.setAutoScroll(${next ? _autoScrollSpeed : 0})');
  }

  void _setAutoScrollSpeed(int speed) {
    setState(() {
      _autoScrollSpeed = speed;
      _autoScrolling = true;
    });
    _saveIntPref(_autoScrollSpeedKey, speed);
    _saveIntPref(_own(_autoScrollSpeedKey), speed);
    _js('window.__blr&&window.__blr.setAutoScroll($speed)');
  }

  /// Quick bookmark of the scene on screen: "Chap 26 · 65%" plus a short note.
  Future<void> _saveBookmark() async {
    final url = _currentUrl;
    if (url == null) return;
    final chapter = _pageChapter ?? _chapterOf(url) ?? _activeStory.currentChapter;
    final percent = (_scrollRatio * 100).round().clamp(0, 100);
    final label = '${chapter == null ? 'Trang này' : 'Chap $chapter'} · $percent%';
    final note = TextEditingController();
    final saved = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.of(ctx).viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Lưu cảnh: $label', style: Theme.of(ctx).textTheme.titleMedium),
            const SizedBox(height: 12),
            TextField(
              controller: note,
              autofocus: true,
              maxLength: 160,
              maxLines: 2,
              textInputAction: TextInputAction.done,
              onSubmitted: (v) => Navigator.pop(ctx, v),
              decoration: const InputDecoration(
                hintText: 'Ghi chú ngắn (không bắt buộc)',
                border: OutlineInputBorder(),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: () => Navigator.pop(ctx, note.text),
                child: const Text('Lưu'),
              ),
            ),
          ],
        ),
      ),
    );
    // The sheet is still animating out; dispose after it is gone.
    Future.delayed(const Duration(milliseconds: 500), note.dispose);
    if (saved == null) return;
    await ref.read(bookmarkRepositoryProvider).add(
          StoryBookmark(
            id: const Uuid().v4(),
            storyId: _activeStory.id,
            chapter: chapter,
            percent: percent,
            note: saved.trim(),
            url: url,
            createdAt: DateTime.now(),
          ),
        );
    if (mounted) setState(() => _toast = 'Đã lưu cảnh $label.');
  }

  // ---- offline download ---------------------------------------------------

  /// Asks for the quality (Nét / Nhẹ), then asks the page for its story images.
  Future<void> _downloadChapter() async {
    if (_downloading) return;
    if (_pageChapter == null) {
      setState(() => _toast = 'Chưa nhận diện được số chap.');
      return;
    }
    final q = await showModalBottomSheet<OfflineQuality>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Tải chap $_pageChapter để đọc ngoại tuyến',
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
            ),
            for (final o in OfflineQuality.values)
              ListTile(
                leading: Icon(o == OfflineQuality.sharp ? Icons.hd : Icons.compress),
                title: Text(o.label),
                subtitle: Text(o.hint),
                onTap: () => Navigator.pop(ctx, o),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (q == null || !mounted) return;
    _dlQuality = q;
    setState(() => _toast = 'Đang lấy danh sách ảnh...');
    _awaitingImages = true;
    _js('window.__blr&&window.__blr.getImages()');
  }

  Future<void> _finishDownload(List<String> urls) async {
    if (_downloading) return;
    final chapter = _pageChapter;
    final url = _currentUrl;
    if (urls.isEmpty || chapter == null || url == null) {
      if (mounted) setState(() => _toast = 'Không tìm thấy ảnh để tải.');
      return;
    }
    _downloading = true;
    try {
      final ok = await ref.read(offlineServiceProvider).download(
            storyId: _activeStory.id,
            chapter: chapter,
            urls: urls,
            referer: url,
            quality: _dlQuality,
            onProgress: (d, t) {
              if (mounted) setState(() => _toast = 'Đang tải chap $chapter: $d/$t');
            },
          );
      if (!mounted) return;
      final size = OfflineService.fmt(
          await ref.read(offlineServiceProvider).chapterBytes(_activeStory.id, chapter));
      if (mounted) {
        setState(() => _toast =
            'Đã tải chap $chapter (${_dlQuality.label}, $ok/${urls.length} ảnh, $size).');
      }
    } finally {
      _downloading = false;
    }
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
    _js(
      'window.__blrNoAds=${!_hideAds};'
      'window.__blrClean=$_cleanReader;'
      'window.__blrAutoScroll=${_autoScrolling ? _autoScrollSpeed : 0};',
    );
    _js(readerPageScript);
    _js('window.__blr&&window.__blr.setDim($_dim)');
    _applyTone();
    final pageUrl = _currentUrl;
    if (pageUrl != null) _lockForResume(pageUrl);
    _js('window.__blrTap=$_tapScroll;$_tapScript');
    // Tắt rung khi nhấn giữ để lướt.
    musicChannel.invokeMethod<void>('quiet').catchError((_) {});
  }

  /// Chạm nửa dưới màn hình (không trúng link, nút) thì xuống một đoạn.
  static const _tapScript = 'if(!window.__blrTapOn){window.__blrTapOn=1;'
      'document.addEventListener("click",function(e){'
      'if(!window.__blrTap||e.clientY<innerHeight/2||'
      'e.target.closest("a,button,input,select,textarea,label,video,[onclick],[role=button]"))return;'
      'window.scrollBy({top:innerHeight*0.55,behavior:"smooth"});});}';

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


  Future<void> _smartSave() async {
    final url = _currentUrl;
    final chapter = _pageChapter ?? (url == null ? null : _chapterOf(url));
    if (url == null || chapter == null || _storyImageCount < 3) return;
    final key = '${_activeStory.id}/$chapter/$url';
    if (_smartKey == key) return;
    _smartKey = key;
    Object? raw;
    try {
      raw = await _controller.runJavaScriptReturningResult(
          'window.__blrStoryUrls ? window.__blrStoryUrls() : "[]"');
    } catch (_) {}
    await smartOfflineChapterOpened(ref,
        story: _activeStory, url: url, chapter: chapter, imageUrls: smartParseJsUrlList(raw));
  }

  /// Opens the chapter you last finished. Falls back to sourceUrl when there
  /// is none, or when it no longer matches the progress the story shows
  /// (edited by hand or synced from Notion).
  Future<void> _start(String? sourceUrl) async {
    var url = sourceUrl;
    final forced = widget.startUrl;
    if (forced != null) {
      final host = Uri.tryParse(forced)?.host;
      if (host != null && host.isNotEmpty) _allowedSites.add(_siteOf(host));
      _controller.loadRequest(Uri.parse(forced));
      return;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString('$_resumePrefix${_activeStory.id}');
      final expected = _activeStory.lastReadChapter ?? _activeStory.currentChapter;
      final at = saved == null ? null : _chapterOf(saved);
      // Chap đang đọc dở (kế tiếp chap đã đọc xong) cũng được mở lại.
      if (at != null && expected != null && (at == expected || at == expected + 1)) url = saved;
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
    _pageHeading = null;
    _lastPageTitle = null;
    _storyImageCount = 0;
    _pendingChapter = null;
    _awaitingImages = false;
    _resumeHint = null;
    _adsHidden = 0;
    _atEnd = false;
    if (_barHidden) _setBarHidden(false);
    _lastY = 0;
    _resumeRatio = null;
    final key = _scrollKey(url);
    if (_savedAtOpen?.key != key) {
      _savedAtOpen = (key: key, ratio: _scrollStore.then((m) => m[key]));
    }
    _endApplied = false;
    _scrollRatio = 0;
    _autoScrolling = false;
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
        final sc = (m['story'] as num?)?.toInt();
        if (sc != null) _storyImageCount = sc;
        _smartSave();
        if (n != _adsHidden) setState(() => _adsHidden = n);
      } else if (m['t'] == 'autoscroll') {
        final active = m['active'] as bool? ?? false;
        if (mounted && active != _autoScrolling) {
          setState(() => _autoScrolling = active);
        }
      } else if (m['t'] == 'chapters') {
        _showChapters(m['list'] as List? ?? const []);
      } else if (m['t'] == 'img') {
        _sendImage('${m['src']}', url);
      } else if (m['t'] == 'images' && _awaitingImages) {
        _awaitingImages = false;
        _finishDownload([
          for (final u in (m['urls'] as List? ?? const []))
            if (const ['http', 'https'].contains(Uri.tryParse('$u')?.scheme)) '$u',
        ].take(400).toList());
      }
    } catch (_) {
      // malformed message from a page: ignore
    }
  }

  void _onLinks(Map<String, dynamic> m) {
    final next = _checkLink(m['next'] as String?, forward: true);
    final prev = _checkLink(m['prev'] as String?, forward: false);
    final heading = (m['heading'] as String?)?.trim();
    setState(() {
      _nextUrl = next?.url;
      _nextChap = next?.chapter;
      _prevUrl = prev?.url;
      _prevChap = prev?.chapter;
      if (heading != null && heading.isNotEmpty) _pageHeading = heading;
    });
    if (_pageHeading != null &&
        _currentUrl != null &&
        (_pageChapter == null || _pageConfidence < _autoApplyThreshold)) {
      _evaluateCurrentChapter(_currentUrl!, pageTitle: _lastPageTitle);
    }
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

  final _askedEmotion = <String>{};

  void _onScroll(Map<String, dynamic> m) {
    final y = (m['y'] as num).toDouble();
    final max = (m['max'] as num).toDouble();
    final vh = (m['vh'] as num).toDouble();
    // Lướt xuống thì giấu thanh trên, lướt ngược lên thì hiện lại.
    // Ngưỡng 48 để việc đổi chiều cao trang không làm thanh nhấp nháy.
    final moved = y - _lastY;
    if (moved.abs() >= 48 || y <= 80) {
      // y >= max: trang bị đẩy lùi do vừa vào toàn màn hình, không phải lướt lên.
      final hide = y > 80 && (moved > 0 || y >= max - 4);
      _lastY = y;
      if (hide != _barHidden && mounted) setState(() => _setBarHidden(hide));
    }
    if (max <= vh) return; // shorter than two screens: not a chapter body
    final done = _pageChapter;
    // Gần cuối chap thì hỏi cảm xúc, mỗi chap một lần.
    if (done != null && y >= max - vh * 0.3 && _storyImageCount >= 3) {
      final story = _activeStory.id;
      if (_askedEmotion.add('$story/$done')) {
        EmotionStore.load(story).then((all) {
          if (mounted && !all.containsKey(done)) askEmotion(context, story, done);
        });
      }
    }
    final r = (y / max).clamp(0.0, 1.0).toDouble();
    _scrollRatio = r;
    final saved = _resumeRatio;
    if (saved != null && (r - saved).abs() < 0.05) setState(() => _resumeRatio = null);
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

  /// Có chỗ đọc dở thì khóa kéo ngay, trước khi trang tải xong.
  Future<void> _lockForResume(String url) async {
    final opened = _savedAtOpen;
    if (opened == null || opened.key != _scrollKey(url)) return;
    final ratio = await opened.ratio;
    if (ratio == null || ratio < 0.02 || !mounted || _currentUrl != url) return;
    _js('window.__blr&&window.__blr.lock()');
  }

  Future<void> _restoreScroll(String url) async {
    // Opened from a bookmark: go to the saved spot, not the last position.
    final start = widget.startUrl;
    final forced = widget.startRatio;
    if (!_usedStartRatio && forced != null && start != null && _samePage(url, start)) {
      _usedStartRatio = true;
      _js('window.__blr&&window.__blr.restore($forced)');
      return;
    }
    final opened = _savedAtOpen;
    final ratio = opened != null && opened.key == _scrollKey(url)
        ? await opened.ratio
        : (await _scrollStore)[_scrollKey(url)];
    if (ratio == null || !mounted || _currentUrl != url) return;
    // Lỡ kéo nhanh thì tự cuộn sẽ dừng, còn nút này để quay lại.
    if (ratio > 0.05) setState(() => _resumeRatio = ratio);
    _js('window.__blr&&window.__blr.restore($ratio)');
  }

  NavigationDecision _onNavigationRequest(NavigationRequest request) {
    if (!request.isMainFrame) return NavigationDecision.navigate;
    final uri = Uri.tryParse(request.url);
    if (uri == null) return NavigationDecision.prevent;
    if (uri.scheme == 'about') return NavigationDecision.navigate;
    // intent://, market://, javascript: ... open other apps or run code.
    if (uri.scheme != 'http' && uri.scheme != 'https') return NavigationDecision.prevent;
    if (isAdHost(uri.host)) return NavigationDecision.prevent;
    if (widget.searchMode && !_searchLocked && !_allowedSites.contains(_siteOf(uri.host))) {
      _searchLocked = true;
      _allowedSites
        ..clear()
        ..add(_siteOf(uri.host));
      return NavigationDecision.navigate;
    }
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

    // Opening the tab can't be blocked, but tell the reader right away when
    // today's chapter/time limit is already used up.
    Future(() async {
      try {
        final d = await ref.read(readingServiceProvider).todayDecision(story: _activeStory);
        if (mounted && d.atLimit) setState(() => _toast = d.stopReason);
      } catch (_) {}
    });

    _setReading(true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _seconds++;
      _readSeconds.value = _seconds;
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
            _js('window.__blrNoAds=${!_hideAds};$readerEarlyScript');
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
    _readSeconds.dispose();
    _setReading(false);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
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
    _lastPageTitle = pageTitle;

    // If this URL is already tied to a DIFFERENT story than the one we
    // started on, switch tracking to it — this is the "switched reading
    // tabs" case. Only trusts an exact saved Source URL match (never a
    // fuzzy title guess), so normal browsing/ads never cause a false
    // switch.
    final byUrl = await ref.read(storyRepositoryProvider).findBySourceUrl(url);
    if (byUrl != null && byUrl.id != _activeStory.id) {
      setState(() {
        _activeStory = byUrl;
        SharedPreferences.getInstance().then(_readStoryPrefs);
        _toast = 'Đã chuyển sang theo dõi "${byUrl.title}".';
        _pendingChapter = null;
      });
      ref.read(activeStoryIdProvider.notifier).state = byUrl.id;
    }

    _evaluateCurrentChapter(url, pageTitle: pageTitle, finished: finished);
    if (!mounted) return;
    _injectPage();
    if (finished) _restoreScroll(url);
  }

  void _evaluateCurrentChapter(String url, {String? pageTitle, bool finished = false}) {
    try {
      final resolved = resolveWebViewChapter(
        importer: ref.read(urlImportServiceProvider),
        story: _activeStory,
        url: url,
        pageTitle: pageTitle,
        pageHeading: _pageHeading,
        hasChapterNav: _nextUrl != null || _prevUrl != null,
        storyImageCount: _storyImageCount,
        threshold: _autoApplyThreshold,
      );
      if (!mounted) return;

      final chapter = resolved.chapter;
      final confidence = resolved.confidence;
      final alreadyAt = _activeStory.lastReadChapter ?? _activeStory.currentChapter;
      _pageChapter = chapter;
      _pageConfidence = confidence;

      if (chapter != null && chapter != alreadyAt && confidence >= _autoApplyThreshold) {
        // High confidence — applied by _maybeMarkRead once you reach the end
        // of the chapter, and also synced on exit.
        setState(() => _pendingChapter = null);
      } else if (chapter != null && chapter != alreadyAt) {
        // Low confidence — show it for manual confirm (or auto-save on exit if page nav confirms it).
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
  }

  Future<({Story story, String? message})> _saveStoryChapter({
    required UrlImportResult result,
    required int chapter,
    required String url,
  }) async {
    final targetStatus = _activeStory.status == StoryStatus.completed
        ? StoryStatus.completed
        : StoryStatus.reading;
    final applied = await ref.read(libraryControllerProvider.notifier).applyUrlImport(
          result: result,
          title: _activeStory.title,
          chapter: chapter,
          status: targetStatus,
        );
    // Library, Reading, Home and Notion show lastReadChapter first, so set it too.
    var updated = applied.copyWith(
      lastReadChapter: chapter,
      lastReadAt: DateTime.now(),
    );
    String? message;
    try {
      // Same path as the manual "Đã đọc" button, so history, today's chapter
      // count, streak/stats and the daily limit all see chapters read here.
      // The browser can't stop you reading, so over the limit it only warns.
      final r = await ref.read(readingServiceProvider).confirmChapterRead(
            story: applied,
            chapter: chapter,
            source: 'webview',
            url: url,
            enforceLimit: false,
          );
      updated = r.story ?? updated;
      message = r.message;
    } catch (_) {
      // Counting failed: still keep the reading position.
      await ref.read(libraryControllerProvider.notifier).save(updated);
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('$_resumePrefix${updated.id}', url);
    } catch (_) {}
    return (story: updated, message: message);
  }

  Future<void> _applyChapter(int chapter, {required bool silent}) async {
    final url = _currentUrl;
    if (url == null) return;
    try {
      String? pageTitle = _lastPageTitle;
      try {
        pageTitle = await _controller.getTitle();
      } catch (_) {}
      final resolved = resolveWebViewChapter(
        importer: ref.read(urlImportServiceProvider),
        story: _activeStory,
        url: url,
        pageTitle: pageTitle,
        pageHeading: _pageHeading,
        hasChapterNav: _nextUrl != null || _prevUrl != null,
        storyImageCount: _storyImageCount,
        threshold: _autoApplyThreshold,
      );
      final saved = await _saveStoryChapter(
        result: resolved.result,
        chapter: chapter,
        url: url,
      );
      if (!mounted) return;
      setState(() {
        _activeStory = saved.story;
      SharedPreferences.getInstance().then(_readStoryPrefs);
        _pendingChapter = null;
        _toast = saved.message == null
            ? 'Đã lưu chapter $chapter.'
            : 'Đã lưu chapter $chapter. ${saved.message}';
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
      }
    }
  }

  /// Ensures the outside story state (chapter + resume URL) matches the latest
  /// chapter read inside the WebView whenever the user exits.
  Future<void> _syncChapterOnExit() async {
    _saveTimer?.cancel();
    await _flushScroll();

    String? url = _currentUrl;
    try {
      final liveUrl = await _controller.currentUrl().timeout(const Duration(milliseconds: 400));
      if (liveUrl != null && liveUrl.isNotEmpty && liveUrl != 'about:blank') {
        url = liveUrl;
      }
    } catch (_) {}
    if (url == null || url.isEmpty || url == 'about:blank') return;

    String? pageTitle = _lastPageTitle;
    try {
      final liveTitle = await _controller.getTitle().timeout(const Duration(milliseconds: 400));
      if (liveTitle != null && liveTitle.trim().isNotEmpty) {
        pageTitle = liveTitle;
      }
    } catch (_) {}

    try {
      final resolved = resolveWebViewChapter(
        importer: ref.read(urlImportServiceProvider),
        story: _activeStory,
        url: url,
        pageTitle: pageTitle,
        pageHeading: _pageHeading,
        hasChapterNav: _nextUrl != null || _prevUrl != null,
        storyImageCount: _storyImageCount,
        threshold: _autoApplyThreshold,
      );
      final chapter = resolved.chapter;
      final alreadyAt = _activeStory.lastReadChapter ?? _activeStory.currentChapter;

      // Thoát tab không được lùi tiến độ, cũng không tính chap mới mở mà chưa đọc.
      final finished = chapter != null &&
          (alreadyAt == null || chapter > alreadyAt) &&
          _scrollRatio >= 0.9;
      if (chapter != null && resolved.isReliable && (finished || chapter == alreadyAt)) {
        if (finished || url != _activeStory.sourceUrl) {
          final saved = await _saveStoryChapter(
            result: resolved.result,
            chapter: chapter,
            url: url,
          );
          if (mounted) {
            _activeStory = saved.story;
      SharedPreferences.getInstance().then(_readStoryPrefs);
            ref.read(activeStoryIdProvider.notifier).state = saved.story.id;
          }
        }
      } else if (url != _activeStory.sourceUrl &&
          (_nextUrl != null || _prevUrl != null || _storyImageCount >= 3)) {
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('$_resumePrefix${_activeStory.id}', url);
        } catch (_) {}
      }
    } catch (_) {
      // Never block exiting the WebView if URL parsing fails.
    }
  }

  Future<void> _handleExit() async {
    if (_exiting) return;
    _exiting = true;
    await _syncChapterOnExit();
    if (mounted) Navigator.of(context).pop();
  }

  int _dim = 0; // nền trắng trong ảnh: 0 giữ nguyên, 1 đen
  static const _dimKey = 'bl_dim_white';
  static const _dimLabels = ['Tắt', 'Đen'];

  /// Tải ảnh hộ trang web: canvas của trang không đọc được ảnh từ máy chủ khác.
  Future<void> _sendImage(String src, String referer) async {
    var data = '';
    try {
      final uri = Uri.parse(src);
      if (uri.scheme == 'http' || uri.scheme == 'https') {
        final res = await http.get(uri, headers: {'Referer': referer}).timeout(
            const Duration(seconds: 15));
        if (res.statusCode == 200 && res.bodyBytes.length < 12 << 20) {
          data = base64Encode(res.bodyBytes);
        }
      }
    } catch (_) {
      // Không tải được thì giữ ảnh gốc.
    }
    if (mounted) _js('window.__blr&&window.__blr.gotImage(${jsonEncode(src)},"$data")');
  }

  ReadingTone _tone = ReadingTone.light;

  void _applyTone() => _js("window.__blr&&window.__blr.setTone('${_tone.css}')");

  void _cycleTone() {
    setState(() => _tone = _tone.next);
    _tone.save();
    _applyTone();
  }

  void _cycleDim() {
    setState(() => _dim = (_dim + 1) % 2);
    _saveIntPref(_dimKey, _dim);
    _js('window.__blr&&window.__blr.setDim($_dim)');
  }

  /// Danh sách chap: lấy link thật trên trang; không có thì suy ra từ URL.
  void _showChapters(List<dynamic> raw) {
    final url = _currentUrl;
    if (url == null) return;
    String shape(String u) => (Uri.tryParse(u)?.path ?? u).replaceAll(RegExp(r'\d+'), '');
    final here = _pageChapter;
    final list = <int, String>{
      for (final c in raw)
        if (shape('${c['url']}') == shape(url) &&
            Uri.tryParse('${c['url']}')?.host == Uri.tryParse(url)?.host)
          (c['n'] as num).toInt(): '${c['url']}',
    };
    if (list.length < 3 && here != null) {
      final total = _activeStory.totalChapters ?? 0;
      final last = total > here ? total : here + 30;
      for (var n = 1; n <= last; n++) {
        final u = _urlForChapter(url, here, n);
        if (u != null) list.putIfAbsent(n, () => u);
      }
    }
    if (list.isEmpty) {
      setState(() => _toast = 'Không lấy được danh sách chap của trang này.');
      return;
    }
    final numbers = list.keys.toList()..sort((a, b) => b.compareTo(a));
    final at = here == null ? 0 : numbers.indexOf(here);
    final controller = ScrollController(initialScrollOffset: at > 2 ? (at - 2) * 48.0 : 0);
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => ListView.builder(
        controller: controller,
        itemExtent: 48,
        itemCount: numbers.length,
        itemBuilder: (_, i) {
          final n = numbers[i];
          return ListTile(
            dense: true,
            selected: n == here,
            title: Text('Chap $n'),
            trailing: n == here ? const Icon(Icons.check) : null,
            onTap: () {
              Navigator.pop(ctx);
              _go(list[n]!);
            },
          );
        },
      ),
    );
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
        _NavBubble(
          icon: Icons.format_list_numbered,
          label: 'Danh sách',
          onTap: () => _js('window.__blr&&window.__blr.chapters()'),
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

  Widget _autoScrollBar() {
    final scheme = Theme.of(context).colorScheme;
    const speeds = <(int, String)>[(1, 'Chậm'), (2, 'Vừa'), (3, 'Nhanh')];
    return Center(
      child: Material(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.92),
        shape: const StadiumBorder(),
        elevation: 3,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (s, label) in speeds)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: ChoiceChip(
                    label: Text(label, style: const TextStyle(fontSize: 13)),
                    selected: _autoScrollSpeed == s,
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    onSelected: (_) => _setAutoScrollSpeed(s),
                  ),
                ),
              IconButton(
                tooltip: 'Dừng cuộn',
                icon: const Icon(Icons.stop_circle_outlined, size: 26),
                onPressed: _toggleAutoScroll,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final currentHost = _currentUrl == null
        ? null
        : Uri.tryParse(_currentUrl!)?.host.replaceFirst(RegExp(r'^www\.'), '');
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_handleExit());
      },
      child: Scaffold(
      // Slim bar: more room for the page.
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(_barHidden
            ? (28 - MediaQuery.paddingOf(context).top).clamp(0.0, 28.0).toDouble()
            : 48),
        // Khi giấu vẫn chừa dải màu dưới thanh trạng thái để trang không chui vào đó.
        child: _barHidden
            ? ReaderStrip(seconds: _readSeconds)
            : AppBar(
        toolbarHeight: 48,
        leadingWidth: 44,
        titleSpacing: 0,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _activeStory.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            if (_cleanReader && currentHost != null && currentHost.isNotEmpty)
              Text(
                'Nguồn: $currentHost',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 10, color: scheme.primary),
              ),
          ],
        ),
        actions: [
          // Thời gian đã đọc trong phiên này.
          Center(
            child: ValueListenableBuilder<int>(
              valueListenable: _readSeconds,
              builder: (_, total, _) => Text(
                '${(total ~/ 60).toString().padLeft(2, '0')}:'
                '${(total % 60).toString().padLeft(2, '0')}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: _cleanReader ? 'Thoát chế độ chỉ xem ảnh' : 'Chỉ xem ảnh truyện',
            icon: Icon(
              _cleanReader ? Icons.photo_library : Icons.photo_library_outlined,
              size: 23,
              color: _cleanReader ? scheme.primary : null,
            ),
            onPressed: _toggleCleanReader,
          ),
          IconButton(
            tooltip: _autoScrolling ? 'Dừng tự động cuộn' : 'Tự động cuộn',
            icon: Icon(
              _autoScrolling ? Icons.pause_circle_filled : Icons.swap_vert_circle_outlined,
              size: 23,
              color: _autoScrolling ? scheme.primary : null,
            ),
            onPressed: _toggleAutoScroll,
          ),
          IconButton(
            tooltip: 'Lưu cảnh đang xem',
            icon: Icon(
              Icons.bookmark_add_outlined,
              size: 23,
            ),
            onPressed: _saveBookmark,
          ),
          // Nút ít dùng gom vào menu, có chữ để khỏi phải đoán biểu tượng.
          IconButton(
            tooltip: 'Nhạc',
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.music_note, size: 23),
            onPressed: () => showMusicSheet(context),
          ),
          PopupMenuButton<VoidCallback>(
            tooltip: 'Thêm',
            icon: Badge(
              isLabelVisible: _blocked.isNotEmpty,
              label: Text('${_blocked.length}'),
              child: const Icon(Icons.more_vert, size: 23),
            ),
            onSelected: (action) => action(),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: _cycleTone,
                child: Text('Chế độ đọc: ${_tone.label}'),
              ),
              PopupMenuItem(
                value: _cycleDim,
                child: Text('Nền trắng trong ảnh: ${_dimLabels[_dim]}'),
              ),
              CheckedPopupMenuItem(
                checked: _tapScroll,
                value: () {
                  setState(() => _tapScroll = !_tapScroll);
                  _saveBoolPref(_tapScrollKey, _tapScroll);
                  _js('window.__blrTap=$_tapScroll');
                },
                child: const Text('Chạm nửa dưới để cuộn'),
              ),
              PopupMenuItem(
                value: () => _downloadChapter(),
                child: const Text('Tải chap để đọc ngoại tuyến'),
              ),
              PopupMenuItem(
                value: () => _showBlocked(),
                child: Text('Quảng cáo & trang bị chặn (${_blocked.length})'),
              ),
              PopupMenuItem(
                enabled: _currentUrl != null,
                value: () => launchUrl(Uri.parse(_currentUrl!),
                    mode: LaunchMode.externalApplication),
                child: const Text('Mở bằng Chrome'),
              ),
            ],
          ),
        ],
      ),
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
                if (_resumeRatio != null)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: FilledButton.tonalIcon(
                      onPressed: () {
                        _js('window.__blr&&window.__blr.resume($_resumeRatio)');
                        setState(() => _resumeRatio = null);
                      },
                      icon: const Icon(Icons.history),
                      label: Text('Về chỗ đọc dở ${(_resumeRatio! * 100).round()}%'),
                    ),
                  ),
                if (_autoScrolling)
                  Positioned(left: 12, right: 12, bottom: 52, child: _autoScrollBar()),
                Positioned(left: 12, right: 12, bottom: 12, child: _navBubbles()),
              ],
            ),
          ),
        ],
      ),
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
      Icon(icon, size: 16, color: fg),
      Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg)),
    ];
    return Material(
      color: highlighted
          ? scheme.primary.withValues(alpha: 0.85)
          : scheme.surfaceContainerHighest.withValues(alpha: 0.6),
      shape: StadiumBorder(side: BorderSide(color: Colors.white.withValues(alpha: 0.25))),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: iconAfter ? parts.reversed.toList() : parts,
          ),
        ),
      ),
    );
  }
}