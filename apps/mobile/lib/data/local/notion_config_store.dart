import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/notion/notion_models.dart';

class NotionConfigStore {
  static const _key = 'notion_config_v1';

  Future<NotionConfig> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return const NotionConfig();
    try {
      return NotionConfig.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const NotionConfig();
    }
  }

  Future<void> save(NotionConfig config) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(config.toJson()));
  }
}
