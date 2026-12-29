import 'package:flutter/material.dart';

/// Chỗ chờ tải riêng của Readscape. [mascot] để sau này gắn hoạt ảnh chibi.
class ReadscapeLoading extends StatefulWidget {
  const ReadscapeLoading({super.key, this.mascot});
  final Widget? mascot;

  @override
  State<ReadscapeLoading> createState() => _ReadscapeLoadingState();
}

class _ReadscapeLoadingState extends State<ReadscapeLoading>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Center(
        child: widget.mascot ??
            FadeTransition(
              opacity: Tween(begin: 0.3, end: 1.0).animate(_c),
              child: Icon(Icons.auto_stories_rounded,
                  size: 56, color: Theme.of(context).colorScheme.primary),
            ),
      );
}
