import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/di/providers.dart';
import 'core/logging/app_log.dart';
import 'data/local/app_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (details) {
    AppLog.error(details.exceptionAsString(), details.exception, details.stack);
    FlutterError.presentError(details);
  };
  final db = AppDatabase();
  AppLog.info('database ready');
  runApp(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: const BlReaderApp(),
    ),
  );
}
