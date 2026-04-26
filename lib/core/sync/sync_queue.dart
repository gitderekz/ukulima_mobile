// // lib/core/sync/sync_queue.dart
// import 'dart:convert';
// import 'package:sqflite/sqflite.dart';
// import 'package:ukulima_mobile_v1/config/constants.dart';
// import '../database/app_database.dart';
// import '../utils/logger.dart';
//
// class SyncQueue {
//   final AppDatabase _database = AppDatabase();
//
//   Future<void> addToQueue({
//     required String tableName,
//     required String recordId,
//     required String operation,
//     required Map<String, dynamic> data,
//   }) async {
//     final db = await _database.database;
//
//     await db.insert('sync_queue', {
//       'table_name': tableName,
//       'record_id': recordId,
//       'operation': operation,
//       'data': jsonEncode(data),
//       'status': 'pending',
//       'attempts': 0,
//       'created_at': DateTime.now().toIso8601String(),
//       'updated_at': DateTime.now().toIso8601String(),
//     });
//
//     Logger.info('Added to sync queue: $tableName - $operation');
//   }
//
//   Future<List<SyncRecord>> getPendingRecords() async {
//     final db = await _database.database;
//
//     final result = await db.query(
//       'sync_queue',
//       where: "status = 'pending' AND attempts < ?",
//       whereArgs: [AppConstants.maxRetries],
//       orderBy: 'created_at ASC',
//       limit: AppConstants.syncBatchSize,
//     );
//
//     return result.map((row) => SyncRecord(
//       id: row['id'] as int,
//       tableName: row['table_name'] as String,
//       recordId: row['record_id'] as String,
//       operation: row['operation'] as String,
//       data: jsonDecode(row['data'] as String) as Map<String, dynamic>,
//       attempts: row['attempts'] as int,
//       createdAt: DateTime.parse(row['created_at'] as String),
//     )).toList();
//   }
//
//   Future<void> markAsSynced(List<SyncRecord> records) async {
//     final db = await _database.database;
//     final batch = db.batch();
//
//     for (final record in records) {
//       batch.delete(
//         'sync_queue',
//         where: 'id = ?',
//         whereArgs: [record.id],
//       );
//     }
//
//     await batch.commit(noResult: true);
//     Logger.info('Marked ${records.length} records as synced');
//   }
//
//   Future<void> markAsFailed(SyncRecord record, String error) async {
//     final db = await _database.database;
//
//     await db.update(
//       'sync_queue',
//       {
//         'status': 'failed',
//         'error': error,
//         'updated_at': DateTime.now().toIso8601String(),
//       },
//       where: 'id = ?',
//       whereArgs: [record.id],
//     );
//   }
//
//   Future<void> incrementRetryAttempts(List<SyncRecord> records) async {
//     final db = await _database.database;
//     final batch = db.batch();
//
//     for (final record in records) {
//       final newAttempts = record.attempts + 1;
//       final newStatus = newAttempts >= AppConstants.maxRetries ? 'failed' : 'pending';
//
//       batch.update(
//         'sync_queue',
//         {
//           'attempts': newAttempts,
//           'status': newStatus,
//           'updated_at': DateTime.now().toIso8601String(),
//         },
//         where: 'id = ?',
//         whereArgs: [record.id],
//       );
//     }
//
//     await batch.commit(noResult: true);
//   }
//
//   Future<int> getPendingCount() async {
//     final db = await _database.database;
//
//     final result = await db.rawQuery(
//         "SELECT COUNT(*) as count FROM sync_queue WHERE status = 'pending'"
//     );
//
//     return result.first['count'] as int? ?? 0;
//   }
//
//   Future<Map<String, int>> getPendingCountsByTable() async {
//     final db = await _database.database;
//
//     final result = await db.rawQuery('''
//       SELECT table_name, COUNT(*) as count
//       FROM sync_queue
//       WHERE status = 'pending'
//       GROUP BY table_name
//     ''');
//
//     return {
//       for (final row in result)
//         row['table_name'] as String: row['count'] as int
//     };
//   }
//
//   Future<void> clearFailedRecords() async {
//     final db = await _database.database;
//     await db.delete('sync_queue', where: "status = 'failed'");
//   }
//
//   Future<void> retryFailedRecords() async {
//     final db = await _database.database;
//
//     await db.update(
//       'sync_queue',
//       {
//         'status': 'pending',
//         'attempts': 0,
//         'error': null,
//         'updated_at': DateTime.now().toIso8601String(),
//       },
//       where: "status = 'failed'",
//     );
//   }
// }
//
// class SyncRecord {
//   final int id;
//   final String tableName;
//   final String recordId;
//   final String operation;
//   final Map<String, dynamic> data;
//   final int attempts;
//   final DateTime createdAt;
//
//   SyncRecord({
//     required this.id,
//     required this.tableName,
//     required this.recordId,
//     required this.operation,
//     required this.data,
//     required this.attempts,
//     required this.createdAt,
//   });
// }
// lib/core/sync/sync_queue.dart
// Updated with transaction support

