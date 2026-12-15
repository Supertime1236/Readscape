import 'dart:io';

import 'package:flutter/services.dart';

/// What the floating bubble should currently display.
class BubbleState {
  const BubbleState({
    required this.title,
    required this.chapter,
    required this.status,
    required this.elapsedSeconds,
    required this.running,
  });

  final String title;
  final int chapter;
  final String status;
  final int elapsedSeconds;
  final bool running;

  /// Used to avoid re-sending identical state to the native side.
  String get key => '$title|$chapter|$status|$running';

  Map<String, Object> toMap() => {
        'title': title,
        'chapter': chapter,
        'status': status,
        'elapsedSeconds': elapsedSeconds,
        'running': running,
      };
}

/// Bridge to the native floating bubble (QuickReadOverlayService.kt).
///
/// The bubble ticks its own clock natively from the `elapsedSeconds` +
/// `running` we send, so Dart only needs to push when something actually
/// changes (story, chapter, status, start/pause) — not every second.
class SystemOverlayController {
  static const MethodChannel _channel = MethodChannel('bl_reading_manager/overlay');

  /// Bubble's +1 / -1 chapter buttons.
  static void Function(int delta)? onChapterDelta;

  /// Bubble's play/pause button.
  static void Function()? onToggleTimer;

  /// Bubble was closed from the bubble itself (its X button) or by the
  /// system, so the app's toggle should flip back to "off".
  static void Function()? onClosed;

  static void init() {
    if (!Platform.isAndroid) return;
    _channel.setMethodCallHandler(_handleMethodCall);
  }

  /// Shows the bubble, or updates it in place if it's already showing.
  static Future<void> show(BubbleState state) async {
    if (!Platform.isAndroid) return;
    await _channel.invokeMethod('showOverlay', state.toMap());
  }

  static Future<void> hide() async {
    if (!Platform.isAndroid) return;
    await _channel.invokeMethod('hideOverlay');
  }

  static Future<bool> isShowing() async {
    if (!Platform.isAndroid) return false;
    return await _channel.invokeMethod<bool>('isShowing') ?? false;
  }

  static Future<bool> requestPermission() async {
    if (!Platform.isAndroid) return true;
    return await _channel.invokeMethod<bool>('requestPermission') ?? false;
  }

  static Future<bool> hasPermission() async {
    if (!Platform.isAndroid) return true;
    return await _channel.invokeMethod<bool>('hasPermission') ?? false;
  }

  static Future<dynamic> _handleMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'quickAction':
        final args = (call.arguments as Map?) ?? const {};
        final type = args['type'] as String?;
        if (type == 'toggleTimer') {
          onToggleTimer?.call();
        } else {
          // 'chapter' (and the older payload that only had `delta`).
          final delta = (args['delta'] as num?)?.toInt() ?? 0;
          if (delta != 0) onChapterDelta?.call(delta);
        }
        return null;
      case 'overlayClosed':
        onClosed?.call();
        return null;
      default:
        return null;
    }
  }
}