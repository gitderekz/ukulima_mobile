// // // lib/core/sync/sync_service.dart
// // import 'dart:convert';
// // import 'package:sqflite/sqflite.dart';
// // import '../database/app_database.dart';
// // import '../network/api_client.dart';
// // import '../utils/device_id.dart';
// // import 'id_converter.dart';
// // import 'sync_queue.dart';
// //
// // class SyncService {
// //   final ApiClient _apiClient = ApiClient();
// //   final AppDatabase _database = AppDatabase();
// //   final SyncQueue _syncQueue = SyncQueue();
// //
// //   String get deviceId => DeviceId.get();
// //
// //   // Download reference data from server
// //   Future<SyncResult> downloadReferenceData() async {
// //     try {
// //       final response = await _apiClient.post('/sync/download', {
// //         'userId': await _getCurrentUserId(),
// //         'locationId': await _getUserLocationId(),
// //       });
// //
// //       if (response['success'] == true) {
// //         final data = response['data'];
// //         print('Downloaded data: ${data.keys}');
// //         final db = await _database.database;
// //
// //         await db.transaction((txn) async {
// //           // Clear and insert reference tables
// //           await _replaceTable(txn, 'locations', data['locations']);
// //           await _replaceTable(txn, 'warehouses', data['warehouses']);
// //           await _replaceTable(txn, 'crops', data['crops']);
// //           await _replaceTable(txn, 'grades', data['grades']);
// //           await _replaceTable(txn, 'crop_grade_prices', data['crop_grade_prices']);
// //           await _replaceTable(txn, 'farmers', data['farmers']);
// //           await _replaceTable(txn, 'loans', data['loans']);
// //           // await _replaceTable(txn, 'farmer_loans', data['farmerLoans']);
// //         });
// //         print('IMEFIKA 1');
// //
// //         return SyncResult.success(data);
// //       }
// //
// //       return SyncResult.failure(response['message'] ?? 'Download failed');
// //     } catch (e) {
// //       return SyncResult.failure(e.toString());
// //     }
// //   }
// //
// //   // Upload pending records to server
// //   Future<SyncResult> uploadPendingRecords() async {
// //     print('Uploading pending records...');
// //     final pendingRecords = await _syncQueue.getPendingRecords();
// //     print('Pending records count: ${pendingRecords.length}');
// //
// //     if (pendingRecords.isEmpty) {
// //       return SyncResult.success({'message': 'No pending records'});
// //     }
// //
// //     final uploadData = _prepareUploadData(pendingRecords);
// //     print('uploadData: ${uploadData.keys}\n${uploadData}');
// //
// //     try {
// //       final response = await _apiClient.post('/sync/upload', uploadData);
// //
// //       if (response['success'] == true) {
// //         await _syncQueue.markAsSynced(pendingRecords);
// //         return SyncResult.success(response['summary']);
// //       }
// //
// //       return SyncResult.failure(response['message'] ?? 'Upload failed');
// //     } catch (e) {
// //       await _syncQueue.incrementRetryAttempts(pendingRecords);
// //       return SyncResult.failure(e.toString());
// //     }
// //   }
// //
// //   Map<String, dynamic> _prepareUploadData1(List<SyncRecord> records) {
// //     final uploadData = <String, List<Map<String, dynamic>>>{
// //       'purchases': [],
// //       'bales': [],
// //       'rebales': [],
// //       'transports': [],
// //       'farmerLoans': [],
// //       'loanDeductions': [],
// //     };
// //
// //     for (final record in records) {
// //       final convertedData = IdConverter.toGlobalId(
// //         record.data,
// //         record.tableName,
// //         deviceId,
// //       );
// //
// //       uploadData[record.tableName]?.add(convertedData);
// //     }
// //
// //     return {
// //       'userId': _getCurrentUserIdSync(),
// //       ...uploadData,
// //     };
// //   }
// // // lib/core/sync/sync_service.dart
// // // Update the _prepareUploadData method to include junction tables
// //
// //   Map<String, dynamic> _prepareUploadData(List<SyncRecord> records) {
// //     final uploadData = <String, List<Map<String, dynamic>>>{
// //       'purchases': [],
// //       'bales': [],
// //       'rebales': [],
// //       'rebaleBales': [],      // 🔥 ADD THIS
// //       'transports': [],
// //       'transportRebales': [],  // 🔥 ADD THIS
// //       'farmerLoans': [],
// //       'loanDeductions': [],
// //     };
// //
// //     for (final record in records) {
// //       final convertedData = IdConverter.toGlobalId(
// //         record.data,
// //         record.tableName,
// //         deviceId,
// //       );
// //
// //       // Map table names to the expected API format
// //       final apiTableName = _getApiTableName(record.tableName);
// //       if (apiTableName != null && uploadData.containsKey(apiTableName)) {
// //         uploadData[apiTableName]?.add(convertedData);
// //       }
// //     }
// //
// //     // // Remove empty arrays
// //     // uploadData.removeWhere((key, value) => value.isEmpty);
// //
// //     return {
// //       'userId': _getCurrentUserIdSync(),
// //       ...uploadData,
// //     };
// //   }
// //
// //   String? _getApiTableName(String dbTableName) {
// //     switch (dbTableName) {
// //       case 'purchases':
// //         return 'purchases';
// //       case 'bales':
// //         return 'bales';
// //       case 'rebales':
// //         return 'rebales';
// //       case 'rebale_bales':
// //         return 'rebaleBales';
// //       case 'transports':
// //         return 'transports';
// //       case 'transport_rebales':
// //         return 'transportRebales';
// //       case 'farmer_loans':
// //         return 'farmerLoans';
// //       case 'loan_deductions':
// //         return 'loanDeductions';
// //       default:
// //         return null;
// //     }
// //   }
// //
// //   Future<void> _replaceTable1(Database txn, String table, List<dynamic> data) async {
// //     await txn.delete(table);
// //
// //     for (final row in data) {
// //       final columns = (row as Map<String, dynamic>).keys.join(', ');
// //       final placeholders = List.filled(row.keys.length, '?').join(', ');
// //       final values = row.values.toList();
// //
// //       await txn.rawInsert(
// //         'INSERT INTO $table ($columns) VALUES ($placeholders)',
// //         values,
// //       );
// //     }
// //   }
// //   // Update the _replaceTable method in SyncService
// //
// //   Future<void> _replaceTable2(DatabaseExecutor txn, String table, List<dynamic> data) async {
// //     await txn.delete(table);
// //
// //     for (final row in data) {
// //       final map = row as Map<String, dynamic>;
// //       final columns = map.keys.join(', ');
// //       final placeholders = List.filled(map.keys.length, '?').join(', ');
// //       final values = map.values.toList();
// //
// //       await txn.rawInsert(
// //         'INSERT OR REPLACE INTO $table ($columns) VALUES ($placeholders)',
// //         values,
// //       );
// //     }
// //   }
// //   Future<void> _replaceTable(
// //       DatabaseExecutor txn,
// //       String table,
// //       List<dynamic> data,
// //       ) async {
// //     await txn.delete(table);
// //
// //     for (final row in data) {
// //       final original = row as Map<String, dynamic>;
// //
// //       // Remove nested objects (like Location)
// //       final map = Map<String, dynamic>.from(original)
// //         ..removeWhere((key, value) => value is Map || value is List);
// //
// //       final columns = map.keys.join(', ');
// //       final placeholders = List.filled(map.keys.length, '?').join(', ');
// //       final values = map.values.toList();
// //
// //       await txn.rawInsert(
// //         'INSERT OR REPLACE INTO $table ($columns) VALUES ($placeholders)',
// //         values,
// //       );
// //     }
// //   }
// //
// //   Future<int> _getCurrentUserId() async {
// //     final db = await _database.database;
// //     final result = await db.query(
// //       'users',
// //       columns: ['id'],
// //       where: 'isLoggedIn = ?',
// //       whereArgs: [1],
// //       limit: 1,
// //     );
// //     return result.first['id'] as int;
// //   }
// //
// //   int _getCurrentUserIdSync() {
// //     // Synchronous version for queue preparation
// //     return 1; // Placeholder
// //   }
// //
// //   Future<int> _getUserLocationId() async {
// //     final db = await _database.database;
// //     final result = await db.query(
// //       'users',
// //       columns: ['locationId'],
// //       where: 'isLoggedIn = ?',
// //       whereArgs: [1],
// //       limit: 1,
// //     );
// //     return result.first['locationId'] as int? ?? 1;
// //   }
// //
// //   Future<void> syncAll() async {
// //     await downloadReferenceData();
// //     await uploadPendingRecords();
// //   }
// // }
// //
// // class SyncResult {
// //   final bool success;
// //   final dynamic data;
// //   final String? error;
// //
// //   SyncResult.success(this.data) : success = true, error = null;
// //   SyncResult.failure(this.error) : success = false, data = null;
// // }
// // lib/core/sync/sync_service.dart
// // Complete fix for all sync issues
//
// import 'dart:convert';
// import 'package:sqflite/sqflite.dart';
// import 'package:ukulima_mobile_v1/config/app_config.dart';
// import 'package:ukulima_mobile_v1/config/constants.dart';
// import '../database/app_database.dart';
// import '../network/api_client.dart';
// import '../utils/device_id.dart';
// import 'id_converter.dart';
// import 'sync_queue.dart';
//
// class SyncService {
//   final ApiClient _apiClient = ApiClient();
//   final AppDatabase _database = AppDatabase();
//   final SyncQueue _syncQueue = SyncQueue();
//
//   String get deviceId => DeviceId.get();
//
//   // Download reference data from server
//   Future<SyncResult> downloadReferenceData() async {
//     try {
//       final userId = await _getCurrentUserId();
//       final locationId = await _getUserLocationId();
//
//       print('📥 Downloading reference data for userId=$userId, locationId=$locationId');
//
//       final response = await _apiClient.post('/sync/download', {
//         'userId': userId,
//         'locationId': locationId,
//       });
//
//       if (response['success'] == true) {
//         final data = response['data'];
//         final db = await _database.database;
//
//         await db.transaction((txn) async {
//           await _replaceTable(txn, 'locations', data['locations'] ?? []);
//           await _replaceTable(txn, 'warehouses', data['warehouses'] ?? []);
//           await _replaceTable(txn, 'crops', data['crops'] ?? []);
//           await _replaceTable(txn, 'grades', data['grades'] ?? []);
//           await _replaceTable(txn, 'crop_grade_prices', data['crop_grade_prices'] ?? []);
//           await _replaceTable(txn, 'loans', data['loans'] ?? []);
//           // await _replaceTable(txn, 'roles', data['roles'] ?? []);
//           // await _replaceTable(txn, 'users', data['users'] ?? []);
//
//           // For farmers, use INSERT OR REPLACE to keep server IDs
//           await _replaceTable(txn, 'farmers', data['farmers'] ?? []);
//
//           // For farmerLoans, keep server IDs
//           if (data['farmerLoans'] != null) {
//             // await _replaceTable(txn, 'farmer_loans', data['farmerLoans']);
//             final cleanedLoans = transformFarmerLoans(data['farmerLoans']);
//             await _replaceTable(txn, 'farmer_loans', cleanedLoans,);
//           }
//
//           // Update settings
//           if (data['settings'] != null) {
//             await txn.delete('settings');
//             await txn.insert('settings', {
//               ...data['settings'],
//               'id': 1,
//               'updatedAt': DateTime.now().toIso8601String(),
//             });
//           }
//         });
//
//         print('✅ Download complete');
//         return SyncResult.success(data);
//       }
//
//       return SyncResult.failure(response['message'] ?? 'Download failed');
//     } catch (e) {
//       print('❌ Download error: $e');
//       return SyncResult.failure(e.toString());
//     }
//   }
//   List<Map<String, dynamic>> transformFarmerLoans(List<dynamic> farmerLoans,) {
//     return farmerLoans
//         .where((loan) {
//       final originalDeviceId = loan['originalDeviceId'];
//       print('${originalDeviceId}, ${AppConfig.deviceId}');
//
//       // Ignore records created by this same device
//       if (originalDeviceId == AppConfig.deviceId) {
//         return false;
//       }
//
//       return true;
//     })
//         .map<Map<String, dynamic>>((loan) {
//       return {
//         'id': loan['id'],
//
//         'farmerId': loan['farmerId'],
//         'loanId': loan['loanId'],
//
//         'quantity': loan['quantity'],
//         'totalAmount': loan['totalAmount'],
//         'remainingDebt': loan['remainingDebt'],
//
//         'issuedDate': loan['issuedDate'],
//         'status': loan['status'] ?? 'active',
//
//         'createdAt': loan['createdAt'],
//         'updatedAt': loan['updatedAt'],
//
//         'deviceId': loan['originalDeviceId'] ?? loan['syncSource'],
//
//         'syncStatus': 'synced',
//
//         'syncError': loan['syncError'],
//       };
//     })
//         .toList();
//   }
//
//   // Upload pending records to server
//   Future<SyncResult> uploadPendingRecords() async {
//     print('📤 Starting upload...');
//     final pendingRecords = await _syncQueue.getPendingRecords();
//     print('📋 Pending records: ${pendingRecords.length}');
//
//     if (pendingRecords.isEmpty) {
//       return SyncResult.success({'message': 'No pending records', 'total': 0});
//     }
//
//     // 🔥 CRITICAL: Sort records by dependency order
//     final sortedRecords = _sortByDependency(pendingRecords);
//
//     final uploadData = _prepareUploadData(sortedRecords);
//     print('📦 Upload payload keys: ${uploadData.keys.join(', ')}');
//     print('📦 Purchases: ${uploadData['purchases']?.length ?? 0}');
//     print('📦 Bales: ${uploadData['bales']?.length ?? 0}');
//     print('📦 Rebales: ${uploadData['rebales']?.length ?? 0}');
//     print('📦 RebaleBales: ${uploadData['rebaleBales']?.length ?? 0}');
//     print('📦 Transports: ${uploadData['transports']?.length ?? 0}');
//     print('📦 TransportRebales: ${uploadData['transportRebales']?.length ?? 0}');
//     print('📦 FarmerLoans: ${uploadData['farmerLoans']?.length ?? 0}');
//     print('📦 LoanDeductions: ${uploadData['loanDeductions']?.length ?? 0}');
//
//     try {
//       final response = await _apiClient.post('/sync/upload', uploadData);
//       print('📨 Upload response: success=${response['success']}');
//       print('📨 Summary: ${response['summary']}');
//
//       if (response['success'] == true) {
//         await _syncQueue.markAsSynced(pendingRecords);
//         return SyncResult.success(response['summary']);
//       }
//
//       return SyncResult.failure(response['message'] ?? 'Upload failed');
//     } catch (e) {
//       print('❌ Upload error: $e');
//       await _syncQueue.incrementRetryAttempts(pendingRecords);
//       return SyncResult.failure(e.toString());
//     }
//   }
//
//   // 🔥 Sort records so parents are uploaded before children
//   List<SyncRecord> _sortByDependency(List<SyncRecord> records) {
//     final dependencyOrder = [
//       'purchases',
//       'bales',
//       'rebales',
//       'rebale_bales',
//       'transports',
//       'transport_rebales',
//       'farmer_loans',
//       'loan_deductions',
//     ];
//
//     records.sort((a, b) {
//       final indexA = dependencyOrder.indexOf(a.tableName);
//       final indexB = dependencyOrder.indexOf(b.tableName);
//       if (indexA == -1) return 1;
//       if (indexB == -1) return -1;
//       return indexA.compareTo(indexB);
//     });
//
//     return records;
//   }
//
//   Map<String, dynamic> _prepareUploadData(List<SyncRecord> records) {
//     final uploadData = <String, List<Map<String, dynamic>>>{
//       'purchases': [],
//       'bales': [],
//       'rebales': [],
//       'rebaleBales': [],
//       'transports': [],
//       'transportRebales': [],
//       'farmerLoans': [],
//       'loanDeductions': [],
//     };
//
//     for (final record in records) {
//       final convertedData = IdConverter.toGlobalId(
//         record.data,
//         record.tableName,
//         deviceId,
//       );
//
//       final apiTableName = _getApiTableName(record.tableName);
//
//       if (apiTableName != null && uploadData.containsKey(apiTableName)) {
//         // 🔥 Special handling: Extract bales from purchases
//         if (record.tableName == 'purchases' && convertedData.containsKey('bales')) {
//           final purchaseBales = convertedData['bales'] as List? ?? [];
//           final balesList = uploadData['bales']!;
//
//           for (final bale in purchaseBales) {
//             if (bale is Map) {
//               final baleMap = Map<String, dynamic>.from(bale);
//               // Convert purchaseId to global ID
//               baleMap['purchaseId'] = convertedData['id'];
//               baleMap['id'] = '${deviceId}-${baleMap['id']}';
//               baleMap['originalDeviceId'] = deviceId;
//               baleMap['originalLocalId'] = baleMap['id'];
//               baleMap['syncSource'] = 'mobile';
//               balesList.add(baleMap);
//             }
//           }
//
//           // Remove bales from purchase data
//           convertedData.remove('bales');
//         }
//
//         // 🔥 Special handling: Extract loanDeductions from purchases
//         if (record.tableName == 'purchases' && record.data.containsKey('loanDeducted')) {
//           final loanDeducted = (record.data['loanDeducted'] as num?)?.toDouble() ?? 0;
//           final farmerLoanId = (record.data['farmerLoanId'] as num?)?.toInt();
//
//           if (loanDeducted > 0 && farmerLoanId != null && farmerLoanId > 0) {
//             final deduction = {
//               'purchaseId': convertedData['id'],
//               'farmerLoanId': '${deviceId}-$farmerLoanId',
//               'deductedAmount': loanDeducted,
//               'deductionDate': record.data['purchaseDate'] ?? DateTime.now().toIso8601String(),
//               'syncStatus': 'pending',
//               'deviceId': deviceId,
//               'syncSource': 'mobile',
//             };
//             uploadData['loanDeductions']!.add(deduction);
//           }
//         }
//
//         uploadData[apiTableName]!.add(convertedData);
//       }
//     }
//
//     return {
//       'userId': _getCurrentUserIdSync(),
//       ...uploadData,
//     };
//   }
//
//   String? _getApiTableName(String dbTableName) {
//     switch (dbTableName) {
//       case 'purchases':
//         return 'purchases';
//       case 'bales':
//         return 'bales';
//       case 'rebales':
//         return 'rebales';
//       case 'rebale_bales':
//         return 'rebaleBales';
//       case 'transports':
//         return 'transports';
//       case 'transport_rebales':
//         return 'transportRebales';
//       case 'farmer_loans':
//         return 'farmerLoans';
//       case 'loan_deductions':
//         return 'loanDeductions';
//       default:
//         return null;
//     }
//   }
//
//   Future<void> _replaceTable(DatabaseExecutor txn, String table, List<dynamic> data) async {
//     if (data.isEmpty) return;
//
//     await txn.delete(table);
//
//     for (final row in data) {
//       final original = row as Map<String, dynamic>;
//       // Remove nested objects
//       final map = Map<String, dynamic>.from(original)
//         ..removeWhere((key, value) => value is Map || value is List);
//
//       final columns = map.keys.join(', ');
//       final placeholders = List.filled(map.keys.length, '?').join(', ');
//       final values = map.values.toList();
//
//       await txn.rawInsert(
//         'INSERT OR REPLACE INTO $table ($columns) VALUES ($placeholders)',
//         values,
//       );
//     }
//   }
//
//   Future<int> _getCurrentUserId() async {
//     final db = await _database.database;
//     final result = await db.query(
//       'users',
//       columns: ['id'],
//       where: 'isLoggedIn = ?',
//       whereArgs: [1],
//       limit: 1,
//     );
//     return result.first['id'] as int;
//   }
//
//   int _getCurrentUserIdSync() => 1;
//
//   Future<int> _getUserLocationId() async {
//     final db = await _database.database;
//     final result = await db.query(
//       'users',
//       columns: ['locationId'],
//       where: 'isLoggedIn = ?',
//       whereArgs: [1],
//       limit: 1,
//     );
//     return result.first['locationId'] as int? ?? 1;
//   }
//
//   Future<void> syncAll() async {
//     await downloadReferenceData();
//     await uploadPendingRecords();
//   }
// }
//
// class SyncResult {
//   final bool success;
//   final dynamic data;
//   final String? error;
//
//   SyncResult.success(this.data) : success = true, error = null;
//   SyncResult.failure(this.error) : success = false, data = null;
// }
// lib/core/sync/sync_service.dart
import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:ukulima_mobile_v1/config/app_config.dart';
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
      final userId = await _getCurrentUserId();
      final locationId = await _getUserLocationId();

      print('📥 Downloading reference data for userId=$userId, locationId=$locationId');

      final response = await _apiClient.post('/sync/download', {
        'userId': userId,
        'locationId': locationId,
      });

      if (response['success'] == true) {
        final data = response['data'];
        final db = await _database.database;

        await db.transaction((txn) async {
          await _replaceTable(txn, 'locations', data['locations'] ?? []);
          await _replaceTable(txn, 'warehouses', data['warehouses'] ?? []);
          await _replaceTable(txn, 'crops', data['crops'] ?? []);
          await _replaceTable(txn, 'grades', data['grades'] ?? []);
          await _replaceTable(txn, 'crop_grade_prices', data['crop_grade_prices'] ?? []);
          await _replaceTable(txn, 'loans', data['loans'] ?? []);
          // await _replaceTable(txn, 'roles', data['roles'] ?? []);
          // await _replaceTable(txn, 'users', data['users'] ?? []);
          await _replaceTable(txn, 'farmers', data['farmers'] ?? []);

          // For farmerLoans, keep server IDs
          if (data['farmerLoans'] != null) {
            // await _replaceTable(txn, 'farmer_loans', data['farmerLoans']);
            final cleanedLoans = transformFarmerLoans(data['farmerLoans']);
            await _replaceTable(txn, 'farmer_loans', cleanedLoans,);
          }

          if (data['settings'] != null) {
            print('Settings data: ${data['settings']}');
            await txn.delete('settings');
            await txn.insert('settings', {
              ...data['settings'],
              'id': 1,
              'updatedAt': DateTime.now().toIso8601String(),
            });
          }
        });

        print('✅ Download complete');
        return SyncResult.success(data);
      }

      return SyncResult.failure(response['message'] ?? 'Download failed');
    } catch (e) {
      print('❌ Download error: $e');
      return SyncResult.failure(e.toString());
    }
  }

  // Upload pending records to server
  Future<SyncResult> uploadPendingRecords() async {
    print('📤 Starting upload...');
    final pendingRecords = await _syncQueue.getPendingRecords();
    print('📋 Pending records: ${pendingRecords.length}');

    if (pendingRecords.isEmpty) {
      return SyncResult.success({'message': 'No pending records', 'total': 0});
    }

    // Sort records by dependency order
    final sortedRecords = _sortByDependency(pendingRecords);

    final uploadData = await _prepareUploadData(sortedRecords);

    print('📦 Upload payload:');
    print('   purchases: ${uploadData['purchases']?.length ?? 0}');
    print('   bales: ${uploadData['bales']?.length ?? 0}');
    print('   rebales: ${uploadData['rebales']?.length ?? 0}');
    print('   rebaleBales: ${uploadData['rebaleBales']?.length ?? 0}');
    print('   transports: ${uploadData['transports']?.length ?? 0}');
    print('   transportRebales: ${uploadData['transportRebales']?.length ?? 0}');
    print('   farmerLoans: ${uploadData['farmerLoans']?.length ?? 0}');
    print('   loanDeductions: ${uploadData['loanDeductions']?.length ?? 0}');

    try {
      final response = await _apiClient.post('/sync/upload', uploadData);
      print('📨 Upload response: success=${response['success']}');

      if (response['success'] == true) {
        await _syncQueue.markAsSynced(pendingRecords);
        return SyncResult.success(response['summary']);
      }

      return SyncResult.failure(response['message'] ?? 'Upload failed');
    } catch (e) {
      print('❌ Upload error: $e');
      await _syncQueue.incrementRetryAttempts(pendingRecords);
      return SyncResult.failure(e.toString());
    }
  }

  List<Map<String, dynamic>> transformFarmerLoans(List<dynamic> farmerLoans,) {
    return farmerLoans
        .where((loan) {
      final originalDeviceId = loan['originalDeviceId'];
      print('${originalDeviceId}, ${AppConfig.deviceId}');

      // Ignore records created by this same device
      if (originalDeviceId == AppConfig.deviceId) {
        return false;
      }

      return true;
    })
        .map<Map<String, dynamic>>((loan) {
      return {
        // 'id': loan['id'],

        'farmerId': loan['farmerId'],
        'loanId': loan['loanId'],

        'quantity': loan['quantity'],
        'totalAmount': loan['totalAmount'],
        'remainingDebt': loan['remainingDebt'],

        'issuedDate': loan['issuedDate'],
        'status': loan['status'] ?? 'active',

        'createdAt': loan['createdAt'],
        'updatedAt': loan['updatedAt'],

        'deviceId': loan['originalDeviceId'] ?? loan['syncSource'],

        'syncStatus': 'synced',

        'syncError': loan['syncError'],
      };
    })
        .toList();
  }

  List<SyncRecord> _sortByDependency(List<SyncRecord> records) {
    final dependencyOrder = [
      'purchases',
      'bales',
      'rebales',
      'rebale_bales',
      'transports',
      'transport_rebales',
      'farmer_loans',
      'loan_deductions',
    ];

    records.sort((a, b) {
      final indexA = dependencyOrder.indexOf(a.tableName);
      final indexB = dependencyOrder.indexOf(b.tableName);
      if (indexA == -1) return 1;
      if (indexB == -1) return -1;
      return indexA.compareTo(indexB);
    });

    return records;
  }

  // 🔥 FIX: Load bales from database directly instead of extracting from purchase data
  Future<Map<String, dynamic>> _prepareUploadData(List<SyncRecord> records) async {
    final db = await _database.database;

    final uploadData = <String, List<Map<String, dynamic>>>{
      'purchases': [],
      'bales': [],
      'rebales': [],
      'rebaleBales': [],
      'transports': [],
      'transportRebales': [],
      'farmerLoans': [],
      'loanDeductions': [],
    };

    // Track which purchase IDs we've already added bales for
    final processedBaleIds = <int>{};

    for (final record in records) {
      final apiTableName = _getApiTableName(record.tableName);

      if (apiTableName == null || !uploadData.containsKey(apiTableName)) {
        continue;
      }

      switch (record.tableName) {
        case 'purchases':
        // Process purchase
          final purchaseData = IdConverter.toGlobalId(record.data, 'purchases', deviceId);

          // 🔥 FIX: Load bales for this purchase from database with ACTUAL IDs
          final purchaseId = int.tryParse(record.recordId) ?? 0;

          if (purchaseId > 0 && !processedBaleIds.contains(purchaseId)) {
            final dbBales = await db.query(
              'bales',
              where: 'purchaseId = ?',
              whereArgs: [purchaseId],
            );

            for (final dbBale in dbBales) {
              final baleData = Map<String, dynamic>.from(dbBale);
              final baleLocalId = baleData['id'];

              // Convert to global ID
              final globalBaleId = '${deviceId}-$baleLocalId';
              baleData['id'] = globalBaleId;
              baleData['purchaseId'] = '${deviceId}-$purchaseId';
              baleData['originalDeviceId'] = deviceId;
              baleData['originalLocalId'] = baleLocalId;
              baleData['syncSource'] = 'mobile';

              uploadData['bales']!.add(baleData);
            }

            processedBaleIds.add(purchaseId);
          }

          // Remove bales from purchase data (they're sent separately)
          purchaseData.remove('bales');
          purchaseData.remove('farmerLoanId');
          uploadData['purchases']!.add(purchaseData);
          break;

        case 'loan_deductions':
          final deductionData = IdConverter.toGlobalId(record.data, 'loan_deductions', deviceId);
          uploadData['loanDeductions']!.add(deductionData);
          break;

        default:
          final convertedData = IdConverter.toGlobalId(record.data, record.tableName, deviceId);
          uploadData[apiTableName]!.add(convertedData);
          break;
      }
    }

    // 🔥 Also process loan deductions from purchases
    for (final record in records) {
      if (record.tableName == 'purchases') {
        final data = record.data;
        final loanDeducted = (data['loanDeducted'] as num?)?.toDouble() ?? 0;
        final farmerLoanId = data['farmerLoanId'];
        final purchaseLocalId = int.tryParse(record.recordId);

        if (loanDeducted > 0 && farmerLoanId != null && purchaseLocalId != null) {
          // Check if we already have this deduction
          final existingDeduction = uploadData['loanDeductions']!.any(
                  (d) => d['purchaseId'] == '${deviceId}-$purchaseLocalId'
          );

          if (!existingDeduction) {
            uploadData['loanDeductions']!.add({
              'id': '${deviceId}-deduction-$purchaseLocalId',
              'purchaseId': '${deviceId}-$purchaseLocalId',
              'farmerLoanId': '${deviceId}-$farmerLoanId',
              'deductedAmount': loanDeducted,
              'deductionDate': data['purchaseDate'] ?? DateTime.now().toIso8601String(),
              'syncStatus': 'pending',
              'deviceId': deviceId,
              'originalDeviceId': deviceId,
              'originalLocalId': purchaseLocalId,
              'syncSource': 'mobile',
            });
          }
        }
      }
    }

    return {
      'userId': _getCurrentUserIdSync(),
      ...uploadData,
    };
  }

  String? _getApiTableName(String dbTableName) {
    switch (dbTableName) {
      case 'purchases':
        return 'purchases';
      case 'bales':
        return 'bales';
      case 'rebales':
        return 'rebales';
      case 'rebale_bales':
        return 'rebaleBales';
      case 'transports':
        return 'transports';
      case 'transport_rebales':
        return 'transportRebales';
      case 'farmer_loans':
        return 'farmerLoans';
      case 'loan_deductions':
        return 'loanDeductions';
      default:
        return null;
    }
  }

  Future<void> _replaceTable(DatabaseExecutor txn, String table, List<dynamic> data) async {
    if (data.isEmpty) return;

    await txn.delete(table);

    for (final row in data) {
      final original = row as Map<String, dynamic>;
      final map = Map<String, dynamic>.from(original)
        ..removeWhere((key, value) => value is Map || value is List);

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
    return result.isNotEmpty ? (result.first['id'] as int?) ?? 1 : 1;
  }

  int _getCurrentUserIdSync() => 1;

  Future<int> _getUserLocationId() async {
    final db = await _database.database;
    final result = await db.query(
      'users',
      columns: ['locationId'],
      where: 'isLoggedIn = ?',
      whereArgs: [1],
      limit: 1,
    );
    return result.isNotEmpty ? (result.first['locationId'] as int?) ?? 1 : 1;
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