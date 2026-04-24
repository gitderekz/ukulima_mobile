// // lib/repositories/rebale_repository.dart
// import '../core/database/app_database.dart';
// import '../core/sync/sync_queue.dart';
// import '../models/rebale.dart';
// import '../config/app_config.dart';
// import '../core/utils/logger.dart';
//
// class RebaleRepository {
//   final AppDatabase _database = AppDatabase();
//   final SyncQueue _syncQueue = SyncQueue();
//
//   Future<Rebale?> createRebale(Rebale rebale, List<int> baleIds) async {
//     final db = await _database.database;
//
//     try {
//       final rebaleId = await db.transaction((txn) async {
//         // Insert rebale
//         final rebaleData = rebale.toJson();
//         rebaleData['syncStatus'] = 'pending';
//         rebaleData['deviceId'] = AppConfig.deviceId;
//         rebaleData['createdAt'] = DateTime.now().toIso8601String();
//         rebaleData['updatedAt'] = DateTime.now().toIso8601String();
//
//         final id = await txn.insert('rebales', rebaleData);
//
//         // Insert rebale-bale associations
//         for (final baleId in baleIds) {
//           await txn.insert('rebale_bales', {
//             'rebaleId': id,
//             'baleId': baleId,
//             'syncStatus': 'pending',
//             'deviceId': AppConfig.deviceId,
//             'createdAt': DateTime.now().toIso8601String(),
//             'updatedAt': DateTime.now().toIso8601String(),
//           });
//
//           // Update bale status
//           await txn.update(
//             'bales',
//             {'status': 'rebaled', 'syncStatus': 'pending'},
//             where: 'id = ?',
//             whereArgs: [baleId],
//           );
//         }
//         return id;
//       });
//       // Add to sync queue
//       await _syncQueue.addToQueue(
//         tableName: 'rebales',
//         recordId: rebaleId.toString(),
//         operation: 'CREATE',
//         data: {...rebale.toJson(), 'sourceBaleIds': baleIds},
//       );
//
//       Logger.info('Rebale created locally: ${rebale.rebaleTag}');
//       return rebale;
//     } catch (e) {
//       Logger.error('Create rebale error', e);
//       return null;
//     }
//   }
//
//   Future<void> createRebalesBatch(List<Rebale> rebales) async {
//     final db = await _database.database;
//
//     await db.transaction((txn) async {
//       for (final rebale in rebales) {
//         final data = rebale.toJson();
//         data['syncStatus'] = 'pending';
//         data['deviceId'] = AppConfig.deviceId;
//         data['createdAt'] = DateTime.now().toIso8601String();
//         data['updatedAt'] = DateTime.now().toIso8601String();
//
//         final rebaleId = await txn.insert('rebales', data);
//
//         if (rebale.sourceBaleIds != null) {
//           final ids = rebale.sourceBaleIds!.split(',').map(int.parse);
//
//           for (final baleId in ids) {
//             await txn.insert('rebale_bales', {
//               'rebaleId': rebaleId,
//               'baleId': baleId,
//               'syncStatus': 'pending',
//               'deviceId': AppConfig.deviceId,
//               'createdAt': DateTime.now().toIso8601String(),
//               'updatedAt': DateTime.now().toIso8601String(),
//             });
//
//             await txn.update(
//               'bales',
//               {'status': 'rebaled', 'syncStatus': 'pending'},
//               where: 'id = ?',
//               whereArgs: [baleId],
//             );
//           }
//         }
//       }
//     });
//
//     // Sync queue AFTER transaction
//     for (final rebale in rebales) {
//       await _syncQueue.addToQueue(
//         tableName: 'rebales',
//         recordId: rebale.id.toString(),
//         operation: 'CREATE',
//         data: rebale.toJson(),
//       );
//     }
//   }
//
//   Future<List<Rebale>> getRebales({String? status}) async {
//     final db = await _database.database;
//
//     var whereClause = '';
//     final whereArgs = <dynamic>[];
//
//     if (status != null) {
//       whereClause = 'WHERE status = ?';
//       whereArgs.add(status);
//     }
//
//     final result = await db.rawQuery(
//       'SELECT * FROM rebales $whereClause ORDER BY rebaleDate DESC',
//       whereArgs,
//     );
//
//     return result.map((json) => Rebale.fromJson(json)).toList();
//   }
//
//   Future<List<Rebale>> getAvailableRebales() async {
//     return getRebales(status: 'stored');
//   }
// }
// lib/repositories/rebale_repository.dart
import '../core/database/app_database.dart';
import '../core/sync/sync_queue.dart';
import '../models/rebale.dart';
import '../config/app_config.dart';
import '../core/utils/logger.dart';
import '../core/utils/error_handler.dart';

