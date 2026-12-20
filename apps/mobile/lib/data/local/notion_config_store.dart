import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/notion/notion_models.dart';

/// Lưu cấu hình Notion. Token được lưu trong bộ nhớ an toàn của máy
/// (Android Keystore), phần còn lại vẫn nằm trong SharedPreferences.
class NotionConfigStore {
  NotionConfigStore({FlutterSecureStorage? secure})
      : _secure = secure ?? const FlutterSecureStorage();

  static const _key = 'notion_config_v1';
  static const _tokenKey = 'notion_token_v1';
  static const _pendingStateKey = 'notion_oauth_pending_state';

  final FlutterSecureStorage _secure;

  Future<String?> _readToken() async {
    try {
      final t = await _secure.read(key: _tokenKey);
      return (t == null || t.isEmpty) ? null : t;
    } catch (_) {
      // Keystore hỏng (vd. sau khi khôi phục máy): coi như chưa đăng nhập.
      return null;
    }
  }

  Future<bool> _writeToken(String token) async {
    try {
      await _secure.write(key: _tokenKey, value: token);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _deleteToken() async {
    try {
      await _secure.delete(key: _tokenKey);
    } catch (_) {}
  }

  Future<NotionConfig> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);

    Map<String, dynamic>? json;
    if (raw != null) {
      try {
        json = jsonDecode(raw) as Map<String, dynamic>;
      } catch (_) {
        json = null;
      }
    }

    var token = await _readToken();

    // Chuyển token cũ (đang nằm dạng chữ thường trong SharedPreferences,
    // và bị đưa vào sao lưu Google) sang bộ nhớ an toàn.
    final legacy = json?['token'] as String?;
    if (legacy != null && legacy.isNotEmpty) {
      token ??= legacy;
      if (await _writeToken(token)) {
        json!.remove('token');
        await prefs.setString(_key, jsonEncode(json));
      }
    }

    final base = json == null ? const NotionConfig() : NotionConfig.fromJson(json);
    return token == null ? base : base.copyWith(token: token);
  }

  Future<void> save(NotionConfig config) async {
    final prefs = await SharedPreferences.getInstance();
    final json = config.toJson()..remove('token');
    await prefs.setString(_key, jsonEncode(json));

    final token = config.token;
    if (token == null || token.isEmpty) {
      await _deleteToken();
    } else {
      await _writeToken(token);
    }
  }

  /// `state` ngẫu nhiên của lần đăng nhập đang chờ, để chống giả mạo callback.
  Future<void> savePendingAuthState(String state) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pendingStateKey, state);
  }

  Future<String?> takePendingAuthState() async {
    final prefs = await SharedPreferences.getInstance();
    final state = prefs.getString(_pendingStateKey);
    await prefs.remove(_pendingStateKey);
    return state;
  }
}