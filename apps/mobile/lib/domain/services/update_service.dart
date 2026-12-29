import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lite.dart';

/// A newer release published on GitHub.
class UpdateInfo {
  const UpdateInfo({
    required this.version,
    required this.notes,
    required this.pageUrl,
    this.apkUrl,
  });

  final String version;
  final String notes;

  /// The release page on GitHub.
  final String pageUrl;

  /// Direct download of the .apk attached to the release, if there is one.
  final String? apkUrl;

  String get downloadUrl => apkUrl ?? pageUrl;
}

/// Looks for a newer version in the GitHub Releases of the app's repository.
/// Publish one by pushing a tag like `v1.2.0` (see .github/workflows/release.yml).
class UpdateService {
  UpdateService({http.Client? client}) : _client = client ?? http.Client();

  static const repo = 'Supertime1236/Readscape';
  static const _lastCheckKey = 'bl_update_last_check';
  static const _skippedKey = 'bl_update_skipped';
  static const _autoCheckEvery = Duration(hours: 12);

  final http.Client _client;

  /// The newer release, or null when you are up to date or nothing is published
  /// yet. Throws when GitHub can't be reached.
  Future<UpdateInfo?> latestIfNewer() async {
    final res = await _client
        .get(
          Uri.https('api.github.com', '/repos/$repo/releases/latest'),
          headers: {'Accept': 'application/vnd.github+json'},
        )
        .timeout(const Duration(seconds: 15));
    if (res.statusCode == 404) return null; // no release yet
    if (res.statusCode != 200) throw Exception('GitHub trả về mã ${res.statusCode}');
    final json = jsonDecode(res.body) as Map<String, dynamic>;
    final tag = (json['tag_name'] as String?) ?? '';
    final current = (await PackageInfo.fromPlatform()).version;
    if (!isNewer(tag, current)) return null;

    String? apk;
    for (final a in (json['assets'] as List?) ?? const []) {
      final name = ((a as Map<String, dynamic>)['name'] as String?) ?? '';
      final lower = name.toLowerCase();
      if (lower.endsWith('.apk') && lower.contains('lite') == kLite) {
        apk = a['browser_download_url'] as String?;
        break;
      }
    }
    return UpdateInfo(
      version: tag.replaceFirst(RegExp(r'^[vV]'), ''),
      notes: ((json['body'] as String?) ?? '').trim(),
      pageUrl: (json['html_url'] as String?) ?? 'https://github.com/$repo/releases',
      apkUrl: apk,
    );
  }

  /// For app start: at most once every 12 hours, never for a version you chose
  /// to skip, and silent when offline.
  Future<UpdateInfo?> checkOnStartup() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final last = prefs.getInt(_lastCheckKey);
      final now = DateTime.now().millisecondsSinceEpoch;
      if (last != null && now - last < _autoCheckEvery.inMilliseconds) return null;
      await prefs.setInt(_lastCheckKey, now);
      final info = await latestIfNewer();
      if (info == null || prefs.getString(_skippedKey) == info.version) return null;
      return info;
    } catch (_) {
      return null;
    }
  }

  Future<void> skip(String version) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_skippedKey, version);
  }

  /// "1.10.0" > "1.9.2"; ignores a leading "v" and anything after "+" or "-".
  static bool isNewer(String remote, String local) {
    List<int> parts(String v) => RegExp(r'\d+')
        .allMatches(v.split(RegExp(r'[+\-]')).first)
        .map((m) => int.parse(m.group(0)!))
        .toList();
    final a = parts(remote);
    final b = parts(local);
    final n = a.length > b.length ? a.length : b.length;
    for (var i = 0; i < n; i++) {
      final x = i < a.length ? a[i] : 0;
      final y = i < b.length ? b[i] : 0;
      if (x != y) return x > y;
    }
    return false;
  }
}