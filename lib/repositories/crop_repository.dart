// lib/repositories/crop_repository.dart
import 'package:ukulima_mobile_v1/models/crop.dart';

import '../core/database/app_database.dart';
import '../models/bale.dart';

class CropRepository {
  final AppDatabase _database = AppDatabase();

  Future<List<Crop>> searchCrops(String query) async {
    final db = await _database.database;

    final result = await db.rawQuery('''
      SELECT * FROM crops
      WHERE name LIKE ? OR code LIKE ?
      LIMIT 20
    ''', ['%$query%', '%$query%']);

    return result.map((e) => Crop.fromJson(e)).toList();
  }

  Future<List<Crop>> getCrops() async {
    final db = await _database.database;

    final result = await db.query('crops', orderBy: 'name ASC');
    return result.map((json) => Crop.fromJson(json)).toList();
  }

  Future<Crop?> getCropById(int id) async {
    final db = await _database.database;

    final result = await db.query(
      'crops',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isNotEmpty) {
      return Crop.fromJson(result.first);
    }
    return null;
  }

}