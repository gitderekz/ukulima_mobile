// // lib/repositories/transport_repository.dart
// import '../core/database/app_database.dart';
// import '../core/sync/sync_queue.dart';
// import '../models/transport.dart';
// import '../config/app_config.dart';
// import '../core/utils/logger.dart';
//
// class TransportRepository {
//   final AppDatabase _database = AppDatabase();
//   final SyncQueue _syncQueue = SyncQueue();
//
//   Future<Transport?> createTransport(Transport transport, List<int?> rebaleIds) async {
//     final db = await _database.database;
//
//     try {
//       // await db.transaction((txn) async {
//       //   // Insert transport
//       //   final transportData = transport.toJson();
//       //   transportData['syncStatus'] = 'pending';
//       //   transportData['deviceId'] = AppConfig.deviceId;
//       //   transportData['createdAt'] = DateTime.now().toIso8601String();
//       //   transportData['updatedAt'] = DateTime.now().toIso8601String();
//       //
//       //   final transportId = await txn.insert('transports', transportData);
//       //
//       //   // Insert transport-rebale associations
//       //   for (final rebaleId in rebaleIds) {
//       //     await txn.insert('transport_rebales', {
//       //       'transportId': transportId,
//       //       'rebaleId': rebaleId,
//       //       'loadedAt': DateTime.now().toIso8601String(),
//       //       'syncStatus': 'pending',
//       //       'deviceId': AppConfig.deviceId,
//       //       'createdAt': DateTime.now().toIso8601String(),
//       //       'updatedAt': DateTime.now().toIso8601String(),
//       //     });
//       //
//       //     // Update rebale status
//       //     await txn.update(
//       //       'rebales',
//       //       {'status': 'transported', 'syncStatus': 'pending'},
//       //       where: 'id = ?',
//       //       whereArgs: [rebaleId],
//       //     );
//       //   }
//       //
//       //   // Add to sync queue
//       //   await _syncQueue.addToQueue(
//       //     tableName: 'transports',
//       //     recordId: transportId.toString(),
//       //     operation: 'CREATE',
//       //     data: {...transportData, 'rebaleIds': rebaleIds},
//       //   );
//       // });
//       Future<Transport?> createTransport(
//           Transport transport,
//           List<int?> rebaleIds,
//           ) async {
//         final db = await _database.database;
//
//         int? transportId;
//         late Map<String, dynamic> transportData;
//
//         try {
//           await db.transaction((txn) async {
//             transportData = transport.toJson();
//             transportData['syncStatus'] = 'pending';
//             transportData['deviceId'] = AppConfig.deviceId;
//             transportData['createdAt'] = DateTime.now().toIso8601String();
//             transportData['updatedAt'] = DateTime.now().toIso8601String();
//
//             transportId = await txn.insert('transports', transportData);
//
//             for (final rebaleId in rebaleIds) {
//               await txn.insert('transport_rebales', {
//                 'transportId': transportId,
//                 'rebaleId': rebaleId,
//                 'loadedAt': DateTime.now().toIso8601String(),
//                 'syncStatus': 'pending',
//                 'deviceId': AppConfig.deviceId,
//                 'createdAt': DateTime.now().toIso8601String(),
//                 'updatedAt': DateTime.now().toIso8601String(),
//               });
//
//               await txn.update(
//                 'rebales',
//                 {'status': 'transported', 'syncStatus': 'pending'},
//                 where: 'id = ?',
//                 whereArgs: [rebaleId],
//               );
//             }
//           });
//
//           // ✅ NOW SAFE (outside transaction)
//           await _syncQueue.addToQueue(
//             tableName: 'transports',
//             recordId: transportId.toString(),
//             operation: 'CREATE',
//             data: {...transportData, 'rebaleIds': rebaleIds},
//           );
//
//           Logger.info('Transport created locally: ${transport.receiptNumber}');
//           return transport;
//         } catch (e) {
//           Logger.error('Create transport error', e);
//           return null;
//         }
//       }
//
//       Logger.info('Transport created locally: ${transport.receiptNumber}');
//       return transport;
//     } catch (e) {
//       Logger.error('Create transport error', e);
//       return null;
//     }
//   }
//
//   Future<List<Transport>> getTransports({String? status}) async {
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
//       'SELECT * FROM transports $whereClause ORDER BY transportDate DESC',
//       whereArgs,
//     );
//
//     return result.map((json) => Transport.fromJson(json)).toList();
//   }
// }
// lib/repositories/transport_repository.dart
import 'package:ukulima_mobile_v1/models/rebale.dart';

