// // // // lib/repositories/loan_repository.dart
// // // import '../core/database/app_database.dart';
// // // import '../core/sync/sync_queue.dart';
// // // import '../models/loan.dart';
// // // import '../config/app_config.dart';
// // // import '../core/utils/logger.dart';
// // //
// // // class LoanRepository {
// // //   final AppDatabase _database = AppDatabase();
// // //   final SyncQueue _syncQueue = SyncQueue();
// // //
// // //   Future<List<Loan>> getLoanTypes() async {
// // //     final db = await _database.database;
// // //
// // //     final result = await db.query('loans', orderBy: 'name ASC');
// // //     return result.map((json) => Loan.fromJson(json)).toList();
// // //   }
// // //
// // //   Future<FarmerLoan?> assignLoan(FarmerLoan farmerLoan) async {
// // //     final db = await _database.database;
// // //
// // //     try {
// // //       await db.transaction((txn) async {
// // //         // Insert farmer loan
// // //         final loanData = farmerLoan.toJson();
// // //         loanData['syncStatus'] = 'pending';
// // //         loanData['deviceId'] = AppConfig.deviceId;
// // //         loanData['createdAt'] = DateTime.now().toIso8601String();
// // //         loanData['updatedAt'] = DateTime.now().toIso8601String();
// // //
// // //         final loanId = await txn.insert('farmer_loans', loanData);
// // //
// // //         // Update farmer total debt
// // //         final farmerResult = await txn.query(
// // //           'farmers',
// // //           columns: ['totalDebt'],
// // //           where: 'id = ?',
// // //           whereArgs: [farmerLoan.farmerId],
// // //         );
// // //
// // //         if (farmerResult.isNotEmpty) {
// // //           final currentDebt = farmerResult.first['totalDebt'] as double? ?? 0;
// // //           final newDebt = currentDebt + farmerLoan.totalAmount;
// // //
// // //           await txn.update(
// // //             'farmers',
// // //             {'totalDebt': newDebt, 'syncStatus': 'pending'},
// // //             where: 'id = ?',
// // //             whereArgs: [farmerLoan.farmerId],
// // //           );
// // //         }
// // //
// // //         // Add to sync queue
// // //         await _syncQueue.addToQueue(
// // //           tableName: 'farmer_loans',
// // //           recordId: loanId.toString(),
// // //           operation: 'CREATE',
// // //           data: loanData,
// // //         );
// // //       });
// // //
// // //       Logger.info('Loan assigned locally to farmer ${farmerLoan.farmerId}');
// // //       return farmerLoan;
// // //     } catch (e) {
// // //       Logger.error('Assign loan error', e);
// // //       return null;
// // //     }
// // //   }
// // //
// // //   Future<List<FarmerLoan>> getFarmerLoans(int farmerId) async {
// // //     final db = await _database.database;
// // //
// // //     final result = await db.query(
// // //       'farmer_loans',
// // //       where: 'farmerId = ?',
// // //       whereArgs: [farmerId],
// // //       orderBy: 'issuedDate DESC',
// // //     );
// // //
// // //     return result.map((json) => FarmerLoan.fromJson(json)).toList();
// // //   }
// // //
// // //   Future<FarmerLoan?> getActiveLoan(int farmerId) async {
// // //     final db = await _database.database;
// // //
// // //     final result = await db.query(
// // //       'farmer_loans',
// // //       where: 'farmerId = ? AND remainingDebt > 0 AND status = ?',
// // //       whereArgs: [farmerId, 'active'],
// // //       orderBy: 'issuedDate DESC',
// // //       limit: 1,
// // //     );
// // //
// // //     if (result.isNotEmpty) {
// // //       return FarmerLoan.fromJson(result.first);
// // //     }
// // //
// // //     return null;
// // //   }
// // // }
// // // lib/repositories/loan_repository.dart
// // // Add getActiveLoan method
// //
// // import '../core/database/app_database.dart';
// // import '../core/sync/sync_queue.dart';
// // import '../models/loan.dart';
// // import '../config/app_config.dart';
// // import '../core/utils/logger.dart';
// //
// // class LoanRepository {
// //   final AppDatabase _database = AppDatabase();
// //   final SyncQueue _syncQueue = SyncQueue();
// //
// //   Future<List<Loan>> getLoanTypes() async {
// //     final db = await _database.database;
// //     final result = await db.query('loans', orderBy: 'name ASC');
// //     return result.map((json) => Loan.fromJson(json)).toList();
// //   }
// //
// //   Future<FarmerLoan?> getActiveLoan(int farmerId) async {
// //     final db = await _database.database;
// //
// //     final result = await db.query(
// //       'farmer_loans',
// //       where: 'farmerId = ? AND remainingDebt > 0 AND status = ?',
// //       whereArgs: [farmerId, 'active'],
// //       orderBy: 'issuedDate DESC',
// //       limit: 1,
// //     );
// //
// //     if (result.isNotEmpty) {
// //       return FarmerLoan.fromJson(result.first);
// //     }
// //
// //     return null;
// //   }
// //
// //   Future<List<FarmerLoan>> getFarmerLoans(int farmerId) async {
// //     final db = await _database.database;
// //
// //     final result = await db.query(
// //       'farmer_loans',
// //       where: 'farmerId = ?',
// //       whereArgs: [farmerId],
// //       orderBy: 'issuedDate DESC',
// //     );
// //
// //     return result.map((json) => FarmerLoan.fromJson(json)).toList();
// //   }
// //
// //   Future<FarmerLoan?> assignLoan(FarmerLoan farmerLoan) async {
// //     final db = await _database.database;
// //
// //     try {
// //       await db.transaction((txn) async {
// //         final loanData = farmerLoan.toJson();
// //         loanData['syncStatus'] = 'pending';
// //         loanData['deviceId'] = AppConfig.deviceId;
// //         loanData['createdAt'] = DateTime.now().toIso8601String();
// //         loanData['updatedAt'] = DateTime.now().toIso8601String();
// //         loanData.remove('id');
// //
// //         final loanId = await txn.insert('farmer_loans', loanData);
// //
// //         // Update farmer total debt
// //         final farmerResult = await txn.query(
// //           'farmers',
// //           columns: ['totalDebt'],
// //           where: 'id = ?',
// //           whereArgs: [farmerLoan.farmerId],
// //         );
// //
// //         if (farmerResult.isNotEmpty) {
// //           final currentDebt = (farmerResult.first['totalDebt'] as num?)?.toDouble() ?? 0;
// //           final newDebt = currentDebt + farmerLoan.totalAmount;
// //
// //           await txn.update(
// //             'farmers',
// //             {
// //               'totalDebt': newDebt,
// //               'syncStatus': 'pending',
// //               'updatedAt': DateTime.now().toIso8601String(),
// //             },
// //             where: 'id = ?',
// //             whereArgs: [farmerLoan.farmerId],
// //           );
// //         }
// //
// //         await _syncQueue.addToQueue(
// //           tableName: 'farmer_loans',
// //           recordId: loanId.toString(),
// //           operation: 'CREATE',
// //           data: {...loanData, 'id': loanId},
// //         );
// //       });
// //
// //       Logger.info('Loan assigned locally to farmer ${farmerLoan.farmerId}');
// //       return farmerLoan;
// //     } catch (e) {
// //       Logger.error('Assign loan error', e);
// //       return null;
// //     }
// //   }
// // }
// // lib/repositories/loan_repository.dart
// // Fixed version with transaction support
//
// import '../core/database/app_database.dart';
// import '../core/sync/sync_queue.dart';
// import '../models/loan.dart';
// import '../config/app_config.dart';
// import '../core/utils/logger.dart';
//
// class LoanRepository {
//   final AppDatabase _database = AppDatabase();
//   final SyncQueue _syncQueue = SyncQueue();
//
//   Future<List<Loan>> getLoanTypes() async {
//     final db = await _database.database;
//     final result = await db.query('loans', orderBy: 'name ASC');
//     return result.map((json) => Loan.fromJson(json)).toList();
//   }
//
//   Future<FarmerLoan?> getActiveLoan(int farmerId) async {
//     final db = await _database.database;
//
//     final result = await db.query(
//       'farmer_loans',
//       where: 'farmerId = ? AND remainingDebt > 0 AND status = ?',
//       whereArgs: [farmerId, 'active'],
//       orderBy: 'issuedDate DESC',
//       limit: 1,
//     );
//
//     if (result.isNotEmpty) {
//       return FarmerLoan.fromJson(result.first);
//     }
//
//     return null;
//   }
//
//   Future<List<FarmerLoan>> getFarmerLoans(int farmerId) async {
//     final db = await _database.database;
//
//     final result = await db.query(
//       'farmer_loans',
//       where: 'farmerId = ?',
//       whereArgs: [farmerId],
//       orderBy: 'issuedDate DESC',
//     );
//
//     return result.map((json) => FarmerLoan.fromJson(json)).toList();
//   }
//
//   Future<FarmerLoan?> assignLoan(FarmerLoan farmerLoan) async {
//     final db = await _database.database;
//
//     try {
//       int? loanId;
//
//       await db.transaction((txn) async {
//         final loanData = farmerLoan.toJson();
//         loanData['syncStatus'] = 'pending';
//         loanData['deviceId'] = AppConfig.deviceId;
//         loanData['createdAt'] = DateTime.now().toIso8601String();
//         loanData['updatedAt'] = DateTime.now().toIso8601String();
//         loanData.remove('id');
//
//         loanId = await txn.insert('farmer_loans', loanData);
//
//         // Update farmer total debt
//         final farmerResult = await txn.query(
//           'farmers',
//           columns: ['totalDebt'],
//           where: 'id = ?',
//           whereArgs: [farmerLoan.farmerId],
//         );
//
//         if (farmerResult.isNotEmpty) {
//           final currentDebt = (farmerResult.first['totalDebt'] as num?)?.toDouble() ?? 0;
//           final newDebt = currentDebt + farmerLoan.totalAmount;
//
//           await txn.update(
//             'farmers',
//             {
//               'totalDebt': newDebt,
//               'syncStatus': 'pending',
//               'updatedAt': DateTime.now().toIso8601String(),
//             },
//             where: 'id = ?',
//             whereArgs: [farmerLoan.farmerId],
//           );
//         }
//
//         // 🔥 FIX: Use transaction-aware sync queue
//         await _syncQueue.addToQueueWithTransaction(
//           txn: txn,
//           tableName: 'farmer_loans',
//           recordId: loanId.toString(),
//           operation: 'CREATE',
//           data: {...loanData, 'id': loanId},
//         );
//       });
//
//       Logger.info('Loan assigned locally to farmer ${farmerLoan.farmerId}');
//       return farmerLoan;
//     } catch (e) {
//       Logger.error('Assign loan error', e);
//       return null;
//     }
//   }
// }
// lib/repositories/loan_repository.dart
// Fixed: Return ALL active loans for a farmer

