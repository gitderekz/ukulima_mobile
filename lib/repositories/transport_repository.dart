// lib/repositories/transport_repository.dart
import '../core/database/app_database.dart';
import '../core/sync/sync_queue.dart';
import '../models/transport.dart';
import '../config/app_config.dart';
import '../core/utils/logger.dart';

class TransportRepository {
  final AppDatabase _database = AppDatabase();
  final SyncQueue _syncQueue = SyncQueue();

  Future<Transport?> createTransport(Transport transport, List<int?> rebaleIds) async {
    final db = await _database.database;

    try {
      // await db.transaction((txn) async {
      //   // Insert transport
      //   final transportData = transport.toJson();
      //   transportData['syncStatus'] = 'pending';
      //   transportData['deviceId'] = AppConfig.deviceId;
      //   transportData['createdAt'] = DateTime.now().toIso8601String();
      //   transportData['updatedAt'] = DateTime.now().toIso8601String();
      //
      //   final transportId = await txn.insert('transports', transportData);
      //
      //   // Insert transport-rebale associations
      //   for (final rebaleId in rebaleIds) {
      //     await txn.insert('transport_rebales', {
      //       'transportId': transportId,
      //       'rebaleId': rebaleId,
      //       'loadedAt': DateTime.now().toIso8601String(),
      //       'syncStatus': 'pending',
      //       'deviceId': AppConfig.deviceId,
      //       'createdAt': DateTime.now().toIso8601String(),
      //       'updatedAt': DateTime.now().toIso8601String(),
      //     });
      //
      //     // Update rebale status
      //     await txn.update(
      //       'rebales',
      //       {'status': 'transported', 'syncStatus': 'pending'},
      //       where: 'id = ?',
      //       whereArgs: [rebaleId],
      //     );
      //   }
      //
      //   // Add to sync queue
      //   await _syncQueue.addToQueue(
      //     tableName: 'transports',
      //     recordId: transportId.toString(),
      //     operation: 'CREATE',
      //     data: {...transportData, 'rebaleIds': rebaleIds},
      //   );
      // });
      Future<Transport?> createTransport(
          Transport transport,
          List<int?> rebaleIds,
          ) async {
        final db = await _database.database;

        int? transportId;
        late Map<String, dynamic> transportData;

        try {
          await db.transaction((txn) async {
            transportData = transport.toJson();
            transportData['syncStatus'] = 'pending';
            transportData['deviceId'] = AppConfig.deviceId;
            transportData['createdAt'] = DateTime.now().toIso8601String();
            transportData['updatedAt'] = DateTime.now().toIso8601String();

            transportId = await txn.insert('transports', transportData);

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

              await txn.update(
                'rebales',
                {'status': 'transported', 'syncStatus': 'pending'},
                where: 'id = ?',
                whereArgs: [rebaleId],
              );
            }
          });

          // ✅ NOW SAFE (outside transaction)
          await _syncQueue.addToQueue(
            tableName: 'transports',
            recordId: transportId.toString(),
            operation: 'CREATE',
            data: {...transportData, 'rebaleIds': rebaleIds},
          );

          Logger.info('Transport created locally: ${transport.receiptNumber}');
          return transport;
        } catch (e) {
          Logger.error('Create transport error', e);
          return null;
        }
      }

      Logger.info('Transport created locally: ${transport.receiptNumber}');
      return transport;
    } catch (e) {
      Logger.error('Create transport error', e);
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
}