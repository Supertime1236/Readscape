import 'package:flutter/material.dart';

import '../theme.dart';

/// Ảnh bìa tự vẽ (gradient, mặt trời, hai bóng người) cho truyện chưa có ảnh thật.
/// Màu chọn ổn định theo [seed] (thường là tên truyện).
class CoverArt extends StatefulWidget {
  const CoverArt({super.key, required this.seed, this.animated = false, this.child});

  final String seed;

  /// Mặt trời trôi nhẹ. Tự tắt khi máy bật giảm chuyển động.
  final bool animated;
  final Widget? child;

  @override
  State<CoverArt> createState() => _CoverArtState();
}

class _CoverArtState extends State<CoverArt> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = !widget.animated || MediaQuery.disableAnimationsOf(context);
    if (still) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Brand.coverPalettes[widget.seed.hashCode.abs() % Brand.coverPalettes.length];
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth.isFinite ? box.maxWidth : 120.0;
      final h = box.maxHeight.isFinite ? box.maxHeight : w * 1.3;
      final sun = w * 0.3;
      return ClipRect(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [p[0], p[1]],
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              AnimatedBuilder(
                animation: _c,
                builder: (_, _) => Positioned(
                  right: w * 0.12 + _c.value * 14,
                  top: h * 0.1 + _c.value * 10,
                  child: Container(
                    width: sun,
                    height: sun,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: p[2],
                      boxShadow: [BoxShadow(color: p[2].withValues(alpha: 0.7), blurRadius: 36)],
                    ),
                  ),
                ),
              ),
              Positioned(left: w * 0.18, bottom: 0, child: _figure(w * 0.3, h * 0.46, 0.85)),
              Positioned(left: w * 0.5, bottom: 0, child: _figure(w * 0.3, h * 0.38, 0.65)),
              if (widget.child != null) widget.child!,
            ],
          ),
        ),
      );
    });
  }

  Widget _figure(double w, double h, double alpha) {
    final ink = Brand.ink.withValues(alpha: alpha);
    final head = w * 0.5;
    return SizedBox(
      width: w,
      height: h,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(width: head, height: head, decoration: BoxDecoration(shape: BoxShape.circle, color: ink)),
          Container(
            width: w,
            height: h - head - 2,
            margin: const EdgeInsets.only(top: 2),
            decoration: BoxDecoration(
              color: ink,
              borderRadius: BorderRadius.vertical(top: Radius.circular(w * 0.5)),
            ),
          ),
        ],
      ),
    );
  }
}