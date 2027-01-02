import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum Emotion {
  sweet('Ngọt', Color(0xFFFF6FA5)),
  angst('Ngược', Color(0xFF5BA8FF)),
  angry('Tức', Color(0xFFFF6B4A)),
  flutter('Rung động', Color(0xFFB57BFF));

  const Emotion(this.label, this.color);
  final String label;
  final Color color;
}

/// Cảm xúc theo chapter của một truyện, lưu trên máy.
class EmotionStore {
  static Future<Map<int, Emotion>> load(String storyId) async {
    final raw = (await SharedPreferences.getInstance()).getString('emotions_$storyId');
    if (raw == null) return {};
    try {
      return {
        for (final e in (jsonDecode(raw) as Map<String, dynamic>).entries)
          int.parse(e.key): Emotion.values.byName(e.value as String),
      };
    } catch (_) {
      return {};
    }
  }

  static Future<void> save(String storyId, int chapter, Emotion emotion) async {
    final all = await load(storyId);
    all[chapter] = emotion;
    await (await SharedPreferences.getInstance()).setString(
        'emotions_$storyId', jsonEncode({for (final e in all.entries) '${e.key}': e.value.name}));
  }
}

class EmotionIcon extends StatelessWidget {
  const EmotionIcon(this.emotion, {super.key, this.size = 30});
  final Emotion emotion;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _EmotionPainter(emotion));
}

Path _heart(double x, double y, double r) => Path()
  ..moveTo(x, y + r)
  ..cubicTo(x - r * 1.6, y, x - r * .9, y - r * 1.2, x, y - r * .4)
  ..cubicTo(x + r * .9, y - r * 1.2, x + r * 1.6, y, x, y + r)
  ..close();

class _EmotionPainter extends CustomPainter {
  const _EmotionPainter(this.emotion);
  final Emotion emotion;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final fill = Paint()..color = emotion.color;
    final line = Paint()
      ..color = emotion.color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = s * .1;
    switch (emotion) {
      case Emotion.sweet:
        canvas.drawPath(_heart(s * .5, s * .5, s * .38), fill);
        canvas.drawCircle(Offset(s * .34, s * .36), s * .07, Paint()..color = Colors.white);
      case Emotion.angst:
        canvas.drawPath(_heart(s * .5, s * .5, s * .38), fill);
        canvas.drawPath(
            Path()
              ..moveTo(s * .52, s * .28)
              ..lineTo(s * .4, s * .48)
              ..lineTo(s * .58, s * .6)
              ..lineTo(s * .48, s * .86),
            Paint()
              ..color = Colors.white
              ..style = PaintingStyle.stroke
              ..strokeWidth = s * .08);
      case Emotion.angry:
        for (final (x, y) in [(-1.0, -1.0), (1.0, -1.0), (-1.0, 1.0), (1.0, 1.0)]) {
          canvas.drawPath(
              Path()
                ..moveTo(s * (.5 + .4 * x), s * (.5 + .12 * y))
                ..quadraticBezierTo(
                    s * (.5 + .1 * x), s * (.5 + .1 * y), s * (.5 + .12 * x), s * (.5 + .4 * y)),
              line);
        }
      case Emotion.flutter:
        canvas.drawPath(_heart(s * .38, s * .58, s * .27), fill);
        canvas.drawPath(_heart(s * .72, s * .32, s * .18), fill);
        canvas.drawLine(Offset(s * .74, s * .68), Offset(s * .92, s * .76), line);
    }
  }

  @override
  bool shouldRepaint(_EmotionPainter old) => old.emotion != emotion;
}

/// Thanh hỏi cảm xúc, không che trang đọc.
void askEmotion(BuildContext context, String storyId, int chapter) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.showSnackBar(SnackBar(
    duration: const Duration(seconds: 6),
    behavior: SnackBarBehavior.floating,
    content: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text('Chap $chapter'),
      for (final e in Emotion.values)
        IconButton(
          tooltip: e.label,
          icon: EmotionIcon(e),
          onPressed: () {
            EmotionStore.save(storyId, chapter, e);
            messenger.hideCurrentSnackBar();
          },
        ),
    ]),
  ));
}

/// Biểu đồ cảm xúc: mỗi hàng một cảm xúc, mỗi cột một chapter đã chấm.
class EmotionChart extends StatelessWidget {
  const EmotionChart({super.key, required this.storyId});
  final String storyId;

  @override
  Widget build(BuildContext context) => FutureBuilder<Map<int, Emotion>>(
        future: EmotionStore.load(storyId),
        builder: (context, snap) {
          final data = snap.data ?? const <int, Emotion>{};
          if (data.isEmpty) return const SizedBox.shrink();
          final chapters = data.keys.toList()..sort();
          final style = Theme.of(context).textTheme;
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Cảm xúc theo chapter', style: style.titleMedium),
            const SizedBox(height: 8),
            Row(children: [
              Column(children: [
                for (final e in Emotion.values)
                  SizedBox(height: 30, width: 34, child: Center(child: EmotionIcon(e, size: 20))),
                const SizedBox(height: 18),
              ]),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: [
                    for (final c in chapters)
                      SizedBox(
                        width: 30,
                        child: Column(children: [
                          for (final e in Emotion.values)
                            SizedBox(
                              height: 30,
                              child: Icon(Icons.circle,
                                  size: data[c] == e ? 16 : 4,
                                  color: data[c] == e ? e.color : Theme.of(context).dividerColor),
                            ),
                          SizedBox(height: 18, child: Text('$c', style: style.labelSmall)),
                        ]),
                      ),
                  ]),
                ),
              ),
            ]),
            const SizedBox(height: 16),
          ]);
        },
      );
}
