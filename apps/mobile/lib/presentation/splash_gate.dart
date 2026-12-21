import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'theme.dart';

/// Màn chào có logo động. App bên dưới vẫn khởi động ngay phía sau,
/// màn chào chỉ che đến hết hoạt ảnh (khoảng 1,8 giây) rồi mờ dần.
class SplashGate extends StatefulWidget {
  const SplashGate({super.key, required this.child});

  final Widget child;

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );
  bool _started = false;
  bool _gone = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Máy bật giảm chuyển động thì bỏ qua màn chào.
    if (MediaQuery.disableAnimationsOf(context)) {
      _gone = true;
      return;
    }
    _c.forward().whenComplete(() {
      if (mounted) setState(() => _gone = true);
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (!_gone) IgnorePointer(child: _Splash(animation: _c)),
      ],
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash({required this.animation});

  final Animation<double> animation;

  static double _seg(double t, double a, double b, [Curve curve = Curves.linear]) =>
      curve.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = animation.value;
        final pop = _seg(t, 0, 0.45, Curves.easeOutBack);
        final fadeIn = _seg(t, 0, 0.25);
        final text = _seg(t, 0.35, 0.65, Curves.easeOut);
        final out = 1 - _seg(t, 0.85, 1, Curves.easeIn);
        final glow = 1 + 0.08 * math.sin(t * math.pi * 4);

        return Opacity(
          opacity: out,
          child: Material(
            color: Brand.ink,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const _Aurora(),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Opacity(
                        opacity: fadeIn,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Transform.scale(
                              scale: glow * pop,
                              child: Container(
                                width: 240,
                                height: 240,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [Brand.magenta.withValues(alpha: 0.5), Colors.transparent],
                                  ),
                                ),
                              ),
                            ),
                            Transform.scale(
                              scale: 0.55 + 0.45 * pop,
                              child: Transform.rotate(
                                angle: (1 - pop) * -0.35,
                                child: Container(
                                  width: 116,
                                  height: 116,
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(34),
                                    gradient: const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [Brand.magenta, Brand.violet],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Brand.magenta.withValues(alpha: 0.55),
                                        blurRadius: 40,
                                      ),
                                    ],
                                  ),
                                  child: Image.asset('assets/images/logo.png'),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Opacity(
                        opacity: text,
                        child: Transform.translate(
                          offset: Offset(0, 12 * (1 - text)),
                          child: const Text(
                            'Readscape',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.5,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Aurora extends StatelessWidget {
  const _Aurora();

  @override
  Widget build(BuildContext context) {
    Widget blob(Alignment a, Color c, double size) => Align(
          alignment: a,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [c.withValues(alpha: 0.45), Colors.transparent]),
            ),
          ),
        );
    return Stack(
      fit: StackFit.expand,
      children: [
        blob(const Alignment(1.1, -1.1), Brand.magenta, 460),
        blob(const Alignment(-1.3, 0.3), Brand.violet, 460),
        blob(const Alignment(1.2, 1.1), Brand.sky, 380),
      ],
    );
  }
}