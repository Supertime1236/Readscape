import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/enums.dart';
import '../models/story.dart';
import 'reading_notification_service.dart';

/// Hỏi MangaDex xem truyện đang đọc có chap mới không, có thì báo.
/// Chạy khi mở app hoặc quay lại app, cách nhau ít nhất 6 tiếng.
class NewChapterChecker {
  static const _lastRun = 'bl_new_chapter_run';
  static bool _busy = false;

  static String _key(String text) =>
      text.toLowerCase().replaceAll(RegExp(r'[\s\p{P}\p{S}]', unicode: true), '');

  static Future<List<dynamic>> _get(String path, Map<String, dynamic> query) async {
    final res = await http.get(
      Uri.https('api.mangadex.org', path, query),
      headers: {'User-Agent': 'Readscape/1.0'},
    ).timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) return const [];
    return (jsonDecode(utf8.decode(res.bodyBytes))['data'] as List?) ?? const [];
  }

  /// Số chap mới nhất (Anh/Việt) của truyện trùng tên chính xác, null nếu không có.
  static Future<int?> _latest(String title) async {
    final wanted = _key(title);
    final found = await _get('/manga', {'title': title, 'limit': '5'});
    for (final m in found) {
      final a = m['attributes'] as Map<String, dynamic>;
      final names = [
        ...(a['title'] as Map).values,
        for (final alt in (a['altTitles'] as List? ?? const [])) ...(alt as Map).values,
      ];
      if (!names.any((n) => _key('$n') == wanted)) continue;
      final feed = await _get('/manga/${m['id']}/feed', {
        'limit': '1',
        'order[chapter]': 'desc',
        'translatedLanguage[]': ['en', 'vi'],
      });
      if (feed.isEmpty) return null;
      return double.tryParse('${feed.first['attributes']['chapter']}')?.floor();
    }
    return null;
  }

  static Future<void> check(List<Story> stories, ReadingNotificationService notify) async {
    final reading = stories.where((s) => s.status == StoryStatus.reading).take(20).toList();
    if (_busy || reading.isEmpty) return;
    _busy = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now().millisecondsSinceEpoch;
      if (now - (prefs.getInt(_lastRun) ?? 0) < const Duration(hours: 6).inMilliseconds) return;
      for (final story in reading) {
        try {
          final latest = await _latest(story.title);
          if (latest == null) continue;
          final key = 'bl_latest_${story.id}';
          final known = prefs.getInt(key);
          final read = story.lastReadChapter ?? story.currentChapter;
          // Chỉ báo mỗi chap một lần, và chỉ khi bạn chưa đọc tới.
          if (latest > (known ?? read ?? latest) && latest > (read ?? 0)) {
            await notify.showNewChapter(
              id: story.id.hashCode & 0x7fffffff,
              title: story.title,
              body: 'Đã có chap $latest (MangaDex)',
            );
          }
          await prefs.setInt(key, latest);
          await prefs.setInt(_lastRun, now);
        } catch (_) {
          // Mất mạng hoặc một truyện lỗi: thử tiếp truyện khác.
        }
      }
    } finally {
      _busy = false;
    }
  }
}