import '../core/database/app_database.dart';
import '../core/sync/sync_queue.dart';
import '../models/loan.dart';
import '../config/app_config.dart';
import '../core/utils/logger.dart';

class LoanRepository {
  final AppDatabase _database = AppDatabase();
  final SyncQueue _syncQueue = SyncQueue();

  Future<List<Loan>> getLoanTypes() async {
    final db = await _database.database;
    final result = await db.query('loans', orderBy: 'name ASC');
    return result.map((json) => Loan.fromJson(json)).toList();
  }

  // 🔥 FIXED: Return ALL active loans instead of just one
  Future<List<FarmerLoan>> getActiveLoans(int farmerId) async {
    final db = await _database.database;

    final result = await db.query(
      'farmer_loans',
      where: 'farmerId = ? AND remainingDebt > 0 AND status = ?',
      whereArgs: [farmerId, 'active'],
      orderBy: 'issuedDate DESC',
      // 🔥 REMOVED: limit: 1 - Now returns all active loans
    );

    return result.map((json) => FarmerLoan.fromJson(json)).toList();
  }

  // 🔥 Keep the old method for backward compatibility but deprecate it
  @Deprecated('Use getActiveLoans instead - returns all active loans')
  Future<FarmerLoan?> getActiveLoan(int farmerId) async {
    final loans = await getActiveLoans(farmerId);
    return loans.isNotEmpty ? loans.first : null;
  }

