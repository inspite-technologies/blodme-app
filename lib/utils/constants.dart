import 'package:flutter/material.dart';

class AppConstants {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();
  static const int requestPageSize = 20;

  static void log(String message, {String? tag}) {
    // ignore: avoid_print
    print('[${tag ?? 'App'}] $message');
  }

  static void logError(String message, {Object? error, String? tag}) {
    // ignore: avoid_print
    print('[${tag ?? 'Error'}] $message${error != null ? ' -> $error' : ''}');
  }
}
