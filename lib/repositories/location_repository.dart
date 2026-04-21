// lib/repositories/location_repository.dart
import '../core/database/app_database.dart';
import '../models/location.dart';

class LocationRepository {
  final AppDatabase _database = AppDatabase();

  Future<List<Location>> getLocations() async {
    final db = await _database.database;

    final result = await db.query('locations', orderBy: 'name ASC');
    return result.map((json) => Location.fromJson(json)).toList();
  }

  Future<Location?> getLocationById(int id) async {
    final db = await _database.database;

    final result = await db.query(
      'locations',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isNotEmpty) {
      return Location.fromJson(result.first);
    }
    return null;
  }
}