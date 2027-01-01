import 'dart:math';

import 'package:flutter/material.dart';

/// Hiện dần và trượt nhẹ lên khi xuất hiện lần đầu.
class FadeIn extends StatelessWidget {
  const FadeIn({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
        child: child,
        builder: (_, v, child) => Opacity(
          opacity: v,
          child: Transform.translate(offset: Offset(0, 16 * (1 - v)), child: child),
        ),
      );
}

/// Nhún nhẹ khi chạm, không giành sự kiện chạm của con.
class PressScale extends StatefulWidget {
  const PressScale({super.key, required this.child});
  final Widget child;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;

  void _set(bool v) {
    if (mounted && v != _down) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) => Listener(
        onPointerDown: (_) => _set(true),
        onPointerUp: (_) => _set(false),
        onPointerCancel: (_) => _set(false),
        child: AnimatedScale(
          scale: _down && !MediaQuery.disableAnimationsOf(context) ? 0.97 : 1,
          duration: const Duration(milliseconds: 120),
          child: widget.child,
        ),
      );
}

/// Lật như trang sách mỗi khi [index] đổi; giữ nguyên trạng thái của [child].
class PageFlip extends StatefulWidget {
  const PageFlip({super.key, required this.index, required this.child});
  final int index;
  final Widget child;

  @override
  State<PageFlip> createState() => _PageFlipState();
}

class _PageFlipState extends State<PageFlip> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 420), value: 1);
  int _dir = 1;

  @override
  void didUpdateWidget(PageFlip old) {
    super.didUpdateWidget(old);
    if (old.index == widget.index) return;
    _dir = widget.index > old.index ? 1 : -1;
    if (!MediaQuery.disableAnimationsOf(context)) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        child: widget.child,
        builder: (_, child) {
          final rest = 1 - Curves.easeOutCubic.transform(_c.value);
          return Opacity(
            opacity: 1 - rest * 0.6,
            child: Transform(
              // Gáy sách nằm ở phía ngược với hướng đi.
              alignment: _dir > 0 ? Alignment.centerLeft : Alignment.centerRight,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateY(_dir * rest * pi / 3),
              child: child,
            ),
          );
        },
      );
}
