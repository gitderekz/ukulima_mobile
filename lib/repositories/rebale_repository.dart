// lib/repositories/rebale_repository.dart
import '../core/database/app_database.dart';
import '../core/sync/sync_queue.dart';
import '../models/rebale.dart';
import '../config/app_config.dart';
import '../core/utils/logger.dart';

class RebaleRepository {
  final AppDatabase _database = AppDatabase();
  final SyncQueue _syncQueue = SyncQueue();

  Future<Rebale?> createRebale(Rebale rebale, List<int> baleIds) async {
    final db = await _database.database;

    try {
      final rebaleId = await db.transaction((txn) async {
        // Insert rebale
        final rebaleData = rebale.toJson();
        rebaleData['syncStatus'] = 'pending';
        rebaleData['deviceId'] = AppConfig.deviceId;
        rebaleData['createdAt'] = DateTime.now().toIso8601String();
        rebaleData['updatedAt'] = DateTime.now().toIso8601String();

        final id = await txn.insert('rebales', rebaleData);

        // Insert rebale-bale associations
        for (final baleId in baleIds) {
          await txn.insert('rebale_bales', {
            'rebaleId': id,
            'baleId': baleId,
            'syncStatus': 'pending',
            'deviceId': AppConfig.deviceId,
            'createdAt': DateTime.now().toIso8601String(),
            'updatedAt': DateTime.now().toIso8601String(),
          });

          // Update bale status
          await txn.update(
            'bales',
            {'status': 'rebaled', 'syncStatus': 'pending'},
            where: 'id = ?',
            whereArgs: [baleId],
          );
        }
        return id;
      });
      // Add to sync queue
      await _syncQueue.addToQueue(
        tableName: 'rebales',
        recordId: rebaleId.toString(),
        operation: 'CREATE',
        data: {...rebale.toJson(), 'sourceBaleIds': baleIds},
      );

      Logger.info('Rebale created locally: ${rebale.rebaleTag}');
      return rebale;
    } catch (e) {
      Logger.error('Create rebale error', e);
      return null;
    }
  }

  Future<void> createRebalesBatch(List<Rebale> rebales) async {
    final db = await _database.database;

    await db.transaction((txn) async {
      for (final rebale in rebales) {
        final data = rebale.toJson();
        data['syncStatus'] = 'pending';
        data['deviceId'] = AppConfig.deviceId;
        data['createdAt'] = DateTime.now().toIso8601String();
        data['updatedAt'] = DateTime.now().toIso8601String();

        final rebaleId = await txn.insert('rebales', data);

        if (rebale.sourceBaleIds != null) {
          final ids = rebale.sourceBaleIds!.split(',').map(int.parse);

          for (final baleId in ids) {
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
              {'status': 'rebaled', 'syncStatus': 'pending'},
              where: 'id = ?',
              whereArgs: [baleId],
            );
          }
        }
      }
    });

    // Sync queue AFTER transaction
    for (final rebale in rebales) {
      await _syncQueue.addToQueue(
        tableName: 'rebales',
        recordId: rebale.id.toString(),
        operation: 'CREATE',
        data: rebale.toJson(),
      );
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
}