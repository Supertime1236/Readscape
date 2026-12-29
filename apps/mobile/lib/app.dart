import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import 'application/notion_sync_controller.dart';
import 'presentation/incoming/incoming_url.dart';
import 'presentation/library/add_story_sheet.dart';
import 'application/smart_offline/smart_offline_providers.dart';
import 'presentation/splash_gate.dart';
import 'presentation/notion/notion_sync_screen.dart';
import 'presentation/shell.dart';
import 'presentation/theme.dart';
import 'lite.dart';
import 'application/app_palette.dart';
import 'presentation/lite/lite_home.dart';
import 'presentation/welcome_gate.dart';

class BlReaderApp extends ConsumerStatefulWidget {
  const BlReaderApp({super.key});

  @override
  ConsumerState<BlReaderApp> createState() => _BlReaderAppState();
}

class _BlReaderAppState extends ConsumerState<BlReaderApp> {
  final _nav = GlobalKey<NavigatorState>();
  StreamSubscription<Uri>? _links;
  StreamSubscription<List<SharedMediaFile>>? _shares;

  @override
  void initState() {
    super.initState();
    _listenIncoming();
    // Smart Offline: lên lịch tải/dọn dẹp trong lúc app mở.
    ref.read(smartSchedulerProvider).start();
  }

  Future<void> _listenIncoming() async {
    final appLinks = AppLinks();
    try {
      final initial = await appLinks.getInitialLink();
      if (initial != null) _handleUri(initial);
    } catch (_) {}
    _links = appLinks.uriLinkStream.listen(_handleUri);

    try {
      final shared = await ReceiveSharingIntent.instance.getInitialMedia();
      _handleShared(shared);
      _shares = ReceiveSharingIntent.instance.getMediaStream().listen(_handleShared);
    } catch (_) {
      // Plugin may be unavailable on web.
    }
  }

  void _handleShared(List<SharedMediaFile> files) {
    for (final file in files) {
      final incoming = parseIncomingPayload(file.path) ??
          parseIncomingPayload(file.message ?? '') ??
          parseIncomingPayload(file.toString());
      if (incoming != null) {
        _openIncoming(incoming);
        break;
      }
    }
  }

  void _handleUri(Uri uri) {
    // Notion đăng nhập xong sẽ gọi về blreader://notion-auth?code=...&state=...
    if (uri.scheme == 'blreader' && uri.host == 'notion-auth') {
      _handleNotionAuth(uri);
      return;
    }
    final incoming = parseIncomingPayload(uri.toString());
    if (incoming != null) _openIncoming(incoming);
  }

  void _handleNotionAuth(Uri uri) {
    ref.read(notionSyncControllerProvider.notifier).handleAuthCallback(uri);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _nav.currentContext;
      if (ctx == null || NotionSyncScreen.visible || WelcomeGate.active) return;
      Navigator.of(ctx).push(
        MaterialPageRoute<void>(builder: (_) => const NotionSyncScreen()),
      );
    });
  }

  void _openIncoming(IncomingUrl incoming) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _nav.currentContext;
      if (ctx == null) return;
      openAddStoryFromIncoming(ctx, incoming);
    });
  }

  @override
  void dispose() {
    _links?.cancel();
    _shares?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ref.watch(paletteProvider);
    return MaterialApp(
      // AMOLED chỉ có nền đen.
      themeMode: palette == AppPalette.amoled ? ThemeMode.dark : ThemeMode.system,
      navigatorKey: _nav,
      title: 'Readscape',
      debugShowCheckedModeBanner: false,
      // Bản nhẹ dùng theme mặc định, không splash, không màn chào.
      theme: kLite
          ? ThemeData(colorSchemeSeed: Colors.indigo)
          : buildAppTheme(brightness: Brightness.light, palette: palette),
      darkTheme: kLite
          ? ThemeData(colorSchemeSeed: Colors.indigo, brightness: Brightness.dark)
          : buildAppTheme(brightness: Brightness.dark, palette: palette),
      home: kLite ? const LiteHome() : const SplashGate(child: WelcomeGate(child: AppShell())),
    );
  }
}