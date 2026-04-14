import '../database/database_helper.dart';
import 'storage_service.dart';

class ErrorLogger {
  static Future<void> logError(
    String message,
    StackTrace? stackTrace, {
    String? userId,
  }) async {
    try {
      final db = await DatabaseHelper.instance.database;

      await db.insert('error_logs', {
        'message': message,
        'stackTrace': stackTrace?.toString(),
        'timestamp': DateTime.now().toIso8601String(),
        'userId': userId ?? await _getCurrentUserId(),
        'synced': 0,
      });
    } catch (e) {
      // Failed to log error
    }
  }

  static Future<String?> _getCurrentUserId() async {
    try {
      final userId = StorageService.instance.getUserId();
      return userId;
    } catch (e) {
      return null;
    }
  }

  static Future<List<Map<String, dynamic>>> getAllErrors() async {
    final db = await DatabaseHelper.instance.database;
    return await db.query(
      'error_logs',
      orderBy: 'timestamp DESC',
      limit: 100,
    );
  }

  static Future<void> clearErrors() async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('error_logs');
  }
}