class RebaleRepository {
  final AppDatabase _database = AppDatabase();
  final SyncQueue _syncQueue = SyncQueue();

  Future<Rebale?> createRebale(Rebale rebale, List<int> baleIds) async {
    final db = await _database.database;

    try {
      int? rebaleId;
      Map<String, dynamic>? rebaleData;

      // ✅ Transaction - database operations only
      await db.transaction((txn) async {
        // Insert rebale
        rebaleData = rebale.toJson();
        rebaleData!.remove('id'); // Remove ID for auto-increment
        rebaleData!['syncStatus'] = 'pending';
        rebaleData!['deviceId'] = AppConfig.deviceId;
        rebaleData!['createdAt'] = DateTime.now().toIso8601String();
        rebaleData!['updatedAt'] = DateTime.now().toIso8601String();

        rebaleId = await txn.insert('rebales', rebaleData!);

        // Insert rebale-bale associations
        for (final baleId in baleIds) {
          await txn.insert('rebale_bales', {
            'rebaleId': rebaleId!,
            'baleId': baleId,
            'syncStatus': 'pending',
            'deviceId': AppConfig.deviceId,
            'createdAt': DateTime.now().toIso8601String(),
            'updatedAt': DateTime.now().toIso8601String(),
          });

          // Update bale status
          await txn.update(
            'bales',
            {'status': 'rebaled', 'syncStatus': 'pending', 'updatedAt': DateTime.now().toIso8601String()},
            where: 'id = ?',
            whereArgs: [baleId],
          );
        }
      });

      // ✅ Add to sync queue AFTER transaction (safe!)
      await _syncQueue.addToQueue(
        tableName: 'rebales',
        recordId: rebaleId!.toString(),
        operation: 'CREATE',
        data: {
          ...rebaleData!,
          'id': rebaleId,
          'sourceBaleIds': baleIds,
        },
      );

      Logger.info('Rebale created locally: ${rebale.rebaleTag}');

      // Return rebale with assigned ID
      return Rebale(
        id: rebaleId!,
        rebaleTag: rebale.rebaleTag,
        receiptNumber: rebale.receiptNumber,
        cropId: rebale.cropId,
        gradeId: rebale.gradeId,
        totalMass: rebale.totalMass,
        price: rebale.price,
        totalAmount: rebale.totalAmount,
        warehouseId: rebale.warehouseId,
        buyerId: rebale.buyerId,
        sourceBaleIds: rebale.sourceBaleIds,
        rebaleDate: rebale.rebaleDate,
        status: rebale.status,
        createdAt: rebale.createdAt,
        updatedAt: rebale.updatedAt,
        deviceId: rebale.deviceId,
      );
    } catch (e) {
      Logger.error('Create rebale error', e);
      ErrorHandler.logError(e, null, screen: 'RebaleRepository', action: 'createRebale');
      return null;
    }
  }