import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:ukulima_mobile_v1/config/constants.dart';
import '../database/app_database.dart';
import '../utils/logger.dart';

class SyncQueue {
  final AppDatabase _database = AppDatabase();

  // Original method - gets its own connection
  Future<void> addToQueue({
    required String tableName,
    required String recordId,
    required String operation,
    required Map<String, dynamic> data,
  }) async {
    final db = await _database.database;

    await db.insert('sync_queue', {
      'table_name': tableName,
      'record_id': recordId,
      'operation': operation,
      'data': jsonEncode(data),
      'status': 'pending',
      'attempts': 0,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });

    Logger.info('Added to sync queue: $tableName - $operation');
  }

  // NEW: Transaction-aware method - uses existing transaction
  Future<void> addToQueueWithTransaction({
    required DatabaseExecutor txn,
    required String tableName,
    required String recordId,
    required String operation,
    required Map<String, dynamic> data,
  }) async {
    await txn.insert('sync_queue', {
      'table_name': tableName,
      'record_id': recordId,
      'operation': operation,
      'data': jsonEncode(data),
      'status': 'pending',
      'attempts': 0,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });

    Logger.info('Added to sync queue (in transaction): $tableName - $operation');
  }

  Future<List<SyncRecord>> getPendingRecords() async {
    final db = await _database.database;

    final result = await db.query(
      'sync_queue',
      where: "status = 'pending' AND attempts < ?",
      whereArgs: [AppConstants.maxRetries],
      // where: "status != ? AND attempts < ?",
      // whereArgs: ['pending',AppConstants.maxRetries],
      orderBy: 'created_at ASC',
      limit: AppConstants.syncBatchSize,
    );

    final allresult = await db.query('sync_queue');
    print('SyncQueue: ${allresult}');

    return result.map((row) => SyncRecord(
      id: row['id'] as int,
      tableName: row['table_name'] as String,
      recordId: row['record_id'] as String,
      operation: row['operation'] as String,
      data: jsonDecode(row['data'] as String) as Map<String, dynamic>,
      attempts: row['attempts'] as int,
      createdAt: DateTime.parse(row['created_at'] as String),
    )).toList();
  }

  Future<void> markAsSynced(List<SyncRecord> records) async {
    final db = await _database.database;
    final batch = db.batch();

    for (final record in records) {
      // batch.delete(
      //   'sync_queue',
      //   where: 'id = ?',
      //   whereArgs: [record.id],
      // );
      // instead of deleting, we could also update the status to 'synced' and keep a history
      // so below is an alternative to keep history of synced records
      batch.update(
        'sync_queue',
        {
          'status': 'synced-${record.attempts}', // e.g. 'synced-0', 'synced-1', etc.
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [record.id],
      );
    }

    await batch.commit(noResult: true);
    Logger.info('Marked ${records.length} records as synced');
  }

  Future<void> markAsFailed(SyncRecord record, String error) async {
    final db = await _database.database;

    await db.update(
      'sync_queue',
      {
        'status': 'failed',
        'error': error,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  Future<void> incrementRetryAttempts(List<SyncRecord> records) async {
    final db = await _database.database;
    final batch = db.batch();

    for (final record in records) {
      final newAttempts = record.attempts + 1;
      final newStatus = newAttempts >= AppConstants.maxRetries ? 'failed' : 'pending';

      batch.update(
        'sync_queue',
        {
          'attempts': newAttempts,
          'status': newStatus,
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [record.id],
      );
    }

    await batch.commit(noResult: true);
  }

  Future<int> getPendingCount() async {
    final db = await _database.database;

    final result = await db.rawQuery(
        "SELECT COUNT(*) as count FROM sync_queue WHERE status = 'pending'"
    );

    return result.first['count'] as int? ?? 0;
  }

  Future<Map<String, int>> getPendingCountsByTable() async {
    final db = await _database.database;

    final result = await db.rawQuery('''
      SELECT table_name, COUNT(*) as count 
      FROM sync_queue 
      WHERE status = 'pending'
      GROUP BY table_name
    ''');

    return {
      for (final row in result)
        row['table_name'] as String: row['count'] as int
    };
  }

  Future<void> clearFailedRecords() async {
    final db = await _database.database;
    await db.delete('sync_queue', where: "status = 'failed'");
  }

  Future<void> retryFailedRecords() async {
    final db = await _database.database;

    await db.update(
      'sync_queue',
      {
        'status': 'pending',
        'attempts': 0,
        'error': null,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: "status = 'failed'",
    );
  }
}

class SyncRecord {
  final int id;
  final String tableName;
  final String recordId;
  final String operation;
  final Map<String, dynamic> data;
  final int attempts;
  final DateTime createdAt;

  SyncRecord({
    required this.id,
    required this.tableName,
    required this.recordId,
    required this.operation,
    required this.data,
    required this.attempts,
    required this.createdAt,
  });
}