// lib/repositories/bale_repository.dart
import '../core/database/app_database.dart';
import '../models/bale.dart';

class BaleRepository {
  final AppDatabase _database = AppDatabase();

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
  }
}