  Future<List<Rebale>?> createRebalesBatch1(List<Rebale> rebales, List<List<int>> baleIdsList) async {
    final db = await _database.database;

    try {
      final createdRebales = <Rebale>[];
      final syncQueueItems = <Map<String, dynamic>>[];

      await db.transaction((txn) async {
        for (int i = 0; i < rebales.length; i++) {
          final rebale = rebales[i];
          final baleIds = baleIdsList[i];

          final data = rebale.toJson();
          data.remove('id');
          data['syncStatus'] = 'pending';
          data['deviceId'] = AppConfig.deviceId;
          data['createdAt'] = DateTime.now().toIso8601String();
          data['updatedAt'] = DateTime.now().toIso8601String();

          final rebaleId = await txn.insert('rebales', data);

          // Store for sync queue later
          syncQueueItems.add({
            'id': rebaleId,
            'data': {...data, 'id': rebaleId, 'sourceBaleIds': baleIds},
          });

          // Create rebale object with ID
          createdRebales.add(Rebale(
            id: rebaleId,
            rebaleTag: rebale.rebaleTag,
            receiptNumber: rebale.receiptNumber,
            cropId: rebale.cropId,
            gradeId: rebale.gradeId,
            totalMass: rebale.totalMass,
            price: rebale.price,
            totalAmount: rebale.totalAmount,
            warehouseId: rebale.warehouseId,
            buyerId: rebale.buyerId,
            sourceBaleIds: rebale.sourceBaleIds,
            rebaleDate: rebale.rebaleDate,
            status: rebale.status,
            createdAt: rebale.createdAt,
            updatedAt: rebale.updatedAt,
            deviceId: rebale.deviceId,
          ));

          // Insert associations and update bales
          for (final baleId in baleIds) {
            await txn.insert('rebale_bales', {
              'rebaleId': rebaleId,
              'baleId': baleId,
              'syncStatus': 'pending',
              'deviceId': AppConfig.deviceId,
              'createdAt': DateTime.now().toIso8601String(),
              'updatedAt': DateTime.now().toIso8601String(),
            });

            await txn.update(
              'bales',
              {'status': 'rebaled', 'syncStatus': 'pending', 'updatedAt': DateTime.now().toIso8601String()},
              where: 'id = ?',
              whereArgs: [baleId],
            );
          }
        }
      });

      // ✅ Add to sync queue AFTER transaction
      for (final item in syncQueueItems) {
        await _syncQueue.addToQueue(
          tableName: 'rebales',
          recordId: item['id'].toString(),
          operation: 'CREATE',
          data: item['data'],
        );
      }

      Logger.info('Batch rebales created: ${createdRebales.length}');
      return createdRebales;
    } catch (e) {
      Logger.error('Create rebales batch error', e);
      ErrorHandler.logError(e, null, screen: 'RebaleRepository', action: 'createRebalesBatch');
      return null;
    }
  }

  // lib/repositories/rebale_repository.dart
// Updated batch method to accept both lists
  Future<List<Rebale>?> createRebalesBatch2(List<Rebale> rebales, List<List<int>> baleIdsList,) async {
    final db = await _database.database;

    try {
      final createdRebales = <Rebale>[];
      final syncQueueItems = <Map<String, dynamic>>[];

      await db.transaction((txn) async {
        for (int i = 0; i < rebales.length; i++) {
          final rebale = rebales[i];
          final baleIds = baleIdsList[i];

          final data = rebale.toJson();
          data.remove('id');
          data['syncStatus'] = 'pending';
          data['deviceId'] = AppConfig.deviceId;
          data['createdAt'] = DateTime.now().toIso8601String();
          data['updatedAt'] = DateTime.now().toIso8601String();

          final rebaleId = await txn.insert('rebales', data);

          // Store for sync queue later
          syncQueueItems.add({
            'id': rebaleId,
            'data': {...data, 'id': rebaleId, 'sourceBaleIds': baleIds},
          });

          // Create rebale object with ID
          createdRebales.add(Rebale(
            id: rebaleId,
            rebaleTag: rebale.rebaleTag,
            receiptNumber: rebale.receiptNumber,
            cropId: rebale.cropId,
            gradeId: rebale.gradeId,
            totalMass: rebale.totalMass,
            price: rebale.price,
            totalAmount: rebale.totalAmount,
            warehouseId: rebale.warehouseId,
            buyerId: rebale.buyerId,
            sourceBaleIds: baleIds.isNotEmpty ? baleIds.join(',') : null,
            rebaleDate: rebale.rebaleDate,
            status: rebale.status,
            createdAt: rebale.createdAt,
            updatedAt: rebale.updatedAt,
            deviceId: rebale.deviceId,
          ));

          // Insert associations and update bales
          for (final baleId in baleIds) {
            await txn.insert('rebale_bales', {
              'rebaleId': rebaleId,
              'baleId': baleId,
              'syncStatus': 'pending',
              'deviceId': AppConfig.deviceId,
              'createdAt': DateTime.now().toIso8601String(),
              'updatedAt': DateTime.now().toIso8601String(),
            });

            await txn.update(
              'bales',
              {
                'status': 'rebaled',
                'syncStatus': 'pending',
                'updatedAt': DateTime.now().toIso8601String(),
              },
              where: 'id = ?',
              whereArgs: [baleId],
            );
          }
        }
      });

      // Add to sync queue AFTER transaction
      for (final item in syncQueueItems) {
        await _syncQueue.addToQueue(
          tableName: 'rebales',
          recordId: item['id'].toString(),
          operation: 'CREATE',
          data: item['data'],
        );
      }

      Logger.info('Batch created ${createdRebales.length} rebales');
      return createdRebales;
    } catch (e) {
      Logger.error('Create rebales batch error', e);
      ErrorHandler.logError(e, null, screen: 'RebaleRepository', action: 'createRebalesBatch');
      return null;
    }
  }

