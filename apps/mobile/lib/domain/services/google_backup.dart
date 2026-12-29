import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../repositories/repositories.dart';

/// Dán "Web client ID" lấy từ Google Cloud Console vào đây (không phải mật khẩu).
const googleServerClientId = '413030865895-9l7r8cera07foe08bj242og3jnthht11.apps.googleusercontent.com';

/// Sao lưu toàn bộ dữ liệu vào thư mục ẩn của app trong Google Drive người dùng.
class GoogleBackup {
  static const _scopes = ['https://www.googleapis.com/auth/drive.appdata'];
  static const _name = 'readscape_backup.json';
  static const _files = 'https://www.googleapis.com/drive/v3/files';
  static Future<void>? _ready;
  static bool _uploading = false;

  static Future<void> _init() => _ready ??=
      GoogleSignIn.instance.initialize(serverClientId: googleServerClientId);

  // Nằm ngoài vùng Android tự sao lưu: cài lại app thì phải đăng nhập lại,
  // nên máy trống không thể ghi đè bản trên Drive.
  static Future<File> _account() async =>
      File('${(await getApplicationSupportDirectory()).path}/google_account');

  /// Link ảnh đại diện Google, null nếu là khách.
  static final avatar = ValueNotifier<String?>(null);

  static Future<File> _photo() async =>
      File('${(await getApplicationSupportDirectory()).path}/google_photo');

  static Future<void> _setAvatar(String? url) async {
    if (url == null) return;
    await (await _photo()).writeAsString(url);
    avatar.value = url;
  }

  /// Đọc ảnh đã lưu; người đăng nhập từ trước thì hỏi Drive, không hiện hộp thoại.
  static Future<void> loadAvatar() async {
    try {
      final file = await _photo();
      if (await file.exists()) {
        avatar.value = await file.readAsString();
        return;
      }
      if (await email() == null) return;
      await _init();
      final auth = await GoogleSignIn.instance.authorizationClient
          .authorizationForScopes(_scopes);
      if (auth == null) return;
      final res = await http.get(
        Uri.parse('https://www.googleapis.com/drive/v3/about?fields=user(photoLink)'),
        headers: _auth(auth.accessToken),
      );
      _check(res);
      await _setAvatar((jsonDecode(res.body) as Map)['user']?['photoLink'] as String?);
    } catch (_) {
      // Chưa lấy được ảnh thì giữ icon mặc định.
    }
  }

  /// Email đang đăng nhập, null nếu là khách.
  static Future<String?> email() async {
    final file = await _account();
    return await file.exists() ? file.readAsString() : null;
  }

  /// Đăng nhập, gộp bản đã lưu trên Drive vào máy, rồi lưu lại lên Drive.
  static Future<void> connect(ExportRepository repo) async {
    await _init();
    final user = await GoogleSignIn.instance.authenticate(scopeHint: _scopes);
    final token =
        (await user.authorizationClient.authorizeScopes(_scopes)).accessToken;
    final id = await _findId(token);
    if (id != null) {
      final res = await http.get(Uri.parse('$_files/$id?alt=media'), headers: _auth(token));
      _check(res);
      if (res.bodyBytes.isNotEmpty) {
        await repo.importLibraryJson(utf8.decode(res.bodyBytes));
      }
    }
    // Chỉ ghi sau khi khôi phục thành công.
    await (await _account()).writeAsString(user.email);
    await _setAvatar(user.photoUrl);
    await _write(token, await repo.exportLibraryJson(), id);
  }

  /// Lưu lên Drive mà không hiện hộp thoại. Trả về true nếu đã lưu.
  static Future<bool> upload(ExportRepository repo) async {
    if (_uploading || await email() == null) return false;
    _uploading = true;
    try {
      await _init();
      final auth = await GoogleSignIn.instance.authorizationClient
          .authorizationForScopes(_scopes);
      if (auth == null) return false;
      final json = await repo.exportLibraryJson();
      // Thư viện trống thì không ghi đè bản đã lưu.
      if (((jsonDecode(json) as Map)['stories'] as List).isEmpty) return false;
      await _write(auth.accessToken, json, await _findId(auth.accessToken));
      return true;
    } finally {
      _uploading = false;
    }
  }

  static Future<void> disconnect() async {
    final photo = await _photo();
    if (await photo.exists()) await photo.delete();
    avatar.value = null;
    final file = await _account();
    if (await file.exists()) await file.delete();
    await _init();
    await GoogleSignIn.instance.signOut();
  }

  static Map<String, String> _auth(String token) => {'Authorization': 'Bearer $token'};

  static void _check(http.Response res) {
    if (res.statusCode >= 300) {
      throw Exception('Google Drive lỗi ${res.statusCode}: ${res.body}');
    }
  }

  static Future<String?> _findId(String token) async {
    final res = await http.get(
      Uri.parse(_files).replace(queryParameters: {
        'spaces': 'appDataFolder',
        'q': "name = '$_name'",
        'fields': 'files(id)',
        'orderBy': 'modifiedTime desc',
      }),
      headers: _auth(token),
    );
    _check(res);
    final files = (jsonDecode(res.body) as Map)['files'] as List;
    return files.isEmpty ? null : (files.first as Map)['id'] as String;
  }

  static Future<void> _write(String token, String json, String? id) async {
    if (id == null) {
      final res = await http.post(
        Uri.parse(_files),
        headers: {..._auth(token), 'Content-Type': 'application/json'},
        body: jsonEncode({'name': _name, 'parents': ['appDataFolder']}),
      );
      _check(res);
      id = (jsonDecode(res.body) as Map)['id'] as String;
    }
    _check(await http.patch(
      Uri.parse('https://www.googleapis.com/upload/drive/v3/files/$id?uploadType=media'),
      headers: {..._auth(token), 'Content-Type': 'application/json'},
      body: utf8.encode(json),
    ));
  }
}