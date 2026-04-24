// // lib/repositories/transport_rebale_repository.dart
// import '../core/database/app_database.dart';
// import '../core/sync/sync_queue.dart';
// import '../models/transport_rebale.dart';
// import '../config/app_config.dart';
// import '../core/utils/logger.dart';
//
// class TransportRebaleRepository {
//   final AppDatabase _database = AppDatabase();
//   final SyncQueue _syncQueue = SyncQueue();
//
//   // Transaction-aware method for batch creation
//   Future<void> createTransportRebalesWithTransaction({
//     required dynamic txn,
//     required int transportId,
//     required List<int> rebaleIds,
//   }) async {
//     for (final rebaleId in rebaleIds) {
//       await txn.insert('transport_rebales', {
//         'transportId': transportId,
//         'rebaleId': rebaleId,
//         'loadedAt': DateTime.now().toIso8601String(),
//         'syncStatus': 'pending',
//         'deviceId': AppConfig.deviceId,
//         'createdAt': DateTime.now().toIso8601String(),
//         'updatedAt': DateTime.now().toIso8601String(),
//       });
//     }
//   }
//
//   Future<TransportRebale?> createTransportRebale(TransportRebale transportRebale) async {
//     final db = await _database.database;
//
//     try {
//       final data = transportRebale.toJson();
//       data.remove('id');
//       data['syncStatus'] = 'pending';
//       data['deviceId'] = AppConfig.deviceId;
//       data['createdAt'] = DateTime.now().toIso8601String();
//       data['updatedAt'] = DateTime.now().toIso8601String();
//
//       final id = await db.insert('transport_rebales', data);
//
//       // Add to sync queue
//       await _syncQueue.addToQueue(
//         tableName: 'transport_rebales',
//         recordId: id.toString(),
//         operation: 'CREATE',
//         data: {...data, 'id': id},
//       );
//
//       Logger.info('TransportRebale created: transport=$transportId, rebale=$rebaleId');
//       return TransportRebale(
//         id: id,
//         transportId: transportRebale.transportId,
//         rebaleId: transportRebale.rebaleId,
//         loadedAt: transportRebale.loadedAt,
//         createdAt: transportRebale.createdAt,
//         updatedAt: transportRebale.updatedAt,
//         deviceId: transportRebale.deviceId,
//       );
//     } catch (e) {
//       Logger.error('Create transport rebale error', e);
//       return null;
//     }
//   }
//
//   Future<List<int>> getRebaleIdsByTransportId(int transportId) async {
//     final db = await _database.database;
//
//     final result = await db.query(
//       'transport_rebales',
//       columns: ['rebaleId'],
//       where: 'transportId = ?',
//       whereArgs: [transportId],
//     );
//
//     return result.map((row) => row['rebaleId'] as int).toList();
//   }
//
//   Future<List<TransportRebale>> getTransportRebalesByTransportId(int transportId) async {
//     final db = await _database.database;
//
//     final result = await db.query(
//       'transport_rebales',
//       where: 'transportId = ?',
//       whereArgs: [transportId],
//     );
//
//     return result.map((json) => TransportRebale.fromJson(json)).toList();
//   }
//
//   Future<int> getPendingTransportRebalesCount() async {
//     final db = await _database.database;
//
//     final result = await db.rawQuery(
//         "SELECT COUNT(*) as count FROM transport_rebales WHERE syncStatus = 'pending'"
//     );
//
//     return result.first['count'] as int? ?? 0;
//   }
// }
// lib/repositories/transport_rebale_repository.dart
import '../core/database/app_database.dart';
import '../core/sync/sync_queue.dart';
import '../models/transport_rebale.dart';
import '../config/app_config.dart';
import '../core/utils/logger.dart';

class TransportRebaleRepository {
  final AppDatabase _database = AppDatabase();
  final SyncQueue _syncQueue = SyncQueue();

  // Transaction-aware method for batch creation
  Future<void> createTransportRebalesWithTransaction({
    required dynamic txn,
    required int transportId,
    required List<int> rebaleIds,
  }) async {
    for (final rebaleId in rebaleIds) {
      await txn.insert('transport_rebales', {
        'transportId': transportId,
        'rebaleId': rebaleId,
        'loadedAt': DateTime.now().toIso8601String(),
        'syncStatus': 'pending',
        'deviceId': AppConfig.deviceId,
        'createdAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      });
    }
  }

  Future<TransportRebale?> createTransportRebale(TransportRebale transportRebale) async {
    final db = await _database.database;

    try {
      final data = transportRebale.toJson();
      data.remove('id');
      data['syncStatus'] = 'pending';
      data['deviceId'] = AppConfig.deviceId;
      data['createdAt'] = DateTime.now().toIso8601String();
      data['updatedAt'] = DateTime.now().toIso8601String();

      final id = await db.insert('transport_rebales', data);

      // Add to sync queue
      await _syncQueue.addToQueue(
        tableName: 'transport_rebales',
        recordId: id.toString(),
        operation: 'CREATE',
        data: {...data, 'id': id},
      );

      // 🔥 FIX: Use the actual values from the object
      Logger.info('TransportRebale created: transport=${transportRebale.transportId}, rebale=${transportRebale.rebaleId}');

      return TransportRebale(
        id: id,
        transportId: transportRebale.transportId,
        rebaleId: transportRebale.rebaleId,
        loadedAt: transportRebale.loadedAt,
        createdAt: transportRebale.createdAt,
        updatedAt: transportRebale.updatedAt,
        deviceId: transportRebale.deviceId,
      );
    } catch (e) {
      Logger.error('Create transport rebale error', e);
      return null;
    }
  }

  Future<List<int>> getRebaleIdsByTransportId(int transportId) async {
    final db = await _database.database;

    final result = await db.query(
      'transport_rebales',
      columns: ['rebaleId'],
      where: 'transportId = ?',
      whereArgs: [transportId],
    );

    return result.map((row) => row['rebaleId'] as int).toList();
  }

  Future<List<TransportRebale>> getTransportRebalesByTransportId(int transportId) async {
    final db = await _database.database;

    final result = await db.query(
      'transport_rebales',
      where: 'transportId = ?',
      whereArgs: [transportId],
    );

    return result.map((json) => TransportRebale.fromJson(json)).toList();
  }

  Future<void> deleteTransportRebalesByTransportId(int transportId) async {
    final db = await _database.database;

    await db.delete(
      'transport_rebales',
      where: 'transportId = ?',
      whereArgs: [transportId],
    );

    // Add to sync queue for deletion
    await _syncQueue.addToQueue(
      tableName: 'transport_rebales',
      recordId: transportId.toString(),
      operation: 'DELETE',
      data: {'transportId': transportId},
    );

    Logger.info('TransportRebale records deleted for transport: $transportId');
  }

  Future<int> getPendingTransportRebalesCount() async {
    final db = await _database.database;

    final result = await db.rawQuery(
        "SELECT COUNT(*) as count FROM transport_rebales WHERE syncStatus = 'pending'"
    );

    return result.first['count'] as int? ?? 0;
  }
}