  // lib/repositories/rebale_repository.dart
// Update the batch creation to add junction records to sync queue
  Future<List<Rebale>?> createRebalesBatch3(List<Rebale> rebales, List<List<int>> baleIdsList,) async {
    final db = await _database.database;

    try {
      final createdRebales = <Rebale>[];
      final syncQueueItems = <Map<String, dynamic>>[];
      final junctionSyncItems = <Map<String, dynamic>>[];

      await db.transaction((txn) async {
        for (int i = 0; i < rebales.length; i++) {
          final rebale = rebales[i];
          final baleIds = baleIdsList[i];

          final data = rebale.toJson();
          data.remove('id');
          data['syncStatus'] = 'pending';
          data['deviceId'] = AppConfig.deviceId;
          data['createdAt'] = DateTime.now().toIso8601String();
          data['updatedAt'] = DateTime.now().toIso8601String();

          final rebaleId = await txn.insert('rebales', data);

          // Store rebale for sync queue
          syncQueueItems.add({
            'id': rebaleId,
            'data': {...data, 'id': rebaleId, 'sourceBaleIds': baleIds},
          });

          createdRebales.add(Rebale(
            id: rebaleId,
            rebaleTag: rebale.rebaleTag,
            receiptNumber: rebale.receiptNumber,
            cropId: rebale.cropId,
            gradeId: rebale.gradeId,
            totalMass: rebale.totalMass,
            price: rebale.price,
            totalAmount: rebale.totalAmount,
            warehouseId: rebale.warehouseId,
            buyerId: rebale.buyerId,
            sourceBaleIds: baleIds.isNotEmpty ? baleIds.join(',') : null,
            rebaleDate: rebale.rebaleDate,
            status: rebale.status,
            createdAt: rebale.createdAt,
            updatedAt: rebale.updatedAt,
            deviceId: rebale.deviceId,
          ));

          // Insert associations and update bales
          for (final baleId in baleIds) {
            await txn.insert('rebale_bales', {
              'rebaleId': rebaleId,
              'baleId': baleId,
              'syncStatus': 'pending',
              'deviceId': AppConfig.deviceId,
              'createdAt': DateTime.now().toIso8601String(),
              'updatedAt': DateTime.now().toIso8601String(),
            });

            // 🔥 Add junction record to sync queue items
            junctionSyncItems.add({
              'id': 0, // Will be generated by ID converter
              'rebaleId': rebaleId,
              'baleId': baleId,
              'deviceId': AppConfig.deviceId,
            });

            await txn.update(
              'bales',
              {
                'status': 'rebaled',
                'syncStatus': 'pending',
                'updatedAt': DateTime.now().toIso8601String(),
              },
              where: 'id = ?',
              whereArgs: [baleId],
            );
          }
        }
      });

      // Add rebales to sync queue
      for (final item in syncQueueItems) {
        await _syncQueue.addToQueue(
          tableName: 'rebales',
          recordId: item['id'].toString(),
          operation: 'CREATE',
          data: item['data'],
        );
      }

      // 🔥 Add junction records to sync queue
      for (final item in junctionSyncItems) {
        await _syncQueue.addToQueue(
          tableName: 'rebale_bales',
          recordId: '${item['rebaleId']}-${item['baleId']}',
          operation: 'CREATE',
          data: item,
        );
      }

      Logger.info('Batch created ${createdRebales.length} rebales with ${junctionSyncItems.length} bale associations');
      return createdRebales;
    } catch (e) {
      Logger.error('Create rebales batch error', e);
      ErrorHandler.logError(e, null, screen: 'RebaleRepository', action: 'createRebalesBatch');
      return null;
    }
  }

  // lib/repositories/rebale_repository.dart
// Fix: Capture the actual local ID from insert

