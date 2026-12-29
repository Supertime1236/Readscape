import 'package:flutter/material.dart';

/// Nền gradient dịu nằm sau mỗi trang để các lớp kính trong mờ nổi lên.
class GlassBackground extends StatelessWidget {
  const GlassBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    // AMOLED giữ nền đen tuyệt đối.
    if (s.surface == Colors.black) return ColoredBox(color: s.surface, child: child);
    Color tint(Color c, double a) => Color.alphaBlend(c.withValues(alpha: a), s.surface);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [tint(s.primary, 0.20), s.surface, tint(s.tertiary, 0.12)],
        ),
      ),
      child: child,
    );
  }
}

/// Gắn nền kính vào mọi MaterialPageRoute.
class GlassPageTransitions extends PageTransitionsBuilder {
  const GlassPageTransitions();

  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context,
          Animation<double> animation, Animation<double> secondaryAnimation, Widget child) =>
      const ZoomPageTransitionsBuilder().buildTransitions(
          route, context, animation, secondaryAnimation, GlassBackground(child: child));
}

/// Khung kính cho các thẻ tự vẽ bằng Container.
BoxDecoration glassDecoration(BuildContext context, double radius) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return BoxDecoration(
    color: Theme.of(context).colorScheme.surfaceContainerHigh.withValues(alpha: 0.6),
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: Colors.white.withValues(alpha: dark ? 0.14 : 0.9)),
  );
}
