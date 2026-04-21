// lib/repositories/price_repository.dart
import '../core/database/app_database.dart';

class PriceRepository {
  final AppDatabase _database = AppDatabase();

  Future<double> getCurrentPrice(int cropId, int gradeId) async {
    final db = await _database.database;

    final result = await db.query(
      'crop_grade_prices',
      where: 'cropId = ? AND gradeId = ?',
      whereArgs: [cropId, gradeId],
      orderBy: 'effectiveDate DESC',
      limit: 1,
    );

    if (result.isNotEmpty) {
      // return result.first['price'] as double;
      return (result.first['price'] as num).toDouble();
    }
    return 0.0;
  }
}