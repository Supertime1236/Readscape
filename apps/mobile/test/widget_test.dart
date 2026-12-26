import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bl_reading_manager/app.dart';
import 'package:bl_reading_manager/core/di/providers.dart';
import 'package:bl_reading_manager/application/smart_offline/smart_offline_providers.dart';
import 'package:bl_reading_manager/data/local/app_database.dart';
import 'package:bl_reading_manager/presentation/welcome_gate.dart';
import 'package:bl_reading_manager/presentation/widgets/glow_nav_bar.dart';

void main() {
  testWidgets('App shell loads without crashing', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    WelcomeGate.skipForTest = true;
    addTearDown(() => WelcomeGate.skipForTest = false);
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

    // Gỡ app rồi cho các hẹn giờ lúc khởi động (đồng bộ sau 4 giây, drift) chạy hết,
    // nếu không test báo "Timer is still pending".
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}

/// Bộ lập lịch rỗng dùng riêng cho test.
class _NoScheduler extends SmartOfflineScheduler {
  _NoScheduler(super.ref);

  @override
  void start() {}
}