import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'theme.dart';

/// Màn chào động. App bên dưới vẫn khởi động ngay phía sau; chạm để bỏ qua.
class SplashGate extends StatefulWidget {
  const SplashGate({super.key, required this.child});

  final Widget child;

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1900),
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

  /// Chạm: nhảy tới đoạn mở màn.
  void _skip() {
    if (_c.value < 0.82) _c.forward(from: 0.82);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (!_gone)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _skip,
            child: AnimatedBuilder(animation: _c, builder: (_, _) => _Splash(t: _c.value)),
          ),
      ],
    );
  }
}

double _seg(double t, double a, double b, [Curve curve = Curves.linear]) =>
    curve.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

class _Splash extends StatelessWidget {
  const _Splash({required this.t});

  final double t;

  @override
  Widget build(BuildContext context) {
    const name = 'Readscape';
    final drop = _seg(t, 0.05, 0.4, Curves.easeOutBack);
    final shimmer = _seg(t, 0.6, 0.8, Curves.easeInOut);
    final tag = _seg(t, 0.55, 0.72, Curves.easeOut);
    final open = _seg(t, 0.84, 1, Curves.easeInCubic);

    // Kết thúc: một lỗ tròn mở rộng từ logo để lộ app phía sau.
    return ClipPath(
      clipper: _Hole(open),
      child: Material(
        color: Brand.ink,
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(child: CustomPaint(painter: _Sky(t))),
            Center(
              child: Transform.scale(
                scale: 1 + 0.5 * open,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 260,
                      height: 220,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Các trang truyện xoè ra như quạt phía sau logo.
                          for (var i = 0; i < 5; i++) _page(i),
                          Transform.translate(
                            offset: Offset(0, -240 * (1 - _seg(t, 0, 0.22, Curves.easeInCubic))),
                            child: Transform.scale(
                              scale: 0.4 + 0.6 * drop,
                              child: Container(
                                width: 124,
                                height: 124,
                                padding: const EdgeInsets.all(22),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(36),
                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [Brand.magenta, Brand.violet],
                                  ),
                                  border: Border.all(color: Colors.white38, width: 1.5),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Brand.magenta.withValues(alpha: 0.7),
                                      blurRadius: 30 + 22 * math.sin(t * math.pi * 5).abs(),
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
                    const SizedBox(height: 12),
                    ShaderMask(
                      // Vệt sáng quét ngang tên app.
                      shaderCallback: (rect) => LinearGradient(
                        begin: Alignment(-3 + 6 * shimmer, -0.3),
                        end: Alignment(-2 + 6 * shimmer, 0.3),
                        colors: const [Colors.white, Brand.sun, Colors.white],
                      ).createShader(rect),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var i = 0; i < name.length; i++) _letter(name[i], i),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Opacity(
                      opacity: tag,
                      child: Text(
                        'Đọc tiếp câu chuyện của bạn',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          letterSpacing: 4 - 3 * tag,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _page(int i) {
    final fan = _seg(t, 0.24 + i * 0.02, 0.55 + i * 0.02, Curves.easeOutBack);
    const colors = [Brand.sky, Brand.violet, Colors.white, Brand.magenta, Brand.sun];
    return Opacity(
      opacity: fan.clamp(0.0, 1.0),
      child: Transform.rotate(
        angle: (i - 2) * 0.34 * fan,
        alignment: Alignment.bottomCenter,
        child: Container(
          width: 100,
          height: 156,
          decoration: BoxDecoration(
            color: colors[i].withValues(alpha: 0.28),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colors[i].withValues(alpha: 0.8)),
          ),
        ),
      ),
    );
  }

  Widget _letter(String char, int i) {
    final p = _seg(t, 0.32 + i * 0.025, 0.55 + i * 0.025, Curves.easeOutBack);
    return Opacity(
      opacity: p.clamp(0.0, 1.0),
      child: Transform.translate(
        offset: Offset(0, 34 * (1 - p)),
        child: Text(
          char,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 38,
            fontWeight: FontWeight.w900,
            decoration: TextDecoration.none,
          ),
        ),
      ),
    );
  }
}

/// Nền: cực quang trôi, sao bay ra, vòng sóng khi logo chạm đất.
class _Sky extends CustomPainter {
  _Sky(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(const Offset(0, -50));

    void glow(Offset at, double radius, Color color) => canvas.drawCircle(
          at,
          radius,
          Paint()
            ..shader = RadialGradient(colors: [color.withValues(alpha: 0.5), color.withValues(alpha: 0)])
                .createShader(Rect.fromCircle(center: at, radius: radius)),
        );
    final drift = math.sin(t * math.pi * 2) * 40;
    glow(Offset(size.width + drift, size.height * 0.1), 280, Brand.magenta);
    glow(Offset(-drift, size.height * 0.55), 300, Brand.violet);
    glow(Offset(size.width * 0.8 - drift, size.height), 250, Brand.sky);

    // Sao bay toả ra từ giữa. Vị trí cố định theo chỉ số, không cần Random.
    final burst = _seg(t, 0.18, 0.9, Curves.easeOutCubic);
    if (burst > 0) {
      const colors = [Brand.sun, Brand.sky, Brand.magenta, Colors.white];
      for (var i = 0; i < 36; i++) {
        final angle = i * 2.39996; // góc vàng: rải đều
        final far = 90 + (i * 37 % 100) / 100 * size.height * 0.5;
        final at = center + Offset(math.cos(angle), math.sin(angle)) * (far * burst);
        final twinkle = 0.5 + 0.5 * math.sin(t * 30 + i);
        canvas.drawCircle(
          at,
          1 + (i % 4) * 0.8,
          Paint()..color = colors[i % 4].withValues(alpha: twinkle * (1 - burst * 0.5)),
        );
      }
    }

    for (var k = 0; k < 3; k++) {
      final ring = _seg(t, 0.2 + k * 0.08, 0.6 + k * 0.08, Curves.easeOut);
      if (ring <= 0 || ring >= 1) continue;
      canvas.drawCircle(
        center,
        60 + ring * size.width * 0.8,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4 * (1 - ring)
          ..color = Colors.white.withValues(alpha: 0.6 * (1 - ring)),
      );
    }
  }

  @override
  bool shouldRepaint(_Sky old) => old.t != t;
}

class _Hole extends CustomClipper<Path> {
  _Hole(this.open);

  final double open;

  @override
  Path getClip(Size size) {
    final full = Path()..addRect(Offset.zero & size);
    if (open <= 0) return full;
    final radius = open * size.longestSide;
    return Path.combine(
      PathOperation.difference,
      full,
      Path()..addOval(Rect.fromCircle(center: size.center(const Offset(0, -50)), radius: radius)),
    );
  }

  @override
  bool shouldReclip(_Hole old) => old.open != open;
}