import '../core/database/app_database.dart';
import '../core/sync/sync_queue.dart';
import '../models/transport.dart';
import '../config/app_config.dart';
import '../core/utils/logger.dart';
import '../core/utils/error_handler.dart';

class TransportRepository {
  final AppDatabase _database = AppDatabase();
  final SyncQueue _syncQueue = SyncQueue();

  // Future<Transport?> createTransport(Transport transport, List<int> rebaleIds) async {
  //   final db = await _database.database;
  //
  //   try {
  //     int? transportId;
  //     Map<String, dynamic>? transportData;
  //
  //     // ✅ Transaction - database operations only
  //     await db.transaction((txn) async {
  //       // Insert transport
  //       transportData = transport.toJson();
  //       transportData!.remove('id'); // Remove ID for auto-increment
  //       transportData!['syncStatus'] = 'pending';
  //       transportData!['deviceId'] = AppConfig.deviceId;
  //       transportData!['createdAt'] = DateTime.now().toIso8601String();
  //       transportData!['updatedAt'] = DateTime.now().toIso8601String();
  //
  //       transportId = await txn.insert('transports', transportData!);
  //
  //       // Insert transport-rebale associations
  //       for (final rebaleId in rebaleIds) {
  //         await txn.insert('transport_rebales', {
  //           'transportId': transportId,
  //           'rebaleId': rebaleId,
  //           'loadedAt': DateTime.now().toIso8601String(),
  //           'syncStatus': 'pending',
  //           'deviceId': AppConfig.deviceId,
  //           'createdAt': DateTime.now().toIso8601String(),
  //           'updatedAt': DateTime.now().toIso8601String(),
  //         });
  //
  //         // Update rebale status
  //         await txn.update(
  //           'rebales',
  //           {
  //             'status': 'transported',
  //             'syncStatus': 'pending',
  //             'updatedAt': DateTime.now().toIso8601String(),
  //           },
  //           where: 'id = ?',
  //           whereArgs: [rebaleId],
  //         );
  //       }
  //     });
  //
  //     // ✅ Add to sync queue AFTER transaction (safe!)
  //     await _syncQueue.addToQueue(
  //       tableName: 'transports',
  //       recordId: transportId.toString(),
  //       operation: 'CREATE',
  //       data: {
  //         ...transportData!,
  //         'id': transportId,
  //         'rebaleIds': rebaleIds,
  //       },
  //     );
  //
  //     Logger.info('Transport created locally: ${transport.receiptNumber}');
  //
  //     // Return transport with assigned ID
  //     return Transport(
  //       id: transportId,
  //       receiptNumber: transport.receiptNumber,
  //       rebaleId: transport.rebaleId,
  //       driverName: transport.driverName,
  //       driverPhone: transport.driverPhone,
  //       truckPlate1: transport.truckPlate1,
  //       truckPlate2: transport.truckPlate2,
  //       totalMass: transport.totalMass,
  //       totalAmount: transport.totalAmount,
  //       buyerId: transport.buyerId,
  //       warehouseId: transport.warehouseId,
  //       originLocationId: transport.originLocationId,
  //       destinationLocationId: transport.destinationLocationId,
  //       status: transport.status,
  //       transportDate: transport.transportDate,
  //       arrivalDate: transport.arrivalDate,
  //       createdAt: transport.createdAt,
  //       updatedAt: transport.updatedAt,
  //       deviceId: transport.deviceId,
  //     );
  //   } catch (e) {
  //     Logger.error('Create transport error', e);
  //     ErrorHandler.logError(e, null, screen: 'TransportRepository', action: 'createTransport');
  //     return null;
  //   }
  // }
// lib/repositories/transport_repository.dart
// Ensure method signature matches the call

