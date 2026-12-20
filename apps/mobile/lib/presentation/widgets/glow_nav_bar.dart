import 'package:flutter/material.dart';

import '../theme.dart';

/// Thanh điều hướng dạng viên thuốc nổi, nút giữa (Đang đọc) nổi lên, tab đang chọn hiện nhãn.
/// Thứ tự tab khớp `_pages` trong AppShell: 0 Trang chủ, 1 Thư viện, 2 Đang đọc, 3 Thống kê, 4 Cài đặt.
class GlowNavBar extends StatelessWidget {
  const GlowNavBar({super.key, required this.index, required this.onSelect});

  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(14, 0, 14, 12),
      child: SizedBox(
        height: 94,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 68,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(34),
                  border: Border.all(color: Colors.white.withValues(alpha: dark ? 0.14 : 0)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.28),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _Item(icon: Icons.home_rounded, label: 'Trang chủ', selected: index == 0, onTap: () => onSelect(0)),
                    _Item(icon: Icons.menu_book_rounded, label: 'Thư viện', selected: index == 1, onTap: () => onSelect(1)),
                    const SizedBox(width: 58),
                    _Item(icon: Icons.insights_rounded, label: 'Thống kê', selected: index == 3, onTap: () => onSelect(3)),
                    _Item(icon: Icons.tune_rounded, label: 'Cài đặt', selected: index == 4, onTap: () => onSelect(4)),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 0,
              child: Semantics(
                button: true,
                selected: index == 2,
                label: 'Đang đọc',
                child: GestureDetector(
                  onTap: () => onSelect(2),
                  child: Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Brand.sun, Brand.magenta],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Brand.magenta.withValues(alpha: index == 2 ? 0.75 : 0.4),
                          blurRadius: index == 2 ? 26 : 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.auto_stories_rounded, color: Brand.ink, size: 28),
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

class _Item extends StatelessWidget {
  const _Item({required this.icon, required this.label, required this.selected, required this.onTap});

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 44,
          constraints: const BoxConstraints(minWidth: 44),
          padding: EdgeInsets.symmetric(horizontal: selected ? 12 : 0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: selected
                ? const LinearGradient(colors: [Brand.magenta, Brand.violet])
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22, color: selected ? Colors.white : scheme.onSurfaceVariant),
              if (selected) ...[
                const SizedBox(width: 6),
                Text(
                  label,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}