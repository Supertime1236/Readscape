import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Shows a persistent, low-priority Android notification with the current
/// reading timer while a story's [StoryStatus.reading] session is active,
/// so you can see elapsed time without switching back from Chrome — a
/// safer, App-Store-friendly alternative to a true floating overlay bubble
/// (which would need the sensitive "draw over other apps" permission).
class ReadingNotificationService {
  ReadingNotificationService(this._plugin);

  final FlutterLocalNotificationsPlugin _plugin;

  static const _channelId = 'reading_now';
  static const _channelName = 'Đang đọc';
  static const _notificationId = 1001;

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(const InitializationSettings(android: androidInit));

    const channel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: 'Hiện thời gian đọc khi bạn đang đọc truyện, kể cả khi mở app khác.',
      importance: Importance.low,
      showBadge: false,
    );
    final androidPlugin =
        _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(channel);
    await androidPlugin?.requestNotificationsPermission();
  }

  /// Ensures notification channel is ready and prompts for Android 13+
  /// notification permission if not already granted.
  Future<bool> requestPermission() async {
    try {
      await init();
      final androidPlugin =
          _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      final granted = await androidPlugin?.requestNotificationsPermission();
      return granted ?? true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> areNotificationsEnabled() async {
    try {
      final androidPlugin =
          _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      return await androidPlugin?.areNotificationsEnabled() ?? true;
    } catch (_) {
      return false;
    }
  }

  Future<void> showOngoing({required String title, required String body}) async {
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      ongoing: true,
      autoCancel: false,
      onlyAlertOnce: true,
      showWhen: false,
      importance: Importance.low,
      priority: Priority.low,
      icon: '@mipmap/ic_launcher',
    );
    await _plugin.show(
      _notificationId,
      title,
      body,
      const NotificationDetails(android: androidDetails),
    );
  }

  Future<void> showNewChapter({
    required int id,
    required String title,
    required String body,
  }) async {
    await init();
    await _plugin.show(
      id,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails('new_chapter', 'Chap mới', icon: '@mipmap/ic_launcher'),
      ),
    );
  }

  Future<void> cancel() async {
    await _plugin.cancel(_notificationId);
  }
}