import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';

import 'package:bl_reading_manager/app.dart';
import 'package:bl_reading_manager/core/di/providers.dart';
import 'package:bl_reading_manager/data/local/app_database.dart';

void main() {
  testWidgets('App shell loads without crashing', (WidgetTester tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const BlReaderApp(),
      ),
    );
    await tester.pump();

    // Bottom navigation with 5 destinations should be present.
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