  Future<Transport?> createTransport1(Transport transport, List<int> rebaleIds,) async {
    final db = await _database.database;

    try {
      int? transportId;
      Map<String, dynamic>? transportData;

      await db.transaction((txn) async {
        transportData = transport.toJson();
        transportData!.remove('id');
        transportData!['syncStatus'] = 'pending';
        transportData!['deviceId'] = AppConfig.deviceId;
        transportData!['createdAt'] = DateTime.now().toIso8601String();
        transportData!['updatedAt'] = DateTime.now().toIso8601String();

        transportId = await txn.insert('transports', transportData!);

        for (final rebaleId in rebaleIds) {
          await txn.insert('transport_rebales', {
            'transportId': transportId!,
            'rebaleId': rebaleId,
            'loadedAt': DateTime.now().toIso8601String(),
            'syncStatus': 'pending',
            'deviceId': AppConfig.deviceId,
            'createdAt': DateTime.now().toIso8601String(),
            'updatedAt': DateTime.now().toIso8601String(),
          });

          await txn.update(
            'rebales',
            {
              'status': 'transported',
              'syncStatus': 'pending',
              'updatedAt': DateTime.now().toIso8601String(),
            },
            where: 'id = ?',
            whereArgs: [rebaleId],
          );
        }
      });

      // Add to sync queue AFTER transaction
      await _syncQueue.addToQueue(
        tableName: 'transports',
        recordId: transportId!.toString(),
        operation: 'CREATE',
        data: {
          ...transportData!,
          'id': transportId,
          'rebaleIds': rebaleIds,
        },
      );

      Logger.info('Transport created locally: ${transport.receiptNumber}');

      return Transport(
        id: transportId!,
        receiptNumber: transport.receiptNumber,
        rebaleId: transport.rebaleId,
        driverName: transport.driverName,
        driverPhone: transport.driverPhone,
        truckPlate1: transport.truckPlate1,
        truckPlate2: transport.truckPlate2,
        totalMass: transport.totalMass,
        totalAmount: transport.totalAmount,
        buyerId: transport.buyerId,
        warehouseId: transport.warehouseId,
        originLocationId: transport.originLocationId,
        destinationLocationId: transport.destinationLocationId,
        status: transport.status,
        transportDate: transport.transportDate,
        arrivalDate: transport.arrivalDate,
        createdAt: transport.createdAt,
        updatedAt: transport.updatedAt,
        deviceId: transport.deviceId,
      );
    } catch (e) {
      Logger.error('Create transport error', e);
      ErrorHandler.logError(e, null, screen: 'TransportRepository', action: 'createTransport');
      return null;
    }
  }
// lib/repositories/transport_repository.dart
// Update to add junction records to sync queue

