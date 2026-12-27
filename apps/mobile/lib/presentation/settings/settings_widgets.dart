import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

/// Khung trang Soft Glass Lavender cho Settings và các trang con.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context);
    final dark = base.brightness == Brightness.dark;
    final page = dark ? const Color(0xFF171727) : const Color(0xFFF5F4FB);
    final accent = base.colorScheme.primary;
    final button = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
    return Theme(
      data: base.copyWith(
        dialogTheme: base.dialogTheme.copyWith(
          backgroundColor: dark ? const Color(0xFF24243A) : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        chipTheme: base.chipTheme.copyWith(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(minimumSize: const Size(64, 48), shape: button),
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [
              Color.alphaBlend(accent.withValues(alpha: 0.22), page),
              page,
              Color.alphaBlend(accent.withValues(alpha: 0.10), page),
            ],
          ),
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(title: Text(title), backgroundColor: Colors.transparent),
          body: BackdropGroup(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                  16, 8, 16, 24 + MediaQuery.paddingOf(context).bottom),
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

class GroupTitle extends StatelessWidget {
  const GroupTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
        child: Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      );
}

class GlassCard extends StatelessWidget {
  const GlassCard({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final corner = BorderRadius.circular(20);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: corner,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 14,
              offset: const Offset(0, 5),
              blurStyle: BlurStyle.outer,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: corner,
          child: BackdropFilter.grouped(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Material(
              color: dark
                  ? const Color(0xFF24243A).withValues(alpha: 0.72)
                  : Colors.white.withValues(alpha: 0.72),
              shape: RoundedRectangleBorder(
                borderRadius: corner,
                side: BorderSide(color: Colors.white.withValues(alpha: dark ? 0.12 : 0.9)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Hàng thu gọn được, không kẻ viền.
class Expander extends StatelessWidget {
  const Expander({super.key, required this.icon, required this.title, this.subtitle, required this.children});
  final IconData icon;
  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        leading: Icon(icon),
        title: Text(title, style: const TextStyle(fontSize: 16)),
        subtitle: subtitle == null ? null : Text(subtitle!),
        children: children,
      );
}

/// Hỏi số nguyên, trả về null nếu huỷ.
Future<int?> askNumber(BuildContext context, String title, int current, String suffix) {
  var text = '$current';
  return showDialog<int>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: TextFormField(
        initialValue: text,
        autofocus: true,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(suffixText: suffix),
        onChanged: (v) => text = v,
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, int.tryParse(text.trim())),
          child: const Text('Lưu'),
        ),
      ],
    ),
  );
}