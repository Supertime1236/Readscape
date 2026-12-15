import 'package:shared_preferences/shared_preferences.dart';

class CoverCacheStore {
  static const _prefix = 'cover_url:';

  /// Returns null if never looked up, '' if looked up but nothing found,
  /// or the resolved URL.
  Future<String?> get(String storyId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('$_prefix$storyId');
  }

  Future<void> set(String storyId, String urlOrEmpty) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_prefix$storyId', urlOrEmpty);
  }

  Future<void> clear(String storyId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_prefix$storyId');
  }
}