  Future<Transport?> createTransport2(Transport transport, List<int> rebaleIds,) async {
    final db = await _database.database;

    try {
      int? transportId;
      Map<String, dynamic>? transportData;
      final junctionSyncItems = <Map<String, dynamic>>[];

      await db.transaction((txn) async {
        transportData = transport.toJson();
        transportData!.remove('id');
        transportData!['syncStatus'] = 'pending';
        transportData!['deviceId'] = AppConfig.deviceId;
        transportData!['createdAt'] = DateTime.now().toIso8601String();
        transportData!['updatedAt'] = DateTime.now().toIso8601String();

        transportId = await txn.insert('transports', transportData!);

        for (final rebaleId in rebaleIds) {
          final now = DateTime.now().toIso8601String();

          await txn.insert('transport_rebales', {
            'transportId': transportId!,
            'rebaleId': rebaleId,
            'loadedAt': now,
            'syncStatus': 'pending',
            'deviceId': AppConfig.deviceId,
            'createdAt': now,
            'updatedAt': now,
          });

          // 🔥 Add junction record to sync queue items
          junctionSyncItems.add({
            'id': 0, // Will be generated by ID converter
            'transportId': transportId,
            'rebaleId': rebaleId,
            'loadedAt': now,
            'deviceId': AppConfig.deviceId,
          });

          await txn.update(
            'rebales',
            {
              'status': 'transported',
              'syncStatus': 'pending',
              'updatedAt': DateTime.now().toIso8601String(),
            },
            where: 'id = ?',
            whereArgs: [rebaleId],
          );
        }
      });

      // Add transport to sync queue
      await _syncQueue.addToQueue(
        tableName: 'transports',
        recordId: transportId!.toString(),
        operation: 'CREATE',
        data: {
          ...transportData!,
          'id': transportId!,
          'rebaleIds': rebaleIds,
        },
      );

      // 🔥 Add junction records to sync queue
      for (final item in junctionSyncItems) {
        await _syncQueue.addToQueue(
          tableName: 'transport_rebales',
          recordId: '${item['transportId']}-${item['rebaleId']}',
          operation: 'CREATE',
          data: item,
        );
      }

      Logger.info('Transport created with ${rebaleIds.length} rebales');

      return Transport(
        id: transportId!,
        receiptNumber: transport.receiptNumber,
        rebaleId: transport.rebaleId,
        driverName: transport.driverName,
        driverPhone: transport.driverPhone,
        truckPlate1: transport.truckPlate1,
        truckPlate2: transport.truckPlate2,
        totalMass: transport.totalMass,
        totalAmount: transport.totalAmount,
        buyerId: transport.buyerId,
        warehouseId: transport.warehouseId,
        originLocationId: transport.originLocationId,
        destinationLocationId: transport.destinationLocationId,
        status: transport.status,
        transportDate: transport.transportDate,
        arrivalDate: transport.arrivalDate,
        createdAt: transport.createdAt,
        updatedAt: transport.updatedAt,
        deviceId: transport.deviceId,
      );
    } catch (e) {
      Logger.error('Create transport error', e);
      ErrorHandler.logError(e, null, screen: 'TransportRepository', action: 'createTransport');
      return null;
    }
  }

  // lib/repositories/transport_repository.dart
// Fix: Capture the actual local ID from insert

  Future<Transport?> createTransport(
      Transport transport,
      List<int> rebaleIds,
      ) async {
    final db = await _database.database;

    try {
      int? transportId;
      Map<String, dynamic>? transportData;
      final junctionSyncItems = <Map<String, dynamic>>[];

      await db.transaction((txn) async {
        transportData = transport.toJson();
        transportData!.remove('id');
        transportData!['syncStatus'] = 'pending';
        transportData!['deviceId'] = AppConfig.deviceId;
        transportData!['createdAt'] = DateTime.now().toIso8601String();
        transportData!['updatedAt'] = DateTime.now().toIso8601String();

        transportId = await txn.insert('transports', transportData!);

        for (final rebaleId in rebaleIds) {
          final now = DateTime.now().toIso8601String();

          // 🔥 FIX: Capture the returned local ID from insert
          final junctionLocalId = await txn.insert('transport_rebales', {
            'transportId': transportId!,
            'rebaleId': rebaleId,
            'loadedAt': now,
            'syncStatus': 'pending',
            'deviceId': AppConfig.deviceId,
            'createdAt': now,
            'updatedAt': now,
          });

          // 🔥 FIX: Use the actual local ID
          junctionSyncItems.add({
            'id': junctionLocalId,  // ✅ Actual local ID from database
            'transportId': transportId!,
            'rebaleId': rebaleId,
            'loadedAt': now,
            'deviceId': AppConfig.deviceId,
          });

          await txn.update(
            'rebales',
            {
              'status': 'transported',
              'syncStatus': 'pending',
              'updatedAt': now,
            },
            where: 'id = ?',
            whereArgs: [rebaleId],
          );
        }
      });

      // Add transport to sync queue
      await _syncQueue.addToQueue(
        tableName: 'transports',
        recordId: transportId!.toString(),
        operation: 'CREATE',
        data: {
          ...transportData!,
          'id': transportId!,
          'rebaleIds': rebaleIds,
        },
      );

      // 🔥 FIX: Add junction records with ACTUAL local IDs
      for (final item in junctionSyncItems) {
        await _syncQueue.addToQueue(
          tableName: 'transport_rebales',
          recordId: item['id'].toString(),  // ✅ Actual local ID
          operation: 'CREATE',
          data: item,
        );
      }

      Logger.info('Transport created with ${rebaleIds.length} rebales');

      return Transport(
        id: transportId!,
        receiptNumber: transport.receiptNumber,
        rebaleId: transport.rebaleId,
        driverName: transport.driverName,
        driverPhone: transport.driverPhone,
        truckPlate1: transport.truckPlate1,
        truckPlate2: transport.truckPlate2,
        totalMass: transport.totalMass,
        totalAmount: transport.totalAmount,
        buyerId: transport.buyerId,
        warehouseId: transport.warehouseId,
        originLocationId: transport.originLocationId,
        destinationLocationId: transport.destinationLocationId,
        status: transport.status,
        transportDate: transport.transportDate,
        arrivalDate: transport.arrivalDate,
        createdAt: transport.createdAt,
        updatedAt: transport.updatedAt,
        deviceId: transport.deviceId,
      );
    } catch (e) {
      Logger.error('Create transport error', e);
      ErrorHandler.logError(e, null, screen: 'TransportRepository', action: 'createTransport');
      return null;
    }
  }

