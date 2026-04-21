// lib/core/utils/logger.dart
import 'dart:developer' as developer;

class Logger {
  static const String _tag = 'UkulimaERP';

  static void info(String message) {
    developer.log('🟢 INFO: $message', name: _tag);
  }

  static void warning(String message) {
    developer.log('🟡 WARNING: $message', name: _tag);
  }

  static void error(String message, [Object? error, StackTrace? stackTrace]) {
    developer.log('🔴 ERROR: $message', name: _tag, error: error, stackTrace: stackTrace);
  }

  static void debug(String message) {
    developer.log('🔵 DEBUG: $message', name: _tag);
  }

  static void sync(String message) {
    developer.log('🔄 SYNC: $message', name: _tag);
  }

  static void database(String message) {
    developer.log('💾 DB: $message', name: _tag);
  }
}