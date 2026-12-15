import 'package:flutter/foundation.dart';

class AppLog {
  static void info(String message) {
    debugPrint('[BLReader] $message');
  }

  static void error(String message, [Object? error, StackTrace? stack]) {
    debugPrint('[BLReader][error] $message ${error ?? ''}');
    if (stack != null) debugPrint('$stack');
  }
}
