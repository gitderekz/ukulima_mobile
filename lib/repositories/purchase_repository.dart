// lib/repositories/purchase_repository.dart
import '../core/database/app_database.dart';
import '../core/sync/sync_queue.dart';
import '../models/purchase.dart';
import '../models/bale.dart';
import '../config/app_config.dart';
import '../core/utils/logger.dart';

class PurchaseRepository {
  final AppDatabase _database = AppDatabase();
  final SyncQueue _syncQueue = SyncQueue();

  Future<Purchase?> createPurchase(Purchase purchase, List<Bale> bales) async {
    final db = await _database.database;

    try {
      await db.transaction((txn) async {
        // Insert purchase
        final purchaseData = purchase.toJson();
        purchaseData['syncStatus'] = 'pending';
        purchaseData['deviceId'] = AppConfig.deviceId;
        purchaseData['createdAt'] = DateTime.now().toIso8601String();
        purchaseData['updatedAt'] = DateTime.now().toIso8601String();

        final purchaseId = await txn.insert('purchases', purchaseData);

        // Insert bales
        for (final bale in bales) {
          final baleData = bale.toJson();
          baleData['purchaseId'] = purchaseId;
          baleData['syncStatus'] = 'pending';
          baleData['deviceId'] = AppConfig.deviceId;
          baleData['createdAt'] = DateTime.now().toIso8601String();
          baleData['updatedAt'] = DateTime.now().toIso8601String();

          await txn.insert('bales', baleData);
        }

        // Add to sync queue
        await _syncQueue.addToQueue(
          tableName: 'purchases',
          recordId: purchaseId.toString(),
          operation: 'CREATE',
          data: {...purchaseData, 'bales': bales.map((b) => b.toJson()).toList()},
        );
      });

      Logger.info('Purchase created locally: ${purchase.receiptNumber}');
      return purchase;
    } catch (e) {
      Logger.error('Create purchase error', e);
      return null;
    }
  }

  Future<List<Purchase>> getPurchases({int? farmerId}) async {
    final db = await _database.database;

    var whereClause = '';
    final whereArgs = <dynamic>[];

    if (farmerId != null) {
      whereClause = 'WHERE farmerId = ?';
      whereArgs.add(farmerId);
    }

    final result = await db.rawQuery(
      'SELECT * FROM purchases $whereClause ORDER BY purchaseDate DESC',
      whereArgs,
    );

    return result.map((json) => Purchase.fromJson(json)).toList();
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

  Future<int> getPendingPurchasesCount() async {
    final db = await _database.database;

    final result = await db.rawQuery(
        "SELECT COUNT(*) as count FROM purchases WHERE syncStatus = 'pending'"
    );

    return result.first['count'] as int? ?? 0;
  }
}

