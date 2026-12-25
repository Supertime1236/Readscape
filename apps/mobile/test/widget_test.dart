import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';

import 'package:bl_reading_manager/app.dart';
import 'package:bl_reading_manager/core/di/providers.dart';
import 'package:bl_reading_manager/application/smart_offline/smart_offline_providers.dart';
import 'package:bl_reading_manager/data/local/app_database.dart';
import 'package:bl_reading_manager/presentation/widgets/glow_nav_bar.dart';

void main() {
  testWidgets('App shell loads without crashing', (WidgetTester tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          // Test không được tạo Timer hay gọi plugin mạng của Smart Offline.
          smartSchedulerProvider.overrideWith((ref) => _NoScheduler(ref)),
        ],
        child: const BlReaderApp(),
      ),
    );
    await tester.pump();

    // Thanh điều hướng nổi (GlowNavBar) với 5 mục phải hiện ra.
    expect(find.byType(GlowNavBar), findsOneWidget);
  });
}

/// Bộ lập lịch rỗng dùng riêng cho test.
class _NoScheduler extends SmartOfflineScheduler {
  _NoScheduler(super.ref);

  @override
  void start() {}
}