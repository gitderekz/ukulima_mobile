// // // // lib/core/sync/sync_service.dart
// // // import 'dart:convert';
// // // import 'package:sqflite/sqflite.dart';
// // // import '../database/app_database.dart';
// // // import '../network/api_client.dart';
// // // import '../utils/device_id.dart';
// // // import 'id_converter.dart';
// // // import 'sync_queue.dart';
// // //
// // // class SyncService {
// // //   final ApiClient _apiClient = ApiClient();
// // //   final AppDatabase _database = AppDatabase();
// // //   final SyncQueue _syncQueue = SyncQueue();
// // //
// // //   String get deviceId => DeviceId.get();
// // //
// // //   // Download reference data from server
// // //   Future<SyncResult> downloadReferenceData() async {
// // //     try {
// // //       final response = await _apiClient.post('/sync/download', {
// // //         'userId': await _getCurrentUserId(),
// // //         'locationId': await _getUserLocationId(),
// // //       });
// // //
// // //       if (response['success'] == true) {
// // //         final data = response['data'];
// // //         print('Downloaded data: ${data.keys}');
// // //         final db = await _database.database;
// // //
// // //         await db.transaction((txn) async {
// // //           // Clear and insert reference tables
// // //           await _replaceTable(txn, 'locations', data['locations']);
// // //           await _replaceTable(txn, 'warehouses', data['warehouses']);
// // //           await _replaceTable(txn, 'crops', data['crops']);
// // //           await _replaceTable(txn, 'grades', data['grades']);
// // //           await _replaceTable(txn, 'crop_grade_prices', data['crop_grade_prices']);
// // //           await _replaceTable(txn, 'farmers', data['farmers']);
// // //           await _replaceTable(txn, 'loans', data['loans']);
// // //           // await _replaceTable(txn, 'farmer_loans', data['farmerLoans']);
// // //         });
// // //         print('IMEFIKA 1');
// // //
// // //         return SyncResult.success(data);
// // //       }
// // //
// // //       return SyncResult.failure(response['message'] ?? 'Download failed');
// // //     } catch (e) {
// // //       return SyncResult.failure(e.toString());
// // //     }
// // //   }
// // //
// // //   // Upload pending records to server
// // //   Future<SyncResult> uploadPendingRecords() async {
// // //     print('Uploading pending records...');
// // //     final pendingRecords = await _syncQueue.getPendingRecords();
// // //     print('Pending records count: ${pendingRecords.length}');
// // //
// // //     if (pendingRecords.isEmpty) {
// // //       return SyncResult.success({'message': 'No pending records'});
// // //     }
// // //
// // //     final uploadData = _prepareUploadData(pendingRecords);
// // //     print('uploadData: ${uploadData.keys}\n${uploadData}');
// // //
// // //     try {
// // //       final response = await _apiClient.post('/sync/upload', uploadData);
// // //
// // //       if (response['success'] == true) {
// // //         await _syncQueue.markAsSynced(pendingRecords);
// // //         return SyncResult.success(response['summary']);
// // //       }
// // //
// // //       return SyncResult.failure(response['message'] ?? 'Upload failed');
// // //     } catch (e) {
// // //       await _syncQueue.incrementRetryAttempts(pendingRecords);
// // //       return SyncResult.failure(e.toString());
// // //     }
// // //   }
// // //
// // //   Map<String, dynamic> _prepareUploadData1(List<SyncRecord> records) {
// // //     final uploadData = <String, List<Map<String, dynamic>>>{
// // //       'purchases': [],
// // //       'bales': [],
// // //       'rebales': [],
// // //       'transports': [],
// // //       'farmerLoans': [],
// // //       'loanDeductions': [],
// // //     };
// // //
// // //     for (final record in records) {
// // //       final convertedData = IdConverter.toGlobalId(
// // //         record.data,
// // //         record.tableName,
// // //         deviceId,
// // //       );
// // //
// // //       uploadData[record.tableName]?.add(convertedData);
// // //     }
// // //
// // //     return {
// // //       'userId': _getCurrentUserIdSync(),
// // //       ...uploadData,
// // //     };
// // //   }
// // // // lib/core/sync/sync_service.dart
// // // // Update the _prepareUploadData method to include junction tables
// // //
// // //   Map<String, dynamic> _prepareUploadData(List<SyncRecord> records) {
// // //     final uploadData = <String, List<Map<String, dynamic>>>{
// // //       'purchases': [],
// // //       'bales': [],
// // //       'rebales': [],
// // //       'rebaleBales': [],      // 🔥 ADD THIS
// // //       'transports': [],
// // //       'transportRebales': [],  // 🔥 ADD THIS
// // //       'farmerLoans': [],
// // //       'loanDeductions': [],
// // //     };
// // //
// // //     for (final record in records) {
// // //       final convertedData = IdConverter.toGlobalId(
// // //         record.data,
// // //         record.tableName,
// // //         deviceId,
// // //       );
// // //
// // //       // Map table names to the expected API format
// // //       final apiTableName = _getApiTableName(record.tableName);
// // //       if (apiTableName != null && uploadData.containsKey(apiTableName)) {
// // //         uploadData[apiTableName]?.add(convertedData);
// // //       }
// // //     }
// // //
// // //     // // Remove empty arrays
// // //     // uploadData.removeWhere((key, value) => value.isEmpty);
// // //
// // //     return {
// // //       'userId': _getCurrentUserIdSync(),
// // //       ...uploadData,
// // //     };
// // //   }
// // //
// // //   String? _getApiTableName(String dbTableName) {
// // //     switch (dbTableName) {
// // //       case 'purchases':
// // //         return 'purchases';
// // //       case 'bales':
// // //         return 'bales';
// // //       case 'rebales':
// // //         return 'rebales';
// // //       case 'rebale_bales':
// // //         return 'rebaleBales';
// // //       case 'transports':
// // //         return 'transports';
// // //       case 'transport_rebales':
// // //         return 'transportRebales';
// // //       case 'farmer_loans':
// // //         return 'farmerLoans';
// // //       case 'loan_deductions':
// // //         return 'loanDeductions';
// // //       default:
// // //         return null;
// // //     }
// // //   }
// // //
// // //   Future<void> _replaceTable1(Database txn, String table, List<dynamic> data) async {
// // //     await txn.delete(table);
// // //
// // //     for (final row in data) {
// // //       final columns = (row as Map<String, dynamic>).keys.join(', ');
// // //       final placeholders = List.filled(row.keys.length, '?').join(', ');
// // //       final values = row.values.toList();
// // //
// // //       await txn.rawInsert(
// // //         'INSERT INTO $table ($columns) VALUES ($placeholders)',
// // //         values,
// // //       );
// // //     }
// // //   }
// // //   // Update the _replaceTable method in SyncService
// // //
// // //   Future<void> _replaceTable2(DatabaseExecutor txn, String table, List<dynamic> data) async {
// // //     await txn.delete(table);
// // //
// // //     for (final row in data) {
// // //       final map = row as Map<String, dynamic>;
// // //       final columns = map.keys.join(', ');
// // //       final placeholders = List.filled(map.keys.length, '?').join(', ');
// // //       final values = map.values.toList();
// // //
// // //       await txn.rawInsert(
// // //         'INSERT OR REPLACE INTO $table ($columns) VALUES ($placeholders)',
// // //         values,
// // //       );
// // //     }
// // //   }
// // //   Future<void> _replaceTable(
// // //       DatabaseExecutor txn,
// // //       String table,
// // //       List<dynamic> data,
// // //       ) async {
// // //     await txn.delete(table);
// // //
// // //     for (final row in data) {
// // //       final original = row as Map<String, dynamic>;
// // //
// // //       // Remove nested objects (like Location)
// // //       final map = Map<String, dynamic>.from(original)
// // //         ..removeWhere((key, value) => value is Map || value is List);
// // //
// // //       final columns = map.keys.join(', ');
// // //       final placeholders = List.filled(map.keys.length, '?').join(', ');
// // //       final values = map.values.toList();
// // //
// // //       await txn.rawInsert(
// // //         'INSERT OR REPLACE INTO $table ($columns) VALUES ($placeholders)',
// // //         values,
// // //       );
// // //     }
// // //   }
// // //
// // //   Future<int> _getCurrentUserId() async {
// // //     final db = await _database.database;
// // //     final result = await db.query(
// // //       'users',
// // //       columns: ['id'],
// // //       where: 'isLoggedIn = ?',
// // //       whereArgs: [1],
// // //       limit: 1,
// // //     );
// // //     return result.first['id'] as int;
// // //   }
// // //
// // //   int _getCurrentUserIdSync() {
// // //     // Synchronous version for queue preparation
// // //     return 1; // Placeholder
// // //   }
// // //
// // //   Future<int> _getUserLocationId() async {
// // //     final db = await _database.database;
// // //     final result = await db.query(
// // //       'users',
// // //       columns: ['locationId'],
// // //       where: 'isLoggedIn = ?',
// // //       whereArgs: [1],
// // //       limit: 1,
// // //     );
// // //     return result.first['locationId'] as int? ?? 1;
// // //   }
// // //
// // //   Future<void> syncAll() async {
// // //     await downloadReferenceData();
// // //     await uploadPendingRecords();
// // //   }
// // // }
// // //
// // // class SyncResult {
// // //   final bool success;
// // //   final dynamic data;
// // //   final String? error;
// // //
// // //   SyncResult.success(this.data) : success = true, error = null;
// // //   SyncResult.failure(this.error) : success = false, data = null;
// // // }
// // // lib/core/sync/sync_service.dart
// // // Complete fix for all sync issues
// //
// // import 'dart:convert';
// // import 'package:sqflite/sqflite.dart';
// // import 'package:ukulima_mobile_v1/config/app_config.dart';
// // import 'package:ukulima_mobile_v1/config/constants.dart';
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
// //       final userId = await _getCurrentUserId();
// //       final locationId = await _getUserLocationId();
// //
// //       print('📥 Downloading reference data for userId=$userId, locationId=$locationId');
// //
// //       final response = await _apiClient.post('/sync/download', {
// //         'userId': userId,
// //         'locationId': locationId,
// //       });
// //
// //       if (response['success'] == true) {
// //         final data = response['data'];
// //         final db = await _database.database;
// //
// //         await db.transaction((txn) async {
// //           await _replaceTable(txn, 'locations', data['locations'] ?? []);
// //           await _replaceTable(txn, 'warehouses', data['warehouses'] ?? []);
// //           await _replaceTable(txn, 'crops', data['crops'] ?? []);
// //           await _replaceTable(txn, 'grades', data['grades'] ?? []);
// //           await _replaceTable(txn, 'crop_grade_prices', data['crop_grade_prices'] ?? []);
// //           await _replaceTable(txn, 'loans', data['loans'] ?? []);
// //           // await _replaceTable(txn, 'roles', data['roles'] ?? []);
// //           // await _replaceTable(txn, 'users', data['users'] ?? []);
// //
// //           // For farmers, use INSERT OR REPLACE to keep server IDs
// //           await _replaceTable(txn, 'farmers', data['farmers'] ?? []);
// //
// //           // For farmerLoans, keep server IDs
// //           if (data['farmerLoans'] != null) {
// //             // await _replaceTable(txn, 'farmer_loans', data['farmerLoans']);
// //             final cleanedLoans = transformFarmerLoans(data['farmerLoans']);
// //             await _replaceTable(txn, 'farmer_loans', cleanedLoans,);
// //           }
// //
// //           // Update settings
// //           if (data['settings'] != null) {
// //             await txn.delete('settings');
// //             await txn.insert('settings', {
// //               ...data['settings'],
// //               'id': 1,
// //               'updatedAt': DateTime.now().toIso8601String(),
// //             });
// //           }
// //         });
// //
// //         print('✅ Download complete');
// //         return SyncResult.success(data);
// //       }
// //
// //       return SyncResult.failure(response['message'] ?? 'Download failed');
// //     } catch (e) {
// //       print('❌ Download error: $e');
// //       return SyncResult.failure(e.toString());
// //     }
// //   }
// //   List<Map<String, dynamic>> transformFarmerLoans(List<dynamic> farmerLoans,) {
// //     return farmerLoans
// //         .where((loan) {
// //       final originalDeviceId = loan['originalDeviceId'];
// //       print('${originalDeviceId}, ${AppConfig.deviceId}');
// //
// //       // Ignore records created by this same device
// //       if (originalDeviceId == AppConfig.deviceId) {
// //         return false;
// //       }
// //
// //       return true;
// //     })
// //         .map<Map<String, dynamic>>((loan) {
// //       return {
// //         'id': loan['id'],
// //
// //         'farmerId': loan['farmerId'],
// //         'loanId': loan['loanId'],
// //
// //         'quantity': loan['quantity'],
// //         'totalAmount': loan['totalAmount'],
// //         'remainingDebt': loan['remainingDebt'],
// //
// //         'issuedDate': loan['issuedDate'],
// //         'status': loan['status'] ?? 'active',
// //
// //         'createdAt': loan['createdAt'],
// //         'updatedAt': loan['updatedAt'],
// //
// //         'deviceId': loan['originalDeviceId'] ?? loan['syncSource'],
// //
// //         'syncStatus': 'synced',
// //
// //         'syncError': loan['syncError'],
// //       };
// //     })
// //         .toList();
// //   }
// //
// //   // Upload pending records to server
// //   Future<SyncResult> uploadPendingRecords() async {
// //     print('📤 Starting upload...');
// //     final pendingRecords = await _syncQueue.getPendingRecords();
// //     print('📋 Pending records: ${pendingRecords.length}');
// //
// //     if (pendingRecords.isEmpty) {
// //       return SyncResult.success({'message': 'No pending records', 'total': 0});
// //     }
// //
// //     // 🔥 CRITICAL: Sort records by dependency order
// //     final sortedRecords = _sortByDependency(pendingRecords);
// //
// //     final uploadData = _prepareUploadData(sortedRecords);
// //     print('📦 Upload payload keys: ${uploadData.keys.join(', ')}');
// //     print('📦 Purchases: ${uploadData['purchases']?.length ?? 0}');
// //     print('📦 Bales: ${uploadData['bales']?.length ?? 0}');
// //     print('📦 Rebales: ${uploadData['rebales']?.length ?? 0}');
// //     print('📦 RebaleBales: ${uploadData['rebaleBales']?.length ?? 0}');
// //     print('📦 Transports: ${uploadData['transports']?.length ?? 0}');
// //     print('📦 TransportRebales: ${uploadData['transportRebales']?.length ?? 0}');
// //     print('📦 FarmerLoans: ${uploadData['farmerLoans']?.length ?? 0}');
// //     print('📦 LoanDeductions: ${uploadData['loanDeductions']?.length ?? 0}');
// //
// //     try {
// //       final response = await _apiClient.post('/sync/upload', uploadData);
// //       print('📨 Upload response: success=${response['success']}');
// //       print('📨 Summary: ${response['summary']}');
// //
// //       if (response['success'] == true) {
// //         await _syncQueue.markAsSynced(pendingRecords);
// //         return SyncResult.success(response['summary']);
// //       }
// //
// //       return SyncResult.failure(response['message'] ?? 'Upload failed');
// //     } catch (e) {
// //       print('❌ Upload error: $e');
// //       await _syncQueue.incrementRetryAttempts(pendingRecords);
// //       return SyncResult.failure(e.toString());
// //     }
// //   }
// //
// //   // 🔥 Sort records so parents are uploaded before children
// //   List<SyncRecord> _sortByDependency(List<SyncRecord> records) {
// //     final dependencyOrder = [
// //       'purchases',
// //       'bales',
// //       'rebales',
// //       'rebale_bales',
// //       'transports',
// //       'transport_rebales',
// //       'farmer_loans',
// //       'loan_deductions',
// //     ];
// //
// //     records.sort((a, b) {
// //       final indexA = dependencyOrder.indexOf(a.tableName);
// //       final indexB = dependencyOrder.indexOf(b.tableName);
// //       if (indexA == -1) return 1;
// //       if (indexB == -1) return -1;
// //       return indexA.compareTo(indexB);
// //     });
// //
// //     return records;
// //   }
// //
// //   Map<String, dynamic> _prepareUploadData(List<SyncRecord> records) {
// //     final uploadData = <String, List<Map<String, dynamic>>>{
// //       'purchases': [],
// //       'bales': [],
// //       'rebales': [],
// //       'rebaleBales': [],
// //       'transports': [],
// //       'transportRebales': [],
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
// //       final apiTableName = _getApiTableName(record.tableName);
// //
// //       if (apiTableName != null && uploadData.containsKey(apiTableName)) {
// //         // 🔥 Special handling: Extract bales from purchases
// //         if (record.tableName == 'purchases' && convertedData.containsKey('bales')) {
// //           final purchaseBales = convertedData['bales'] as List? ?? [];
// //           final balesList = uploadData['bales']!;
// //
// //           for (final bale in purchaseBales) {
// //             if (bale is Map) {
// //               final baleMap = Map<String, dynamic>.from(bale);
// //               // Convert purchaseId to global ID
// //               baleMap['purchaseId'] = convertedData['id'];
// //               baleMap['id'] = '${deviceId}-${baleMap['id']}';
// //               baleMap['originalDeviceId'] = deviceId;
// //               baleMap['originalLocalId'] = baleMap['id'];
// //               baleMap['syncSource'] = 'mobile';
// //               balesList.add(baleMap);
// //             }
// //           }
// //
// //           // Remove bales from purchase data
// //           convertedData.remove('bales');
// //         }
// //
// //         // 🔥 Special handling: Extract loanDeductions from purchases
// //         if (record.tableName == 'purchases' && record.data.containsKey('loanDeducted')) {
// //           final loanDeducted = (record.data['loanDeducted'] as num?)?.toDouble() ?? 0;
// //           final farmerLoanId = (record.data['farmerLoanId'] as num?)?.toInt();
// //
// //           if (loanDeducted > 0 && farmerLoanId != null && farmerLoanId > 0) {
// //             final deduction = {
// //               'purchaseId': convertedData['id'],
// //               'farmerLoanId': '${deviceId}-$farmerLoanId',
// //               'deductedAmount': loanDeducted,
// //               'deductionDate': record.data['purchaseDate'] ?? DateTime.now().toIso8601String(),
// //               'syncStatus': 'pending',
// //               'deviceId': deviceId,
// //               'syncSource': 'mobile',
// //             };
// //             uploadData['loanDeductions']!.add(deduction);
// //           }
// //         }
// //
// //         uploadData[apiTableName]!.add(convertedData);
// //       }
// //     }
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
// //   Future<void> _replaceTable(DatabaseExecutor txn, String table, List<dynamic> data) async {
// //     if (data.isEmpty) return;
// //
// //     await txn.delete(table);
// //
// //     for (final row in data) {
// //       final original = row as Map<String, dynamic>;
// //       // Remove nested objects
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
// //   int _getCurrentUserIdSync() => 1;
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
//
// // lib/core/sync/sync_service.dart
// import 'dart:convert';
// import 'package:sqflite/sqflite.dart';
// import 'package:ukulima_mobile_v1/config/app_config.dart';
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
//           await _replaceTable(txn, 'farmers', data['farmers'] ?? []);
//
//           // For farmerLoans, keep server IDs
//           if (data['farmerLoans'] != null) {
//             // // await _replaceTable(txn, 'farmer_loans', data['farmerLoans']);
//             // final cleanedLoans = transformFarmerLoans(data['farmerLoans']);
//             // await _replaceTable(txn, 'farmer_loans', cleanedLoans,);
//           }
//
//           if (data['settings'] != null) {
//             print('Settings data: ${data['settings']}');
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
//     // Sort records by dependency order
//     final sortedRecords = _sortByDependency(pendingRecords);
//
//     final uploadData = await _prepareUploadData(sortedRecords);
//
//     print('📦 Upload payload:');
//     print('   purchases: ${uploadData['purchases']?.length ?? 0}');
//     print('   bales: ${uploadData['bales']?.length ?? 0}');
//     print('   rebales: ${uploadData['rebales']?.length ?? 0}');
//     print('   rebaleBales: ${uploadData['rebaleBales']?.length ?? 0}');
//     print('   transports: ${uploadData['transports']?.length ?? 0}');
//     print('   transportRebales: ${uploadData['transportRebales']?.length ?? 0}');
//     print('   farmerLoans: ${uploadData['farmerLoans']?.length ?? 0}');
//     print('   loanDeductions: ${uploadData['loanDeductions']?.length ?? 0}');
//
//     try {
//       final response = await _apiClient.post('/sync/upload', uploadData);
//       print('📨 Upload response: success=${response['success']}');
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
//         // 'id': loan['id'],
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
//         // 'syncStatus': 'pending',
//         'syncStatus': 'synced',
//
//         'syncError': loan['syncError'],
//       };
//     })
//         .toList();
//   }
//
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
//   // 🔥 FIX: Load bales from database directly instead of extracting from purchase data
//   Future<Map<String, dynamic>> _prepareUploadData(List<SyncRecord> records) async {
//     final db = await _database.database;
//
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
//     // Track which purchase IDs we've already added bales for
//     final processedBaleIds = <int>{};
//
//     for (final record in records) {
//       final apiTableName = _getApiTableName(record.tableName);
//
//       if (apiTableName == null || !uploadData.containsKey(apiTableName)) {
//         continue;
//       }
//
//       switch (record.tableName) {
//         case 'purchases':
//         // Process purchase
//           final purchaseData = IdConverter.toGlobalId(record.data, 'purchases', deviceId);
//
//           // 🔥 FIX: Load bales for this purchase from database with ACTUAL IDs
//           final purchaseId = int.tryParse(record.recordId) ?? 0;
//
//           if (purchaseId > 0 && !processedBaleIds.contains(purchaseId)) {
//             final dbBales = await db.query(
//               'bales',
//               where: 'purchaseId = ?',
//               whereArgs: [purchaseId],
//             );
//
//             for (final dbBale in dbBales) {
//               final baleData = Map<String, dynamic>.from(dbBale);
//               final baleLocalId = baleData['id'];
//
//               // Convert to global ID
//               final globalBaleId = '${deviceId}-$baleLocalId';
//               baleData['id'] = globalBaleId;
//               baleData['purchaseId'] = '${deviceId}-$purchaseId';
//               baleData['originalDeviceId'] = deviceId;
//               baleData['originalLocalId'] = baleLocalId;
//               baleData['syncSource'] = 'mobile';
//
//               uploadData['bales']!.add(baleData);
//             }
//             processedBaleIds.add(purchaseId);
//           }
//
//           // Remove bales from purchase data (they're sent separately)
//           purchaseData.remove('bales');
//           purchaseData.remove('farmerLoanId');
//           uploadData['purchases']!.add(purchaseData);
//           break;
//
//         case 'loan_deductions':
//           final deductionData = IdConverter.toGlobalId(record.data, 'loan_deductions', deviceId);
//           uploadData['loanDeductions']!.add(deductionData);
//           break;
//
//         default:
//           final convertedData = IdConverter.toGlobalId(record.data, record.tableName, deviceId);
//           uploadData[apiTableName]!.add(convertedData);
//           break;
//       }
//     }
//
//     // 🔥 Also process loan deductions from purchases
//     for (final record in records) {
//       if (record.tableName == 'purchases') {
//         final data = record.data;
//         final loanDeducted = (data['loanDeducted'] as num?)?.toDouble() ?? 0;
//         final farmerLoanId = data['farmerLoanId'];
//         final purchaseLocalId = int.tryParse(record.recordId);
//
//         if (loanDeducted > 0 && farmerLoanId != null && purchaseLocalId != null) {
//           // Check if we already have this deduction
//           final existingDeduction = uploadData['loanDeductions']!.any(
//                   (d) => d['purchaseId'] == '${deviceId}-$purchaseLocalId'
//           );
//
//           if (!existingDeduction) {
//             uploadData['loanDeductions']!.add({
//               'id': '${deviceId}-deduction-$purchaseLocalId',
//               'purchaseId': '${deviceId}-$purchaseLocalId',
//               'farmerLoanId': '${deviceId}-$farmerLoanId',
//               'deductedAmount': loanDeducted,
//               'deductionDate': data['purchaseDate'] ?? DateTime.now().toIso8601String(),
//               'syncStatus': 'pending',
//               'deviceId': deviceId,
//               'originalDeviceId': deviceId,
//               'originalLocalId': purchaseLocalId,
//               'syncSource': 'mobile',
//             });
//           }
//         }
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
//     return result.isNotEmpty ? (result.first['id'] as int?) ?? 1 : 1;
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
//     return result.isNotEmpty ? (result.first['locationId'] as int?) ?? 1 : 1;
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
import 'package:ukulima_mobile_v1/models/role.dart';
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
  // 🔥 Store the user ID on initialization
  int? _cachedUserId;

  // Download reference data from server
  Future<SyncResult> downloadReferenceData() async {
    try {
      final user = await _getCurrentUser();

      final userId = user?['id'] ?? 1;

      final role = user?['role'];

      int? locationId;
      if (role == 'buyer' || role == 'Data Clerk' ) {
        locationId = user?['cppId'];
      } else if (role == 'officer') {
        locationId = user?['extensionId'];
      } else {
        locationId = user?['locationId'];
      }
      // ---------------
      if (user == null) {
        final userId = await _getCurrentUserId();
        final locationId1 = await _getUserLocationId();
        final locationId2 = await _getRoleBasedUserLocationId();
      }
      // ---------------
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
          print('Locations Imepita');
          await _replaceTable(txn, 'warehouses', data['warehouses'] ?? []);
          print('warehouses Imepita');
          await _replaceTable(txn, 'crops', data['crops'] ?? []);
          print('crops Imepita');
          await _replaceTable(txn, 'grades', data['grades'] ?? []);
          print('grades Imepita');
          await _replaceTable(txn, 'crop_grade_prices', data['crop_grade_prices'] ?? []);
          print('crop_grade_prices Imepita');
          await _replaceTable(txn, 'loans', data['loans'] ?? []);
          print('loans Imepita');
          await _replaceTable(txn, 'roles', (data['roles'] as List? ?? [])
              .map((e) => Role.fromJson(e).toMap())
              .toList());
          print('roles Imepita');
          // await _replaceTable(txn, 'users', data['users'] ?? []);
          // print('users Imepita');
          await _replaceTable(txn, 'farmers', data['farmers'] ?? []);
          print('farmers Imepita');

          if (data['farmerLoans'] != null) {
            final cleanedLoans = await transformFarmerLoans(data['farmerLoans'],txn);
            print('farmerLoans Imepita');
            await _upsertTable(txn, 'farmer_loans', cleanedLoans);
            print('upsert Imepita');
          }

          if (data['settings'] != null) {
            print('Settings data: deduct=${data['settings']['deductionPercentage']}');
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

    // 🔥 Get actual user ID before preparing upload data
    final userId = await _getCurrentUserId();
    final uploadData = await _prepareUploadData(sortedRecords,userId);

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

  List<Map<String, dynamic>> transformFarmerLoans1(List<dynamic> farmerLoans) {
    return farmerLoans
        .where((loan) {
      final originalDeviceId = loan['originalDeviceId'];
      // Ignore the records that their ids are present in local farmerloans table

      // Ignore records created by this same device
      if (originalDeviceId == AppConfig.deviceId) return false;
      return true;
    })
        .map<Map<String, dynamic>>((loan) {
      return {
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
  // ==================== TRANSFORM FARMER LOANS ====================
// 🔥 Since local IDs are auto-increment, we check by originalDeviceId + originalLocalId
  Future<List<Map<String, dynamic>>> transformFarmerLoans(
      List<dynamic> farmerLoans,
      DatabaseExecutor txn,
      ) async {
    // Get all local farmer loans with their original tracking info
    final localLoans = await txn.query(
      'farmer_loans',
      columns: ['id', 'originalDeviceId', 'originalLocalId', 'deviceId'],
    );

    // Build a set of "deviceId-originalLocalId" for quick lookup
    final localLoanTracker = <String>{};
    for (final loan in localLoans) {
      final deviceId = loan['deviceId'] as String? ?? '';
      final originalDeviceId = loan['originalDeviceId'] as String? ?? '';
      final originalLocalId = loan['originalLocalId'];

      // Track by device that created it
      if (originalDeviceId.isNotEmpty && originalLocalId != null) {
        localLoanTracker.add('$originalDeviceId-$originalLocalId');
      }
      // Also track by own device ID + local ID
      if (deviceId.isNotEmpty && loan['id'] != null) {
        localLoanTracker.add('$deviceId-${loan['id']}');
      }
    }

    final cleanedLoans = <Map<String, dynamic>>[];

    for (final loan in farmerLoans) {
      final serverLoanId = loan['id'];
      final originalDeviceId = loan['originalDeviceId'] as String?;
      final originalLocalId = loan['originalLocalId'];
      final deviceId = loan['deviceId'] as String?;

      // 🔥 Check if this loan already exists locally
      bool alreadyExists = false;

      // Check by originalDeviceId + originalLocalId
      if (originalDeviceId != null && originalLocalId != null) {
        if (localLoanTracker.contains('$originalDeviceId-$originalLocalId')) {
          alreadyExists = true;
          print('⏭️ Skipping farmerLoan server#$serverLoanId (exists locally by origin: $originalDeviceId-$originalLocalId)');
        }
      }

      // Check by this device's ID
      if (deviceId != null && deviceId == AppConfig.deviceId) {
        alreadyExists = true;
        print('⏭️ Skipping farmerLoan server#$serverLoanId (created by this device: $deviceId)');
      }

      if (alreadyExists) continue;

      // 🔥 Don't include server's 'id' - let local auto-increment assign it
      cleanedLoans.add({
        // NO 'id' field - let SQLite auto-increment
        'farmerId': loan['farmerId'],
        'officerId': loan['officerId'],
        'loanId': loan['loanId'],
        'quantity': loan['quantity'],
        'totalAmount': loan['totalAmount'],
        'remainingDebt': loan['remainingDebt'],
        'issuedDate': loan['issuedDate'],
        'status': loan['status'] ?? 'active',
        'createdAt': loan['createdAt'],
        'updatedAt': loan['updatedAt'],
        // 🔥 Store tracking info so we can deduplicate on next sync
        'originalDeviceId': originalDeviceId ?? deviceId ?? 'server',
        'originalLocalId': serverLoanId, // Server's ID
        'syncStatus': 'synced',
        'syncError': null,
        'deviceId': originalDeviceId ?? deviceId ?? 'server',
      });
    }

    print('📊 FarmerLoans: ${farmerLoans.length} from server -> ${cleanedLoans.length} new (filtered ${farmerLoans.length - cleanedLoans.length})');
    return cleanedLoans;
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

  // 🔥 Prepare upload data - Handles all table types including loan_deductions
  Future<Map<String, dynamic>> _prepareUploadData(List<SyncRecord> records, userId) async {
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
          final purchaseId = int.tryParse(record.recordId) ?? 0;

          // Load bales for this purchase from database with ACTUAL IDs
          if (purchaseId > 0 && !processedBaleIds.contains(purchaseId)) {
            final dbBales = await db.query(
              'bales',
              where: 'purchaseId = ?',
              whereArgs: [purchaseId],
            );

            for (final dbBale in dbBales) {
              final baleData = Map<String, dynamic>.from(dbBale);
              final baleLocalId = baleData['id'];
              baleData['id'] = '${deviceId}-$baleLocalId';
              baleData['purchaseId'] = '${deviceId}-$purchaseId';
              baleData['originalDeviceId'] = deviceId;
              baleData['originalLocalId'] = baleLocalId;
              baleData['syncSource'] = 'mobile';
              uploadData['bales']!.add(baleData);
            }
            processedBaleIds.add(purchaseId);
          }

          // Remove nested data before sending
          purchaseData.remove('bales');
          purchaseData.remove('farmerLoanId');
          purchaseData.remove('deductionRecords');
          uploadData['purchases']!.add(purchaseData);
          break;

        case 'loan_deductions':
        // 🔥 Process loan deductions directly from sync queue
          final deductionData = IdConverter.toGlobalId(record.data, 'loan_deductions', deviceId);
          uploadData['loanDeductions']!.add(deductionData);
          break;

        case 'rebale_bales':
          final junctionData = IdConverter.toGlobalId(record.data, 'rebale_bales', deviceId);
          uploadData['rebaleBales']!.add(junctionData);
          break;

        case 'transport_rebales':
          final junctionData = IdConverter.toGlobalId(record.data, 'transport_rebales', deviceId);
          uploadData['transportRebales']!.add(junctionData);
          break;

        default:
          final convertedData = IdConverter.toGlobalId(record.data, record.tableName, deviceId);
          uploadData[apiTableName]!.add(convertedData);
          break;
      }
    }

    // 🔥 FALLBACK: Load loan deductions from database for any purchases that had deductions
    // but the individual deduction records weren't in the sync queue yet
    for (final record in records) {
      if (record.tableName == 'purchases') {
        final purchaseLocalId = int.tryParse(record.recordId);

        if (purchaseLocalId != null) {
          // Query loan_deductions table for this purchase
          final dbDeductions = await db.query(
            'loan_deductions',
            where: 'purchaseId = ?',
            whereArgs: [purchaseLocalId],
          );

          for (final dbDeduction in dbDeductions) {
            final deductionLocalId = dbDeduction['id'];
            final globalDeductionId = '${deviceId}-$deductionLocalId';

            // Check if already in upload list
            final alreadyAdded = uploadData['loanDeductions']!.any(
                  (d) => d['id'] == globalDeductionId,
            );

            if (!alreadyAdded) {
              final deductionData = Map<String, dynamic>.from(dbDeduction);
              deductionData['id'] = globalDeductionId;
              deductionData['purchaseId'] = '${deviceId}-$purchaseLocalId';

              // Convert farmerLoanId if present
              final farmerLoanId = deductionData['farmerLoanId'];
              if (farmerLoanId != null) {
                deductionData['farmerLoanId'] = '${deviceId}-$farmerLoanId';
              }

              deductionData['originalDeviceId'] = deviceId;
              deductionData['originalLocalId'] = deductionLocalId;
              deductionData['syncSource'] = 'mobile';

              uploadData['loanDeductions']!.add(deductionData);
              print('📤 Added loan deduction from DB fallback: #$deductionLocalId');
            }
          }
        }
      }
    }

    return {
      'userId': userId,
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

  // ==================== UPSERT TABLE METHOD ====================
  // 🔥 Updates if record exists (by id), inserts if not present
// 🔥 For tables with auto-increment IDs
  Future<void> _upsertTable(DatabaseExecutor txn, String table, List<dynamic> data) async {
    if (data.isEmpty) return;

    for (final row in data) {
      final original = row as Map<String, dynamic>;
      final map = Map<String, dynamic>.from(original)
        ..removeWhere((key, value) => value is Map || value is List);

      final recordId = map['id'];
      final originalDeviceId = map['originalDeviceId'];
      final originalLocalId = map['originalLocalId'];

      // 🔥 For tables with auto-increment, check by tracking fields
      if (table == 'farmer_loans' || table == 'settings') {
        bool exists = false;

        if (recordId != null && recordId != 0) {
          // Check by id first
          final existing = await txn.query(table, where: 'id = ?', whereArgs: [recordId]);
          if (existing.isNotEmpty) exists = true;
        }

        if (!exists && originalDeviceId != null && originalLocalId != null) {
          // Check by original device tracking
          final existing = await txn.query(
            table,
            where: 'originalDeviceId = ? AND originalLocalId = ?',
            whereArgs: [originalDeviceId, originalLocalId],
          );
          if (existing.isNotEmpty) exists = true;
        }

        if (!exists) {
          // 🔥 INSERT - Don't include 'id' for auto-increment tables
          final insertMap = Map<String, dynamic>.from(map);
          insertMap.remove('id'); // Let SQLite auto-increment

          final columns = insertMap.keys.join(', ');
          final placeholders = List.filled(insertMap.keys.length, '?').join(', ');
          final values = insertMap.values.toList();

          await txn.rawInsert(
            'INSERT INTO $table ($columns) VALUES ($placeholders)',
            values,
          );
          print('➕ Inserted $table (tracked by $originalDeviceId-$originalLocalId)');
        } else {
          // 🔥 UPDATE existing
          final updateMap = Map<String, dynamic>.from(map);
          updateMap.remove('id');
          updateMap.remove('createdAt');
          updateMap.remove('originalDeviceId');
          updateMap.remove('originalLocalId');

          if (recordId != null && recordId != 0) {
            await txn.update(table, updateMap, where: 'id = ?', whereArgs: [recordId]);
          } else if (originalDeviceId != null && originalLocalId != null) {
            await txn.update(
              table,
              updateMap,
              where: 'originalDeviceId = ? AND originalLocalId = ?',
              whereArgs: [originalDeviceId, originalLocalId],
            );
          }
          print('🔄 Updated $table (tracked by $originalDeviceId-$originalLocalId)');
        }
      } else {
        // For reference tables (locations, crops, etc.) - use REPLACE
        final columns = map.keys.join(', ');
        final placeholders = List.filled(map.keys.length, '?').join(', ');
        final values = map.values.toList();

        await txn.rawInsert(
          'INSERT OR REPLACE INTO $table ($columns) VALUES ($placeholders)',
          values,
        );
      }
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

  Future<Map<String, dynamic>?> _getCurrentUser() async {
    final db = await _database.database;

    final result = await db.query(
      'users',
      where: 'isLoggedIn = ?',
      whereArgs: [1],
      limit: 1,
    );

    return result.isNotEmpty ? result.first : null;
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

  Future<int> _getRoleBasedUserLocationId() async {
    final db = await _database.database;

    final result = await db.query(
      'users',
      columns: ['role', 'locationId', 'cppId', 'extensionId'],
      where: 'isLoggedIn = ?',
      whereArgs: [1],
      limit: 1,
    );

    if (result.isEmpty) return 1;

    final user = result.first;

    final String? role = user['role'] as String?;
    final int? locationId = user['locationId'] as int?;
    final int? cppId = user['cppId'] as int?;
    final int? extensionId = user['extensionId'] as int?;

    if (role != 'buyer' && role != 'officer' && role != 'Data Clerk') {
      return locationId ?? 1;
    } else if (role == 'buyer'||role == 'Data Clerk') {
      return cppId ?? 1;
    } else if (role == 'officer') {
      return extensionId ?? 1;
    }

    return 1;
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