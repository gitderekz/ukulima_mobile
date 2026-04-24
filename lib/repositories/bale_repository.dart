// // lib/repositories/bale_repository.dart
// import '../core/database/app_database.dart';
// import '../models/bale.dart';
//
// class BaleRepository {
//   final AppDatabase _database = AppDatabase();
//
//   Future<List<Bale>> getAvailableBales() async {
//     final db = await _database.database;
//
//     final result = await db.query(
//       'bales',
//       where: "status = ?",
//       whereArgs: ['purchased'],
//       orderBy: 'createdAt DESC',
//     );
//
//     return result.map((json) => Bale.fromJson(json)).toList();
//   }
//
//   Future<List<Bale>> getBalesByPurchaseId(int purchaseId) async {
//     final db = await _database.database;
//
//     final result = await db.query(
//       'bales',
//       where: 'purchaseId = ?',
//       whereArgs: [purchaseId],
//     );
//
//     return result.map((json) => Bale.fromJson(json)).toList();
//   }
//
//   Future<void> updateBaleStatus(int id, String status) async {
//     final db = await _database.database;
//
//     await db.update(
//       'bales',
//       {
//         'status': status,
//         'syncStatus': 'pending',
//         'updatedAt': DateTime.now().toIso8601String(),
//       },
//       where: 'id = ?',
//       whereArgs: [id],
//     );
//   }
// }
// lib/repositories/bale_repository.dart
import '../core/database/app_database.dart';
import '../core/sync/sync_queue.dart';
import '../models/bale.dart';
import '../config/app_config.dart';
import '../core/utils/logger.dart';

class BaleRepository {
  final AppDatabase _database = AppDatabase();
  final SyncQueue _syncQueue = SyncQueue();

  Future<List<Bale>> getAvailableBales() async {
    final db = await _database.database;

    final result = await db.query(
      'bales',
      where: "status = ?",
      whereArgs: ['purchased'],
      orderBy: 'createdAt DESC',
    );

    return result.map((json) => Bale.fromJson(json)).toList();
  }

  Future<List<Bale>> getBalesByPurchaseId(int purchaseId) async {
    final db = await _database.database;

    final result = await db.query(
      'bales',
      where: 'purchaseId = ?',
      whereArgs: [purchaseId],
    );

    return result.map((json) => Bale.fromJson(json)).toList();
  }

  Future<Bale?> createBale(Bale bale) async {
    final db = await _database.database;

    try {
      final baleData = bale.toJson();
      baleData.remove('id');
      baleData['syncStatus'] = 'pending';
      baleData['deviceId'] = AppConfig.deviceId;
      baleData['createdAt'] = DateTime.now().toIso8601String();
      baleData['updatedAt'] = DateTime.now().toIso8601String();

      final id = await db.insert('bales', baleData);

      // Add to sync queue
      await _syncQueue.addToQueue(
        tableName: 'bales',
        recordId: id.toString(),
        operation: 'CREATE',
        data: {...baleData, 'id': id},
      );

      Logger.info('Bale created locally: ${bale.baleTag}');
      return Bale(
        id: id,
        baleTag: bale.baleTag,
        purchaseId: bale.purchaseId,
        cropId: bale.cropId,
        gradeId: bale.gradeId,
        mass: bale.mass,
        price: bale.price,
        totalAmount: bale.totalAmount,
        warehouseId: bale.warehouseId,
        status: bale.status,
        createdAt: bale.createdAt,
        updatedAt: bale.updatedAt,
        deviceId: bale.deviceId,
      );
    } catch (e) {
      Logger.error('Create bale error', e);
      return null;
    }
  }

  // Transaction-aware method for batch creation within purchase
  Future<void> createBalesWithTransaction({
    required dynamic txn,
    required List<Bale> bales,
    required int purchaseId,
  }) async {
    for (final bale in bales) {
      final baleData = bale.toJson();
      baleData.remove('id');
      baleData['purchaseId'] = purchaseId;
      baleData['syncStatus'] = 'pending';
      baleData['deviceId'] = AppConfig.deviceId;
      baleData['createdAt'] = DateTime.now().toIso8601String();
      baleData['updatedAt'] = DateTime.now().toIso8601String();

      await txn.insert('bales', baleData);
    }
  }

  Future<void> updateBaleStatus(int id, String status) async {
    final db = await _database.database;

    await db.update(
      'bales',
      {
        'status': status,
        'syncStatus': 'pending',
        'updatedAt': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );

    // Add to sync queue for status update
    await _syncQueue.addToQueue(
      tableName: 'bales',
      recordId: id.toString(),
      operation: 'UPDATE',
      data: {'id': id, 'status': status},
    );

    Logger.info('Bale status updated: $id -> $status');
  }

  Future<List<Bale>> getBalesByStatus(String status) async {
    final db = await _database.database;

    final result = await db.query(
      'bales',
      where: 'status = ?',
      whereArgs: [status],
      orderBy: 'createdAt DESC',
    );

    return result.map((json) => Bale.fromJson(json)).toList();
  }

  Future<int> getPendingBalesCount() async {
    final db = await _database.database;

    final result = await db.rawQuery(
        "SELECT COUNT(*) as count FROM bales WHERE syncStatus = 'pending'"
    );

    return result.first['count'] as int? ?? 0;
  }
}