  Future<List<Transport>> getTransports({String? status}) async {
    final db = await _database.database;

    var whereClause = '';
    final whereArgs = <dynamic>[];

    if (status != null) {
      whereClause = 'WHERE status = ?';
      whereArgs.add(status);
    }

    final result = await db.rawQuery(
      'SELECT * FROM transports $whereClause ORDER BY transportDate DESC',
      whereArgs,
    );

    return result.map((json) => Transport.fromJson(json)).toList();
  }

  Future<Transport?> getTransportById(int id) async {
    final db = await _database.database;

    final result = await db.query(
      'transports',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isNotEmpty) {
      return Transport.fromJson(result.first);
    }

    return null;
  }

  Future<List<Rebale>> getTransportRebales1(int transportId) async {
    final db = await _database.database;

    final result = await db.rawQuery('''
      SELECT r.* FROM rebales r
      INNER JOIN transport_rebales tr ON r.id = tr.rebaleId
      WHERE tr.transportId = ?
    ''', [transportId]);

    return result.map((json) => Rebale.fromJson(json)).toList();
  }

  Future<List<Rebale>> getTransportRebales(int transportId) async {
    final db = await _database.database;

    final result = await db.rawQuery('''
    SELECT r.* FROM rebales r
    INNER JOIN transport_rebales tr ON r.id = tr.rebaleId
    WHERE tr.transportId = ?
  ''', [transportId]);

    final rebales = <Rebale>[];
    for (final json in result) {
      rebales.add(Rebale.fromJson(json));
    }
    return rebales;
  }

  Future<bool> updateTransportStatus(int id, String status, {DateTime? arrivalDate}) async {
    final db = await _database.database;

    try {
      final updates = <String, dynamic>{
        'status': status,
        'syncStatus': 'pending',
        'updatedAt': DateTime.now().toIso8601String(),
      };

      if (arrivalDate != null) {
        updates['arrivalDate'] = arrivalDate.toIso8601String();
      }

      await db.update(
        'transports',
        updates,
        where: 'id = ?',
        whereArgs: [id],
      );

      // If delivered, update all associated rebales
      if (status == 'delivered') {
        final rebaleIds = await db.rawQuery(
          'SELECT rebaleId FROM transport_rebales WHERE transportId = ?',
          [id],
        );

        for (final row in rebaleIds) {
          await db.update(
            'rebales',
            {
              'status': 'completed',
              'syncStatus': 'pending',
              'updatedAt': DateTime.now().toIso8601String(),
            },
            where: 'id = ?',
            whereArgs: [row['rebaleId']],
          );
        }
      }

      // Add to sync queue
      await _syncQueue.addToQueue(
        tableName: 'transports',
        recordId: id.toString(),
        operation: 'UPDATE',
        data: {'id': id, 'status': status},
      );

      return true;
    } catch (e) {
      Logger.error('Update transport status error', e);
      return false;
    }
  }
}