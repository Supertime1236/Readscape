import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// What a story's synced fields looked like right after the last successful
/// sync with Notion. Comparing both sides to this snapshot is how the sync
/// knows *which side changed* (instead of guessing from timestamps alone).
class NotionSyncBase {
  const NotionSyncBase({this.chapter, this.status, this.url});

  final int? chapter;
  final String? status;
  final String? url;

  Map<String, Object?> toJson() => {'c': chapter, 's': status, 'u': url};

  static NotionSyncBase fromJson(Map<String, dynamic> json) => NotionSyncBase(
        chapter: (json['c'] as num?)?.toInt(),
        status: json['s'] as String?,
        url: json['u'] as String?,
      );
}

class NotionSyncBaseStore {
  static const _key = 'notion_sync_base_v1';

  Future<Map<String, NotionSyncBase>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return {
        for (final e in decoded.entries)
          if (e.value is Map<String, dynamic>)
            e.key: NotionSyncBase.fromJson(e.value as Map<String, dynamic>),
      };
    } catch (_) {
      return {};
    }
  }

  Future<void> save(Map<String, NotionSyncBase> all) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode({for (final e in all.entries) e.key: e.value.toJson()}),
    );
  }
}