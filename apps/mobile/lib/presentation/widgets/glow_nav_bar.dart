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
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: dark ? 0.3 : 0.1),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: (dark ? scheme.surfaceContainerHigh : Colors.white).withValues(alpha: 0.9),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(
              color: dark ? Colors.white.withValues(alpha: 0.12) : scheme.outlineVariant,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            height: 72,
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

    final mark = center
        ? Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFF9A3D), Brand.magenta],
              ),
              border: selected ? Border.all(color: active, width: 2.5) : null,
            ),
            child: Icon(icon, size: 24, color: Brand.ink),
          )
        : AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 48,
            height: 30,
            decoration: BoxDecoration(
              color: selected ? scheme.primary.withValues(alpha: 0.16) : Colors.transparent,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, size: 22, color: color),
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