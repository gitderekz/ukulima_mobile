// lib/core/sync/sync_service.dart
import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import '../database/app_database.dart';
import '../network/api_client.dart';
import '../utils/device_id.dart';
import 'id_converter.dart';
import 'sync_queue.dart';

class SyncService {
  final ApiClient _apiClient = ApiClient();
  final AppDatabase _database = AppDatabase();
  final SyncQueue _syncQueue = SyncQueue();

  String get deviceId => DeviceId.get();

  // Download reference data from server
  Future<SyncResult> downloadReferenceData() async {
    try {
      final response = await _apiClient.post('/sync/download', {
        'userId': await _getCurrentUserId(),
        'locationId': await _getUserLocationId(),
      });

      if (response['success'] == true) {
        final data = response['data'];
        print('Downloaded data: ${data.keys}');
        final db = await _database.database;

        await db.transaction((txn) async {
          // Clear and insert reference tables
          await _replaceTable(txn, 'locations', data['locations']);
          await _replaceTable(txn, 'warehouses', data['warehouses']);
          await _replaceTable(txn, 'crops', data['crops']);
          await _replaceTable(txn, 'grades', data['grades']);
          await _replaceTable(txn, 'crop_grade_prices', data['crop_grade_prices']);
          await _replaceTable(txn, 'farmers', data['farmers']);
          // await _replaceTable(txn, 'farmer_loans', data['farmerLoans']);
        });
        print('IMEFIKA 1');

        return SyncResult.success(data);
      }

      return SyncResult.failure(response['message'] ?? 'Download failed');
    } catch (e) {
      return SyncResult.failure(e.toString());
    }
  }

  // Upload pending records to server
  Future<SyncResult> uploadPendingRecords() async {
    print('Uploading pending records...');
    final pendingRecords = await _syncQueue.getPendingRecords();
    print('Pending records count: ${pendingRecords.length}');

    if (pendingRecords.isEmpty) {
      return SyncResult.success({'message': 'No pending records'});
    }

    final uploadData = _prepareUploadData(pendingRecords);

    try {
      final response = await _apiClient.post('/sync/upload', uploadData);

      if (response['success'] == true) {
        await _syncQueue.markAsSynced(pendingRecords);
        return SyncResult.success(response['summary']);
      }

      return SyncResult.failure(response['message'] ?? 'Upload failed');
    } catch (e) {
      await _syncQueue.incrementRetryAttempts(pendingRecords);
      return SyncResult.failure(e.toString());
    }
  }

  Map<String, dynamic> _prepareUploadData(List<SyncRecord> records) {
    final uploadData = <String, List<Map<String, dynamic>>>{
      'purchases': [],
      'bales': [],
      'rebales': [],
      'transports': [],
      'farmerLoans': [],
      'loanDeductions': [],
    };

    for (final record in records) {
      final convertedData = IdConverter.toGlobalId(
        record.data,
        record.tableName,
        deviceId,
      );

      uploadData[record.tableName]?.add(convertedData);
    }

    return {
      'userId': _getCurrentUserIdSync(),
      ...uploadData,
    };
  }

  // Future<void> _replaceTable(Database txn, String table, List<dynamic> data) async {
  //   await txn.delete(table);
  //
  //   for (final row in data) {
  //     final columns = (row as Map<String, dynamic>).keys.join(', ');
  //     final placeholders = List.filled(row.keys.length, '?').join(', ');
  //     final values = row.values.toList();
  //
  //     await txn.rawInsert(
  //       'INSERT INTO $table ($columns) VALUES ($placeholders)',
  //       values,
  //     );
  //   }
  // }
  // Update the _replaceTable method in SyncService

  Future<void> _replaceTable(DatabaseExecutor txn, String table, List<dynamic> data) async {
    await txn.delete(table);

    for (final row in data) {
      final map = row as Map<String, dynamic>;
      final columns = map.keys.join(', ');
      final placeholders = List.filled(map.keys.length, '?').join(', ');
      final values = map.values.toList();

      await txn.rawInsert(
        'INSERT OR REPLACE INTO $table ($columns) VALUES ($placeholders)',
        values,
      );
    }
  }

  Future<int> _getCurrentUserId() async {
    final db = await _database.database;
    final result = await db.query(
      'users',
      columns: ['id'],
      where: 'isLoggedIn = ?',
      whereArgs: [1],
      limit: 1,
    );
    return result.first['id'] as int;
  }

  int _getCurrentUserIdSync() {
    // Synchronous version for queue preparation
    return 1; // Placeholder
  }

  Future<int> _getUserLocationId() async {
    final db = await _database.database;
    final result = await db.query(
      'users',
      columns: ['locationId'],
      where: 'isLoggedIn = ?',
      whereArgs: [1],
      limit: 1,
    );
    return result.first['locationId'] as int? ?? 1;
  }

  Future<void> syncAll() async {
    await downloadReferenceData();
    await uploadPendingRecords();
  }
}

class SyncResult {
  final bool success;
  final dynamic data;
  final String? error;

  SyncResult.success(this.data) : success = true, error = null;
  SyncResult.failure(this.error) : success = false, data = null;
}