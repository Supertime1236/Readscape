import 'package:flutter/material.dart';

/// Bảng màu thương hiệu Readscape.
class Brand {
  static const ink = Color(0xFF140A2B);
  static const inkRaised = Color(0xFF241247);
  static const violet = Color(0xFF6B2CF5);
  static const magenta = Color(0xFFFF2E8A);
  static const sun = Color(0xFFFFD426);
  static const sky = Color(0xFF4FD1FF);

  /// Các cặp màu gradient cho ảnh bìa tự vẽ (chọn theo tên truyện).
  static const coverPalettes = <List<Color>>[
    [Color(0xFFFF2E8A), Color(0xFF4B1BB5), Color(0xFFFFD426)],
    [Color(0xFF4FD1FF), Color(0xFF6B2CF5), Color(0xFFFF9EDB)],
    [Color(0xFFFFD426), Color(0xFFFF2E8A), Color(0xFF4B1BB5)],
    [Color(0xFF7CF0C9), Color(0xFF2B3BD6), Color(0xFFFFD426)],
  ];
}

enum AppPalette {
  lavender('Lavender', Brand.violet),
  peach('Hồng đào', Color(0xFFF2788F)),
  midnight('Xanh đêm', Color(0xFF2F6BFF)),
  amoled('Đen AMOLED', Brand.violet);

  const AppPalette(this.label, this.seed);
  final String label;
  final Color seed;
}

/// Có mặt trong theme khi không dùng Lavender, để các trang tự tô màu biết mà theo.
class CustomPalette extends ThemeExtension<CustomPalette> {
  const CustomPalette();

  @override
  CustomPalette copyWith() => this;

  @override
  CustomPalette lerp(CustomPalette? other, double t) => this;
}

ColorScheme _paletteScheme(Brightness brightness, AppPalette palette) {
  if (palette == AppPalette.lavender) return _scheme(brightness);
  if (palette == AppPalette.amoled) {
    return _scheme(Brightness.dark).copyWith(
      surface: Colors.black,
      surfaceContainer: const Color(0xFF0E0E12),
      surfaceContainerHigh: const Color(0xFF16161C),
    );
  }
  return ColorScheme.fromSeed(seedColor: palette.seed, brightness: brightness);
}

ColorScheme _scheme(Brightness brightness) {
  final base = ColorScheme.fromSeed(seedColor: Brand.violet, brightness: brightness);
  if (brightness == Brightness.light) {
    return base.copyWith(primary: Brand.violet, onPrimary: Colors.white);
  }
  return base.copyWith(
    surface: Brand.ink,
    surfaceContainerHigh: Brand.inkRaised,
    surfaceContainer: Brand.inkRaised,
    primary: const Color(0xFFFF5CAA),
    onPrimary: Brand.ink,
    primaryContainer: Brand.violet,
    onPrimaryContainer: Colors.white,
    secondary: Brand.sun,
    onSecondary: Brand.ink,
    tertiary: Brand.sky,
    onTertiary: Brand.ink,
  );
}

/// Gen Z look: nền tím mực, gradient hồng-tím, vàng cho hành động chính, bo tròn lớn.
ThemeData buildAppTheme({
  required Brightness brightness,
  AppPalette palette = AppPalette.lavender,
}) {
  final scheme = _paletteScheme(brightness, palette);
  const bubble = 28.0;
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    extensions: [if (palette != AppPalette.lavender) const CustomPalette()],
    visualDensity: VisualDensity.standard,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      centerTitle: false,
      scrolledUnderElevation: 0,
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      titleTextStyle: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w900,
        letterSpacing: -0.5,
        color: scheme.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surfaceContainerHigh,
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(bubble)),
    ),
    chipTheme: const ChipThemeData(shape: StadiumBorder(), side: BorderSide.none),
    navigationBarTheme: NavigationBarThemeData(
      height: 68,
      indicatorShape: const StadiumBorder(),
      indicatorColor: scheme.primaryContainer,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(fontSize: 12, fontWeight: selected ? FontWeight.w700 : FontWeight.w500);
      }),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(shape: const StadiumBorder()),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(shape: const StadiumBorder()),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      shape: StadiumBorder(),
      elevation: 2,
    ),
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(bubble)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      showDragHandle: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(bubble)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
  );
}