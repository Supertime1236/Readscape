import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/smart_offline/image_policy.dart';
import '../../domain/smart_offline/smart_offline_engine.dart';

/// Cài đặt Smart Offline, lưu trong SharedPreferences (không cần đổi cấu trúc cơ sở dữ liệu).
class SmartOfflineSettingsController extends Notifier<SmartSettings> {
  static const _kEnabled = 'smart_enabled';
  static const _kPreload = 'smart_preload';
  static const _kAuto = 'smart_auto_followed';
  static const _kWifi = 'smart_wifi_only';
  static const _kMode = 'smart_image_mode';
  static const _kLimit = 'smart_limit_mb';

  @override
  SmartSettings build() {
    Future.microtask(_load);
    return const SmartSettings();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    state = SmartSettings(
      enabled: p.getBool(_kEnabled) ?? true,
      preloadCount: (p.getInt(_kPreload) ?? 3).clamp(0, 10),
      autoFollowed: p.getBool(_kAuto) ?? true,
      wifiOnly: p.getBool(_kWifi) ?? true,
      mode: ImageMode.values.where((m) => m.name == p.getString(_kMode)).firstOrNull ?? ImageMode.saveStorage,
      limitBytes: (p.getInt(_kLimit) ?? 1024).clamp(100, 100000) * 1024 * 1024,
    );
  }

  Future<void> _write(SmartSettings s) async {
    state = s;
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kEnabled, s.enabled);
    await p.setInt(_kPreload, s.preloadCount);
    await p.setBool(_kAuto, s.autoFollowed);
    await p.setBool(_kWifi, s.wifiOnly);
    await p.setString(_kMode, s.mode.name);
    await p.setInt(_kLimit, s.limitBytes ~/ (1024 * 1024));
  }

  SmartSettings _copy({bool? enabled, int? preload, bool? auto, bool? wifi, ImageMode? mode, int? limitMb}) => SmartSettings(
        enabled: enabled ?? state.enabled,
        preloadCount: preload ?? state.preloadCount,
        autoFollowed: auto ?? state.autoFollowed,
        wifiOnly: wifi ?? state.wifiOnly,
        mode: mode ?? state.mode,
        limitBytes: limitMb != null ? limitMb * 1024 * 1024 : state.limitBytes,
      );

  Future<void> setEnabled(bool v) => _write(_copy(enabled: v));
  Future<void> setPreload(int v) => _write(_copy(preload: v.clamp(0, 10)));
  Future<void> setAutoFollowed(bool v) => _write(_copy(auto: v));
  Future<void> setWifiOnly(bool v) => _write(_copy(wifi: v));
  Future<void> setMode(ImageMode v) => _write(_copy(mode: v));
  Future<void> setLimitMb(int mb) => _write(_copy(limitMb: mb.clamp(100, 100000)));
}

final smartOfflineSettingsProvider =
    NotifierProvider<SmartOfflineSettingsController, SmartSettings>(SmartOfflineSettingsController.new);