  Future<List<Rebale>?> createRebalesBatch(
      List<Rebale> rebales,
      List<List<int>> baleIdsList,
      ) async {
    final db = await _database.database;

    try {
      final createdRebales = <Rebale>[];
      final syncQueueItems = <Map<String, dynamic>>[];
      final junctionSyncItems = <Map<String, dynamic>>[];

      await db.transaction((txn) async {
        for (int i = 0; i < rebales.length; i++) {
          final rebale = rebales[i];
          final baleIds = baleIdsList[i];

          final data = rebale.toJson();
          data.remove('id');
          data['syncStatus'] = 'pending';
          data['deviceId'] = AppConfig.deviceId;
          data['createdAt'] = DateTime.now().toIso8601String();
          data['updatedAt'] = DateTime.now().toIso8601String();

          final rebaleId = await txn.insert('rebales', data);

          syncQueueItems.add({
            'id': rebaleId,
            'data': {...data, 'id': rebaleId, 'sourceBaleIds': baleIds},
          });

          createdRebales.add(Rebale(
            id: rebaleId,
            rebaleTag: rebale.rebaleTag,
            receiptNumber: rebale.receiptNumber,
            cropId: rebale.cropId,
            gradeId: rebale.gradeId,
            totalMass: rebale.totalMass,
            price: rebale.price,
            totalAmount: rebale.totalAmount,
            warehouseId: rebale.warehouseId,
            buyerId: rebale.buyerId,
            sourceBaleIds: baleIds.isNotEmpty ? baleIds.join(',') : null,
            rebaleDate: rebale.rebaleDate,
            status: rebale.status,
            createdAt: rebale.createdAt,
            updatedAt: rebale.updatedAt,
            deviceId: rebale.deviceId,
          ));

          for (final baleId in baleIds) {
            // 🔥 FIX: Capture the returned local ID from insert
            final junctionLocalId = await txn.insert('rebale_bales', {
              'rebaleId': rebaleId,
              'baleId': baleId,
              'syncStatus': 'pending',
              'deviceId': AppConfig.deviceId,
              'createdAt': DateTime.now().toIso8601String(),
              'updatedAt': DateTime.now().toIso8601String(),
            });

            // 🔥 FIX: Use the actual local ID
            junctionSyncItems.add({
              'id': junctionLocalId,  // ✅ Actual local ID from database
              'rebaleId': rebaleId,
              'baleId': baleId,
              'deviceId': AppConfig.deviceId,
            });

            await txn.update(
              'bales',
              {
                'status': 'rebaled',
                'syncStatus': 'pending',
                'updatedAt': DateTime.now().toIso8601String(),
              },
              where: 'id = ?',
              whereArgs: [baleId],
            );
          }
        }
      });

      // Add rebales to sync queue
      for (final item in syncQueueItems) {
        await _syncQueue.addToQueue(
          tableName: 'rebales',
          recordId: item['id'].toString(),
          operation: 'CREATE',
          data: item['data'],
        );
      }

      // 🔥 FIX: Add junction records with ACTUAL local IDs
      for (final item in junctionSyncItems) {
        await _syncQueue.addToQueue(
          tableName: 'rebale_bales',
          recordId: item['id'].toString(),  // ✅ Actual local ID
          operation: 'CREATE',
          data: item,
        );
      }

      Logger.info('Batch created ${createdRebales.length} rebales with ${junctionSyncItems.length} bale associations');
      return createdRebales;
    } catch (e) {
      Logger.error('Create rebales batch error', e);
      ErrorHandler.logError(e, null, screen: 'RebaleRepository', action: 'createRebalesBatch');
      return null;
    }
  }

  Future<List<Rebale>> getRebales({String? status}) async {
    final db = await _database.database;

    var whereClause = '';
    final whereArgs = <dynamic>[];

    if (status != null) {
      whereClause = 'WHERE status = ?';
      whereArgs.add(status);
    }

    final result = await db.rawQuery(
      'SELECT * FROM rebales $whereClause ORDER BY rebaleDate DESC',
      whereArgs,
    );

    return result.map((json) => Rebale.fromJson(json)).toList();
  }

  Future<List<Rebale>> getAvailableRebales() async {
    return getRebales(status: 'stored');
  }

  Future<Rebale?> getRebaleById(int id) async {
    final db = await _database.database;

    final result = await db.query(
      'rebales',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isNotEmpty) {
      return Rebale.fromJson(result.first);
    }

    return null;
  }

  Future<bool> updateRebaleStatus(int id, String status) async {
    final db = await _database.database;

    try {
      await db.update(
        'rebales',
        {
          'status': status,
          'syncStatus': 'pending',
          'updatedAt': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [id],
      );

      // Add to sync queue
      await _syncQueue.addToQueue(
        tableName: 'rebales',
        recordId: id.toString(),
        operation: 'UPDATE',
        data: {'id': id, 'status': status},
      );

      return true;
    } catch (e) {
      Logger.error('Update rebale status error', e);
      return false;
    }
  }
}