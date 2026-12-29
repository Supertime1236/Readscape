import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../theme.dart';

/// Thanh điều hướng Soft Glass, 5 tab luôn hiện nhãn, nút "Đọc truyện" ở giữa.
/// Thứ tự khớp `_pages` trong AppShell.
class GlowNavBar extends StatelessWidget {
  const GlowNavBar({super.key, required this.index, required this.onSelect});

  final int index;
  final ValueChanged<int> onSelect;

  static const _tabs = <(String, IconData, IconData)>[
    ('Home', Icons.home_outlined, Icons.home_rounded),
    ('Library', Icons.library_books_outlined, Icons.library_books_rounded),
    ('Đọc truyện', Icons.auto_stories_outlined, Icons.auto_stories_rounded),
    ('Thống kê', Icons.bar_chart_outlined, Icons.bar_chart_rounded),
    ('Cài đặt', Icons.settings_outlined, Icons.settings_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    final still = MediaQuery.disableAnimationsOf(context);
    final move = still ? Duration.zero : const Duration(milliseconds: 260);
    final corner = BorderRadius.circular(26);
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: corner,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: dark ? 0.35 : 0.12),
              blurRadius: 20,
              offset: const Offset(0, 6),
              blurStyle: BlurStyle.outer,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: corner,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: Material(
              color: (dark ? scheme.surfaceContainerHigh : Colors.white).withValues(alpha: 0.42),
              shape: RoundedRectangleBorder(
                borderRadius: corner,
                side: BorderSide(
                  color: Colors.white.withValues(alpha: dark ? 0.3 : 0.95),
                ),
              ),
              child: SizedBox(
                height: 72,
                child: Stack(
                  children: [
                    // Viên kính trượt theo tab đang chọn (ẩn ở nút giữa).
                    Positioned(
                      top: 11,
                      left: 0,
                      right: 0,
                      height: 30,
                      child: AnimatedAlign(
                        duration: move,
                        curve: Curves.easeOutCubic,
                        alignment: Alignment(-1 + index * 0.5, 0),
                        child: FractionallySizedBox(
                          widthFactor: 0.2,
                          child: Center(
                            child: AnimatedOpacity(
                              duration: move,
                              opacity: index == 2 ? 0 : 1,
                              child: Container(
                                width: 48,
                                decoration: BoxDecoration(
                                  color: scheme.primary.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(15),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: Row(
                        children: [
                          for (var i = 0; i < _tabs.length; i++)
                            Expanded(
                              child: _Item(
                                label: _tabs[i].$1,
                                icon: index == i ? _tabs[i].$3 : _tabs[i].$2,
                                selected: index == i,
                                center: i == 2,
                                onTap: () => onSelect(i),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.label,
    required this.icon,
    required this.selected,
    required this.center,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected, center;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final active = scheme.brightness == Brightness.dark ? Colors.white : scheme.primary;
    final color = selected ? active : scheme.onSurfaceVariant;

    final still = MediaQuery.disableAnimationsOf(context);
    final move = still ? Duration.zero : const Duration(milliseconds: 260);

    final mark = center
        ? AnimatedContainer(
            duration: move,
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFF9A3D), Brand.magenta],
              ),
              border: Border.all(color: selected ? active : Colors.transparent, width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: Brand.magenta.withValues(alpha: selected ? 0.6 : 0.25),
                  blurRadius: selected ? 16 : 8,
                ),
              ],
            ),
            child: AnimatedRotation(
              duration: move,
              curve: Curves.easeOutCubic,
              turns: selected && !still ? 1 : 0,
              child: Icon(icon, size: 24, color: Brand.ink),
            ),
          )
        : SizedBox(
            width: 48,
            height: 30,
            // Icon nảy lên khi chọn tab.
            child: AnimatedScale(
              duration: move,
              curve: Curves.easeOutBack,
              scale: selected ? 1.18 : 1,
              child: Icon(icon, size: 22, color: color),
            ),
          );

    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            mark,
            SizedBox(height: center ? 2 : 4),
            // Màn hình hẹp hoặc chữ lớn: thu nhỏ nhãn thay vì cắt.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: SizedBox(
                height: 16,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: color,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}