import 'package:shared_preferences/shared_preferences.dart';

class CoverCacheStore {
  static const _prefix = 'cover_url:';

  /// Returns null if never looked up, '' if looked up but nothing found,
  /// or the resolved URL.
  Future<String?> get(String storyId) async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString('$_prefix$storyId');
    if (value == null || (value.isNotEmpty && !value.startsWith('none:'))) return value;
    // "Không có ảnh" chỉ nhớ 7 ngày; bản ghi rỗng kiểu cũ được tìm lại.
    final at = int.tryParse(value.replaceFirst('none:', ''));
    if (at == null) return null;
    final age = DateTime.now().millisecondsSinceEpoch - at;
    return age < const Duration(days: 7).inMilliseconds ? '' : null;
  }

  Future<void> set(String storyId, String urlOrEmpty) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      '$_prefix$storyId',
      urlOrEmpty.isEmpty ? 'none:${DateTime.now().millisecondsSinceEpoch}' : urlOrEmpty,
    );
  }

  Future<void> clear(String storyId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_prefix$storyId');
  }
}