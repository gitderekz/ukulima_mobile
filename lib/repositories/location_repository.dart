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

  Future<String> getLocationName(int locationId) async {
    final db = await _database.database;
    final result = await db.query(
      'locations',
      columns: ['name'],
      where: 'id = ?',
      whereArgs: [locationId],
      limit: 1,
    );
    return result.isNotEmpty ? result.first['name'] as String? ?? 'N/A' : 'N/A';
  }

  Future<Map<String, String>> getLocationHierarchy(int locationId) async {
    final db = await _database.database;
    final result = <String, String>{};

    // Get the location
    var current = await db.query('locations', where: 'id = ?', whereArgs: [locationId], limit: 1);

    if (current.isNotEmpty) {
      final loc = current.first;
      result['name'] = loc['name'] as String? ?? 'N/A';
      result['type'] = loc['type'] as String? ?? '';

      // Walk up to find CPP and Zone
      var parentId = loc['parentId'] as int?;
      while (parentId != null) {
        final parent = await db.query('locations', where: 'id = ?', whereArgs: [parentId], limit: 1);
        if (parent.isEmpty) break;

        final type = parent.first['type'] as String? ?? '';
        final name = parent.first['name'] as String? ?? '';

        if (type == 'cpp' && !result.containsKey('cpp')) {
          result['cpp'] = name;
        }
        if (type == 'zone' && !result.containsKey('zone')) {
          result['zone'] = name;
        }

        parentId = parent.first['parentId'] as int?;
      }
    }

    return result;
  }
}