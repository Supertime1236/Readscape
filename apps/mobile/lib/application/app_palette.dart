import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../presentation/theme.dart';

const _key = 'bl_app_palette';

class PaletteController extends Notifier<AppPalette> {
  @override
  AppPalette build() {
    SharedPreferences.getInstance().then((p) {
      final saved = p.getString(_key);
      state = AppPalette.values.firstWhere((v) => v.name == saved,
          orElse: () => AppPalette.lavender);
    });
    return AppPalette.lavender;
  }

  Future<void> choose(AppPalette palette) async {
    state = palette;
    await (await SharedPreferences.getInstance()).setString(_key, palette.name);
  }
}

final paletteProvider = NotifierProvider<PaletteController, AppPalette>(PaletteController.new);
