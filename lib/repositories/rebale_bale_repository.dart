// // lib/repositories/rebale_bale_repository.dart
// import '../core/database/app_database.dart';
// import '../core/sync/sync_queue.dart';
// import '../models/rebale_bale.dart';
// import '../config/app_config.dart';
// import '../core/utils/logger.dart';
//
// class RebaleBaleRepository {
//   final AppDatabase _database = AppDatabase();
//   final SyncQueue _syncQueue = SyncQueue();
//
//   // Transaction-aware method for batch creation
//   Future<void> createRebaleBalesWithTransaction({
//     required dynamic txn,
//     required int rebaleId,
//     required List<int> baleIds,
//   }) async {
//     for (final baleId in baleIds) {
//       await txn.insert('rebale_bales', {
//         'rebaleId': rebaleId,
//         'baleId': baleId,
//         'syncStatus': 'pending',
//         'deviceId': AppConfig.deviceId,
//         'createdAt': DateTime.now().toIso8601String(),
//         'updatedAt': DateTime.now().toIso8601String(),
//       });
//     }
//   }
//
//   Future<RebaleBale?> createRebaleBale(RebaleBale rebaleBale) async {
//     final db = await _database.database;
//
//     try {
//       final data = rebaleBale.toJson();
//       data.remove('id');
//       data['syncStatus'] = 'pending';
//       data['deviceId'] = AppConfig.deviceId;
//       data['createdAt'] = DateTime.now().toIso8601String();
//       data['updatedAt'] = DateTime.now().toIso8601String();
//
//       final id = await db.insert('rebale_bales', data);
//
//       // Add to sync queue
//       await _syncQueue.addToQueue(
//         tableName: 'rebale_bales',
//         recordId: id.toString(),
//         operation: 'CREATE',
//         data: {...data, 'id': id},
//       );
//
//       Logger.info('RebaleBale created: rebale=$rebaleId, bale=$baleId');
//       return RebaleBale(
//         id: id,
//         rebaleId: rebaleBale.rebaleId,
//         baleId: rebaleBale.baleId,
//         createdAt: rebaleBale.createdAt,
//         updatedAt: rebaleBale.updatedAt,
//         deviceId: rebaleBale.deviceId,
//       );
//     } catch (e) {
//       Logger.error('Create rebale bale error', e);
//       return null;
//     }
//   }
//
//   Future<List<int>> getBaleIdsByRebaleId(int rebaleId) async {
//     final db = await _database.database;
//
//     final result = await db.query(
//       'rebale_bales',
//       columns: ['baleId'],
//       where: 'rebaleId = ?',
//       whereArgs: [rebaleId],
//     );
//
//     return result.map((row) => row['baleId'] as int).toList();
//   }
//
//   Future<List<RebaleBale>> getRebaleBalesByRebaleId(int rebaleId) async {
//     final db = await _database.database;
//
//     final result = await db.query(
//       'rebale_bales',
//       where: 'rebaleId = ?',
//       whereArgs: [rebaleId],
//     );
//
//     return result.map((json) => RebaleBale.fromJson(json)).toList();
//   }
//
//   Future<void> deleteRebaleBalesByRebaleId(int rebaleId) async {
//     final db = await _database.database;
//
//     await db.delete(
//       'rebale_bales',
//       where: 'rebaleId = ?',
//       whereArgs: [rebaleId],
//     );
//
//     // Add to sync queue for deletion
//     await _syncQueue.addToQueue(
//       tableName: 'rebale_bales',
//       recordId: rebaleId.toString(),
//       operation: 'DELETE',
//       data: {'rebaleId': rebaleId},
//     );
//   }
//
//   Future<int> getPendingRebaleBalesCount() async {
//     final db = await _database.database;
//
//     final result = await db.rawQuery(
//         "SELECT COUNT(*) as count FROM rebale_bales WHERE syncStatus = 'pending'"
//     );
//
//     return result.first['count'] as int? ?? 0;
//   }
// }
// lib/repositories/rebale_bale_repository.dart
import '../core/database/app_database.dart';
import '../core/sync/sync_queue.dart';
import '../models/rebale_bale.dart';
import '../config/app_config.dart';
import '../core/utils/logger.dart';

class RebaleBaleRepository {
  final AppDatabase _database = AppDatabase();
  final SyncQueue _syncQueue = SyncQueue();

  // Transaction-aware method for batch creation
  Future<void> createRebaleBalesWithTransaction({
    required dynamic txn,
    required int rebaleId,
    required List<int> baleIds,
  }) async {
    for (final baleId in baleIds) {
      await txn.insert('rebale_bales', {
        'rebaleId': rebaleId,
        'baleId': baleId,
        'syncStatus': 'pending',
        'deviceId': AppConfig.deviceId,
        'createdAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      });
    }
  }

  Future<RebaleBale?> createRebaleBale(RebaleBale rebaleBale) async {
    final db = await _database.database;

    try {
      final data = rebaleBale.toJson();
      data.remove('id');
      data['syncStatus'] = 'pending';
      data['deviceId'] = AppConfig.deviceId;
      data['createdAt'] = DateTime.now().toIso8601String();
      data['updatedAt'] = DateTime.now().toIso8601String();

      final id = await db.insert('rebale_bales', data);

      // Add to sync queue
      await _syncQueue.addToQueue(
        tableName: 'rebale_bales',
        recordId: id.toString(),
        operation: 'CREATE',
        data: {...data, 'id': id},
      );

      // 🔥 FIX: Use the actual values from the object
      Logger.info('RebaleBale created: rebale=${rebaleBale.rebaleId}, bale=${rebaleBale.baleId}');

      return RebaleBale(
        id: id,
        rebaleId: rebaleBale.rebaleId,
        baleId: rebaleBale.baleId,
        createdAt: rebaleBale.createdAt,
        updatedAt: rebaleBale.updatedAt,
        deviceId: rebaleBale.deviceId,
      );
    } catch (e) {
      Logger.error('Create rebale bale error', e);
      return null;
    }
  }

  Future<List<int>> getBaleIdsByRebaleId(int rebaleId) async {
    final db = await _database.database;

    final result = await db.query(
      'rebale_bales',
      columns: ['baleId'],
      where: 'rebaleId = ?',
      whereArgs: [rebaleId],
    );

    return result.map((row) => row['baleId'] as int).toList();
  }

  Future<List<RebaleBale>> getRebaleBalesByRebaleId(int rebaleId) async {
    final db = await _database.database;

    final result = await db.query(
      'rebale_bales',
      where: 'rebaleId = ?',
      whereArgs: [rebaleId],
    );

    return result.map((json) => RebaleBale.fromJson(json)).toList();
  }

  Future<void> deleteRebaleBalesByRebaleId(int rebaleId) async {
    final db = await _database.database;

    await db.delete(
      'rebale_bales',
      where: 'rebaleId = ?',
      whereArgs: [rebaleId],
    );

    // Add to sync queue for deletion
    await _syncQueue.addToQueue(
      tableName: 'rebale_bales',
      recordId: rebaleId.toString(),
      operation: 'DELETE',
      data: {'rebaleId': rebaleId},
    );

    Logger.info('RebaleBale records deleted for rebale: $rebaleId');
  }

  Future<int> getPendingRebaleBalesCount() async {
    final db = await _database.database;

    final result = await db.rawQuery(
        "SELECT COUNT(*) as count FROM rebale_bales WHERE syncStatus = 'pending'"
    );

    return result.first['count'] as int? ?? 0;
  }
}