import 'package:flutter/material.dart';

import '../theme.dart';

/// Hình vẽ riêng cho sở thích: hai chàng trai và một trái tim.
class CoupleArt extends StatelessWidget {
  const CoupleArt({super.key});

  @override
  Widget build(BuildContext context) => const AspectRatio(
      aspectRatio: 2.2, child: CustomPaint(painter: _CouplePainter()));
}

Path _heart(Offset c, double r) => Path()
  ..moveTo(c.dx, c.dy + r)
  ..cubicTo(c.dx - r * 1.6, c.dy, c.dx - r * .9, c.dy - r * 1.2, c.dx, c.dy - r * .4)
  ..cubicTo(c.dx + r * .9, c.dy - r * 1.2, c.dx + r * 1.6, c.dy, c.dx, c.dy + r)
  ..close();

class _CouplePainter extends CustomPainter {
  const _CouplePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height, mid = size.width / 2;
    final skin = Paint()..color = const Color(0xFFF6CFB4);
    final blush = Paint()..color = const Color(0x66FF5C8A);
    final line = Paint()
      ..color = const Color(0xFF3A2440)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = h * .018;

    // [side]: -1 người bên trái, 1 người bên phải; cả hai nghiêng vào giữa.
    void man(double side, Color hair, Color shirt) {
      final x = mid + side * h * .58, y = h * .46, r = h * .2;
      canvas.drawPath(
          Path()
            ..moveTo(x - r * 1.9, h)
            ..quadraticBezierTo(x - r * 1.7, y + r * 1.25, x, y + r * 1.25)
            ..quadraticBezierTo(x + r * 1.7, y + r * 1.25, x + r * 1.9, h)
            ..close(),
          Paint()..color = shirt);
      canvas.drawRect(Rect.fromLTWH(x - r * .3, y + r * .7, r * .6, r * .7), skin);
      canvas.drawOval(Rect.fromCenter(center: Offset(x, y), width: r * 1.8, height: r * 2.1), skin);
      // Tóc mái vuốt về phía người kia.
      canvas.drawPath(
          Path()
            ..moveTo(x - r, y + r * .1)
            ..cubicTo(x - r * 1.25, y - r * 1.6, x + r * 1.25, y - r * 1.6, x + r, y + r * .1)
            ..quadraticBezierTo(x + r * .7, y - r * .55, x - side * r * .55, y - r * .6)
            ..quadraticBezierTo(x + side * r * .1, y - r * .15, x - r, y + r * .1)
            ..close(),
          Paint()..color = hair);
      final face = x - side * r * .18;
      for (final d in [-1.0, 1.0]) {
        canvas.drawArc(
            Rect.fromCircle(center: Offset(face + d * r * .34, y + r * .12), radius: r * .17),
            3.5, 2.4, false, line);
        canvas.drawCircle(Offset(face + d * r * .48, y + r * .45), r * .13, blush);
      }
      canvas.drawArc(Rect.fromCircle(center: Offset(face, y + r * .42), radius: r * .2),
          .5, 2.1, false, line);
    }

    man(-1, const Color(0xFF3A2A4D), Brand.violet);
    man(1, const Color(0xFFD9A05B), Brand.sky);
    canvas.drawPath(_heart(Offset(mid, h * .3), h * .15), Paint()..color = Brand.magenta);
    for (final (dx, dy, r) in [(-.22, .12, .05), (.24, .1, .035), (.12, .56, .03)]) {
      canvas.drawPath(_heart(Offset(mid + h * dx, h * dy), h * r),
          Paint()..color = Brand.magenta.withValues(alpha: .7));
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

/// Huy hiệu nhỏ cho từng nhóm tag: trái tim kèm số chấm khác nhau.
class HeartBadge extends StatelessWidget {
  const HeartBadge({super.key, required this.index});
  final int index;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: const Size.square(36), painter: _BadgePainter(index));
}

class _BadgePainter extends CustomPainter {
  const _BadgePainter(this.index);
  final int index;

  @override
  void paint(Canvas canvas, Size size) {
    const colors = [Brand.magenta, Brand.violet, Brand.sky];
    final color = colors[index % colors.length];
    final r = size.width / 2;
    canvas.drawCircle(Offset(r, r), r, Paint()..color = color.withValues(alpha: .22));
    // Hai trái tim lồng nhau, đổi vị trí theo nhóm.
    final shift = (index % 2 == 0 ? 1 : -1) * r * .22;
    canvas.drawPath(_heart(Offset(r - shift, r - r * .08), r * .36), Paint()..color = color);
    canvas.drawPath(
        _heart(Offset(r + shift, r + r * .18), r * .3),
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6);
  }

  @override
  bool shouldRepaint(_BadgePainter old) => old.index != index;
}
