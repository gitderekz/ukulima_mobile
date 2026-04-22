// lib/repositories/error_log_repository.dart
import '../core/database/app_database.dart';
import '../models/error_log.dart';
import '../config/app_config.dart';

class ErrorLogRepository {
  final AppDatabase _database = AppDatabase();

  Future<void> logError({
    required String error,
    String? stackTrace,
    String? screen,
    String? action,
  }) async {
    try {
      final db = await _database.database;

      await db.insert('error_logs', {
        'error': error,
        'stackTrace': stackTrace ?? '',
        'screen': screen ?? 'Unknown',
        'action': action ?? 'Unknown',
        'timestamp': DateTime.now().toIso8601String(),
        'deviceId': AppConfig.deviceId,
        'appVersion': AppConfig.version,
      });
    } catch (e) {
      // Silent fail - don't want to cause recursive error logging
      print('Failed to log error: $e');
    }
  }

  Future<List<ErrorLog>> getAllLogs() async {
    final db = await _database.database;

    final result = await db.query(
      'error_logs',
      orderBy: 'timestamp DESC',
    );

    return result.map((json) => ErrorLog.fromJson(json)).toList();
  }

  Future<void> deleteLog(int? id) async {
    final db = await _database.database;
    await db.delete('error_logs', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearAllLogs() async {
    final db = await _database.database;
    await db.delete('error_logs');
  }

  Future<String> exportLogs() async {
    final logs = await getAllLogs();
    final buffer = StringBuffer();

    buffer.writeln('=== Ukulima ERP Error Logs ===');
    buffer.writeln('Device ID: ${AppConfig.deviceId}');
    buffer.writeln('App Version: ${AppConfig.version}');
    buffer.writeln('Export Time: ${DateTime.now()}');
    buffer.writeln('=' * 50);
    buffer.writeln();

    for (final log in logs) {
      buffer.writeln('[${log.formattedTime}]');
      buffer.writeln('Screen: ${log.screen}');
      buffer.writeln('Action: ${log.action}');
      buffer.writeln('Error: ${log.error}');
      if (log.stackTrace.isNotEmpty) {
        buffer.writeln('Stack Trace:');
        buffer.writeln(log.stackTrace);
      }
      buffer.writeln('-' * 30);
    }

    return buffer.toString();
  }
}