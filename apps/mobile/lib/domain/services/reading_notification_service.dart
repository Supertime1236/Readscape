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

  Future<void> cancel() async {
    await _plugin.cancel(_notificationId);
  }
}
