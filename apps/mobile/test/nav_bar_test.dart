import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bl_reading_manager/presentation/widgets/glow_nav_bar.dart';

void main() {
  testWidgets('Nav bar: đủ 5 tab, đánh dấu tab chọn, trả đúng index', (tester) async {
    int? tapped;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: GlowNavBar(index: 0, onSelect: (i) => tapped = i),
        ),
      ),
    );

    for (final label in ['Home', 'Library', 'Đọc truyện', 'Thống kê', 'Cài đặt']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.byIcon(Icons.home_rounded), findsOneWidget);
    expect(find.byIcon(Icons.settings_outlined), findsOneWidget);

    await tester.tap(find.text('Thống kê'));
    expect(tapped, 3);
  });
}