  // 🔥 NEW: Get total active debt across all active loans
  // Future<double> getTotalActiveDebt1(int farmerId) async {
  //   final loans = await getActiveLoans(farmerId);
  //   return loans.fold(0.0, (sum, loan) => sum + loan.remainingDebt);
  // }
  Future<double> getTotalActiveDebt(int farmerId) async {
    final loans = await getActiveLoans(farmerId);
    double total = 0.0;
    for (final loan in loans) {
      total += loan.remainingDebt;
    }
    return total;
  }

  // 🔥 NEW: Get all farmer loans (both active and completed)
  Future<List<FarmerLoan>> getFarmerLoans(int farmerId) async {
    final db = await _database.database;

    final result = await db.query(
      'farmer_loans',
      where: 'farmerId = ?',
      whereArgs: [farmerId],
      orderBy: 'issuedDate DESC',
    );

    return result.map((json) => FarmerLoan.fromJson(json)).toList();
  }

  Future<List<FarmerLoan>> getAllFarmerLoans() async {
    final db = await _database.database;

    final result = await db.query(
      'farmer_loans',
      orderBy: 'issuedDate DESC',
    );

    return result.map((json) => FarmerLoan.fromJson(json)).toList();
  }

  Future<FarmerLoan?> assignLoan(FarmerLoan farmerLoan) async {
    final db = await _database.database;

    try {
      int? loanId;

      await db.transaction((txn) async {
        final loanData = farmerLoan.toJson();
        loanData['syncStatus'] = 'pending';
        loanData['deviceId'] = AppConfig.deviceId;
        loanData['createdAt'] = DateTime.now().toIso8601String();
        loanData['updatedAt'] = DateTime.now().toIso8601String();
        loanData.remove('id');

        loanId = await txn.insert('farmer_loans', loanData);

        // Update farmer total debt
        final farmerResult = await txn.query(
          'farmers',
          columns: ['totalDebt'],
          where: 'id = ?',
          whereArgs: [farmerLoan.farmerId],
        );

        if (farmerResult.isNotEmpty) {
          final currentDebt = (farmerResult.first['totalDebt'] as num?)?.toDouble() ?? 0;
          final newDebt = currentDebt + farmerLoan.totalAmount;

          await txn.update(
            'farmers',
            {
              'totalDebt': newDebt,
              'syncStatus': 'pending',
              'updatedAt': DateTime.now().toIso8601String(),
            },
            where: 'id = ?',
            whereArgs: [farmerLoan.farmerId],
          );
        }

        await _syncQueue.addToQueueWithTransaction(
          txn: txn,
          tableName: 'farmer_loans',
          recordId: loanId.toString(),
          operation: 'CREATE',
          data: {...loanData, 'id': loanId},
        );
      });

      Logger.info('Loan assigned locally to farmer ${farmerLoan.farmerId}');
      return farmerLoan;
    } catch (e) {
      Logger.error('Assign loan error', e);
      return null;
    }
  }
}