import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../theme.dart';
import 'motion.dart';

/// Nền gradient và đốm sáng giống trang chủ, nằm sau mỗi trang.
class GlassBackground extends StatelessWidget {
  const GlassBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = theme.colorScheme;
    // AMOLED giữ nền đen tuyệt đối.
    if (s.surface == Colors.black) return ColoredBox(color: s.surface, child: child);
    final page = theme.extension<CustomPalette>() != null
        ? s.surface
        : (theme.brightness == Brightness.dark ? const Color(0xFF171727) : const Color(0xFFF5F4FB));
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.alphaBlend(s.primary.withValues(alpha: 0.12), page), page],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [const RepaintBoundary(child: GlassGlow()), child],
      ),
    );
  }
}

/// Vài đốm sáng trôi chậm phía sau lớp kính. Vị trí tính theo đồng hồ chung của app,
/// nên đổi tab hay mở trang mới đều thấy đốm ở đúng chỗ, không bắt đầu lại.
class GlassGlow extends StatefulWidget {
  const GlassGlow({super.key});

  @override
  State<GlassGlow> createState() => _GlassGlowState();
}

class _GlassGlowState extends State<GlassGlow> {
  static final _clock = Stopwatch()..start();
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Trang bị che hoặc máy tắt hiệu ứng thì ngừng vẽ lại.
    final move = TickerMode.of(context) && !MediaQuery.disableAnimationsOf(context);
    _timer?.cancel();
    _timer = move
        ? Timer.periodic(const Duration(milliseconds: 50), (_) => setState(() {}))
        : null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strength = Theme.of(context).brightness == Brightness.dark ? 0.55 : 0.38;
    final t = _clock.elapsedMilliseconds / 1000;
    // [period]: số giây đi hết một vòng.
    Widget blob(Alignment at, Color color, double size, double period) {
      final a = t * 2 * pi / period;
      return Align(
        alignment: at,
        child: Transform.translate(
          offset: Offset(90 * sin(a), 120 * sin(a * 0.7)),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [color.withValues(alpha: strength), color.withValues(alpha: 0)],
              ),
            ),
          ),
        ),
      );
    }

    return IgnorePointer(
      child: RepaintBoundary(
        child: Stack(
          fit: StackFit.expand,
          children: [
            blob(const Alignment(1.6, -0.9), Brand.violet, 420, 47),
            blob(const Alignment(-1.8, -0.1), Brand.sky, 360, -39),
            blob(const Alignment(1.5, 0.6), Brand.magenta, 340, 31),
            blob(const Alignment(-1.4, 1.1), Brand.violet, 380, -53),
          ],
        ),
      ),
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

/// Vệt sáng chéo trên mặt kính.
LinearGradient glassSheen(BuildContext context) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Colors.white.withValues(alpha: dark ? 0.12 : 0.45),
      Colors.white.withValues(alpha: 0),
      Colors.white.withValues(alpha: dark ? 0.04 : 0.12),
    ],
    stops: const [0, 0.55, 1],
  );
}

/// Card có vệt sáng kính. Dùng Ink để hiệu ứng chạm vẫn hiện.
class SoftCard extends StatelessWidget {
  const SoftCard({super.key, required this.child, this.margin});
  final Widget child;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) => FadeIn(
        child: PressScale(
          child: Card(
            margin: margin,
            child: Ink(decoration: BoxDecoration(gradient: glassSheen(context)), child: child),
          ),
        ),
      );
}

/// Khung kính cho các thẻ tự vẽ bằng Container.
BoxDecoration glassDecoration(BuildContext context, double radius) {
  final theme = Theme.of(context);
  final dark = theme.brightness == Brightness.dark;
  final fill = theme.colorScheme.surfaceContainerHigh.withValues(alpha: 0.45);
  final sheen = glassSheen(context);
  return BoxDecoration(
    gradient: LinearGradient(
      begin: sheen.begin,
      end: sheen.end,
      colors: [for (final c in sheen.colors) Color.alphaBlend(c, fill)],
      stops: sheen.stops,
    ),
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: Colors.white.withValues(alpha: dark ? 0.14 : 0.9)),
  );
}
