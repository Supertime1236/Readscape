import 'package:flutter/material.dart';

import '../theme.dart';

/// Ô icon màu bo tròn dùng ở đầu mỗi dòng cài đặt.
class IconChip extends StatelessWidget {
  const IconChip({super.key, required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(13)),
      child: Icon(icon, size: 20, color: Brand.ink),
    );
  }
}