// lib/repositories/farmer_repository.dart
import '../core/network/api_client.dart';
import '../core/network/api_endpoints.dart';
import '../core/database/app_database.dart';
import '../core/sync/sync_queue.dart';
import '../models/farmer.dart';
import '../config/app_config.dart';
import '../core/utils/logger.dart';

class FarmerRepository {
  final ApiClient _apiClient = ApiClient();
  final AppDatabase _database = AppDatabase();
  final SyncQueue _syncQueue = SyncQueue();

  Future<List<Farmer>> getFarmers({int? locationId}) async {
    // Try to get from local database first
    final localFarmers = await _getLocalFarmers(locationId);

    // Return local data if offline or if we have data
    return localFarmers;
  }

  Future<List<Farmer>> _getLocalFarmers(int? locationId) async {
    final db = await _database.database;

    var query = 'SELECT * FROM farmers';
    final args = <dynamic>[];

    if (locationId != null) {
      query += ' WHERE locationId = ?';
      args.add(locationId);
    }

    query += ' ORDER BY createdAt DESC';

    final result = await db.rawQuery(query, args);
    return result.map((json) => Farmer.fromJson(json)).toList();
  }

  Future<List<Farmer>> searchFarmers(String query, {int? locationId}) async {
    final db = await _database.database;

    final sql = '''
      SELECT * FROM farmers 
      WHERE (firstName LIKE ? OR lastName LIKE ? OR code LIKE ? OR phone LIKE ?)
      ORDER BY createdAt DESC
      LIMIT 20
    ''';
    // ${locationId != null ? 'AND locationId = ?' : ''}

    // final args = ['%$query%', '%$query%', '%$query%', '%$query%'];
    final args = <dynamic>[
      '%$query%',
      '%$query%',
      '%$query%',
      '%$query%',
    ];
    // if (locationId != null) args.add(locationId /*as String*/);
    if (locationId != null) {
      // args.add(locationId); // ✅ correct type
      print('User LocationId');
    }

    final result = await db.rawQuery(sql, args);
    print('RESULT: ${result}');
    return result.map((json) => Farmer.fromJson(json)).toList();
  }

  Future<Farmer?> createFarmer(Farmer farmer) async {
    try {
      // Save locally first
      final db = await _database.database;

      final farmerData = farmer.toJson();
      farmerData['syncStatus'] = 'pending';
      farmerData['deviceId'] = AppConfig.deviceId;

      final id = await db.insert('farmers', farmerData);

      final createdFarmer = farmer.copyWith(id: id);

      // Add to sync queue
      await _syncQueue.addToQueue(
        tableName: 'farmers',
        recordId: id.toString(),
        operation: 'CREATE',
        data: createdFarmer.toJson(),
      );

      Logger.info('Farmer created locally: ${createdFarmer.fullName}');
      return createdFarmer;
    } catch (e) {
      Logger.error('Create farmer error', e);
      return null;
    }
  }

  Future<Farmer?> getFarmerById(int id) async {
    final db = await _database.database;

    final result = await db.query(
      'farmers',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isNotEmpty) {
      return Farmer.fromJson(result.first);
    }

    return null;
  }

  Future<bool> updateFarmer(Farmer farmer) async {
    try {
      final db = await _database.database;

      final farmerData = farmer.toJson();
      farmerData['syncStatus'] = 'pending';
      farmerData['updatedAt'] = DateTime.now().toIso8601String();

      await db.update(
        'farmers',
        farmerData,
        where: 'id = ?',
        whereArgs: [farmer.id],
      );

      await _syncQueue.addToQueue(
        tableName: 'farmers',
        recordId: farmer.id.toString(),
        operation: 'UPDATE',
        data: farmerData,
      );

      return true;
    } catch (e) {
      Logger.error('Update farmer error', e);
      return false;
    }
  }
}

extension FarmerCopyWith on Farmer {
  Farmer copyWith({
    int? id,
    String? firstName,
    String? lastName,
    String? code,
    String? phone,
    int? locationId,
    double? totalDebt,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? syncStatus,
    String? deviceId,
    String? syncError,
  }) {
    return Farmer(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      code: code ?? this.code,
      phone: phone ?? this.phone,
      locationId: locationId ?? this.locationId,
      totalDebt: totalDebt ?? this.totalDebt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      deviceId: deviceId ?? this.deviceId,
      syncError: syncError ?? this.syncError,
    );
  }
}