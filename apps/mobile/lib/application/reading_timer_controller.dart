import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/di/providers.dart';

class ReadingTimerState {
  const ReadingTimerState({this.seconds = 0, this.running = false});

  final int seconds;
  final bool running;
}

/// The one reading clock for the whole app. The Reading screen and the
/// floating bubble both read from it, so they can never disagree.
///
/// Elapsed time is computed from real timestamps (accumulated seconds plus
/// "now minus the moment it last started"), not by adding 1 on every tick.
/// That means a delayed tick — which happens when the app is in the
/// background while you read in Chrome — never loses time: the next tick
/// simply catches up to the true value.
class ReadingTimerController extends Notifier<ReadingTimerState> {
  Timer? _ticker;
  int _accumulated = 0;
  DateTime? _since;
  int _creditedMinutes = 0;
  int _lastNotifiedAt = -1000;

  @override
  ReadingTimerState build() {
    ref.onDispose(() => _ticker?.cancel());
    return const ReadingTimerState();
  }

  int _computeSeconds() {
    final since = _since;
    if (since == null) return _accumulated;
    return _accumulated + DateTime.now().difference(since).inSeconds;
  }

  Future<bool> start() async {
    if (_since != null) return true;
    final decision = await ref.read(readingServiceProvider).todayDecision();
    if (!decision.timeAllowed) {
      state = ReadingTimerState(seconds: _computeSeconds(), running: false);
      return false;
    }
    _since = DateTime.now();
    ref.read(readingNotificationServiceProvider).init();
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
    state = ReadingTimerState(seconds: _computeSeconds(), running: true);
    return true;
  }

  void pause() {
    if (_since == null) return;
    _accumulated = _computeSeconds();
    _since = null;
    _ticker?.cancel();
    _ticker = null;
    ref.read(readingNotificationServiceProvider).cancel();
    state = ReadingTimerState(seconds: _accumulated, running: false);
  }

  Future<void> toggle() async {
    if (state.running) {
      pause();
    } else {
      await start();
    }
  }

  /// Back to 00:00. Keeps running if it was running.
  void reset() {
    _accumulated = 0;
    _creditedMinutes = 0;
    _lastNotifiedAt = -1000;
    if (_since != null) _since = DateTime.now();
    state = ReadingTimerState(seconds: 0, running: state.running);
  }

  void _onTick() {
    final s = _computeSeconds();

    // Credit every whole minute that has passed since the last credit, so a
    // late tick can't swallow minutes from today's reading statistics.
    final minutes = s ~/ 60;
    while (_creditedMinutes < minutes) {
      _creditedMinutes++;
      // Tab trình duyệt trong app đang tự đếm thì không cộng lần nữa.
      if (!ref.read(inAppBrowserActiveProvider)) {
        unawaited(ref.read(readingServiceProvider).addMinutes(1));
      }
    }
    unawaited(_stopIfTimeLimitReached());

    if (s - _lastNotifiedAt >= 30) {
      _lastNotifiedAt = s;
      _updateNotification(s);
    }

    state = ReadingTimerState(seconds: s, running: true);
  }

  Future<void> _stopIfTimeLimitReached() async {
    final decision = await ref.read(readingServiceProvider).todayDecision();
    if (decision.timeAllowed) return;
    pause();
  }

  void _updateNotification(int seconds) {
    final story = ref.read(currentStoryProvider);
    if (story == null) return;
    final mm = (seconds ~/ 60).toString().padLeft(2, '0');
    final ss = (seconds % 60).toString().padLeft(2, '0');
    ref.read(readingNotificationServiceProvider).showOngoing(
          title: 'Đang đọc: ${story.title}',
          body: 'Đã đọc $mm:$ss · Chạm để quay lại app',
        );
  }
}

final readingTimerProvider =
    NotifierProvider<ReadingTimerController, ReadingTimerState>(ReadingTimerController.new);