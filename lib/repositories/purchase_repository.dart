// // // lib/repositories/purchase_repository.dart
// // import '../core/database/app_database.dart';
// // import '../core/sync/sync_queue.dart';
// // import '../models/purchase.dart';
// // import '../models/bale.dart';
// // import '../config/app_config.dart';
// // import '../core/utils/logger.dart';
// //
// // class PurchaseRepository {
// //   final AppDatabase _database = AppDatabase();
// //   final SyncQueue _syncQueue = SyncQueue();
// //
// //   Future<Purchase?> createPurchase(Purchase purchase, List<Bale> bales) async {
// //     final db = await _database.database;
// //
// //     try {
// //       await db.transaction((txn) async {
// //         // Insert purchase
// //         final purchaseData = purchase.toJson();
// //         purchaseData['syncStatus'] = 'pending';
// //         purchaseData['deviceId'] = AppConfig.deviceId;
// //         purchaseData['createdAt'] = DateTime.now().toIso8601String();
// //         purchaseData['updatedAt'] = DateTime.now().toIso8601String();
// //
// //         final purchaseId = await txn.insert('purchases', purchaseData);
// //
// //         // Insert bales
// //         for (final bale in bales) {
// //           final baleData = bale.toJson();
// //           baleData['purchaseId'] = purchaseId;
// //           baleData['syncStatus'] = 'pending';
// //           baleData['deviceId'] = AppConfig.deviceId;
// //           baleData['createdAt'] = DateTime.now().toIso8601String();
// //           baleData['updatedAt'] = DateTime.now().toIso8601String();
// //
// //           await txn.insert('bales', baleData);
// //         }
// //
// //         // Add to sync queue
// //         await _syncQueue.addToQueue(
// //           tableName: 'purchases',
// //           recordId: purchaseId.toString(),
// //           operation: 'CREATE',
// //           data: {...purchaseData, 'bales': bales.map((b) => b.toJson()).toList()},
// //         );
// //       });
// //
// //       Logger.info('Purchase created locally: ${purchase.receiptNumber}');
// //       return purchase;
// //     } catch (e) {
// //       Logger.error('Create purchase error', e);
// //       return null;
// //     }
// //   }
// //
// //   Future<List<Purchase>> getPurchases({int? farmerId}) async {
// //     final db = await _database.database;
// //
// //     var whereClause = '';
// //     final whereArgs = <dynamic>[];
// //
// //     if (farmerId != null) {
// //       whereClause = 'WHERE farmerId = ?';
// //       whereArgs.add(farmerId);
// //     }
// //
// //     final result = await db.rawQuery(
// //       'SELECT * FROM purchases $whereClause ORDER BY purchaseDate DESC',
// //       whereArgs,
// //     );
// //
// //     return result.map((json) => Purchase.fromJson(json)).toList();
// //   }
// //
// //   Future<List<Bale>> getBalesByPurchaseId(int purchaseId) async {
// //     final db = await _database.database;
// //
// //     final result = await db.query(
// //       'bales',
// //       where: 'purchaseId = ?',
// //       whereArgs: [purchaseId],
// //     );
// //
// //     return result.map((json) => Bale.fromJson(json)).toList();
// //   }
// //
// //   Future<int> getPendingPurchasesCount() async {
// //     final db = await _database.database;
// //
// //     final result = await db.rawQuery(
// //         "SELECT COUNT(*) as count FROM purchases WHERE syncStatus = 'pending'"
// //     );
// //
// //     return result.first['count'] as int? ?? 0;
// //   }
// // }
// //
// // lib/repositories/purchase_repository.dart
// // Updated version with proper transaction handling and loan deduction
//
// import '../core/database/app_database.dart';
// import '../core/sync/sync_queue.dart';
// import '../models/purchase.dart';
// import '../models/bale.dart';
// import '../config/app_config.dart';
// import '../core/utils/logger.dart';
// import '../core/utils/error_handler.dart';
//
// class PurchaseRepository {
//   final AppDatabase _database = AppDatabase();
//   final SyncQueue _syncQueue = SyncQueue();
//
//   Future<Purchase?> createPurchaseWithLoanDeduction(
//       Purchase purchase,
//       List<Bale> bales, {
//         int? farmerLoanId,
//         double loanDeducted = 0,
//       }) async {
//     final db = await _database.database;
//
//     try {
//       Purchase? createdPurchase;
//
//       await db.transaction((txn) async {
//         // Insert purchase
//         final purchaseData = purchase.toJson();
//         purchaseData['syncStatus'] = 'pending';
//         purchaseData['deviceId'] = AppConfig.deviceId;
//         purchaseData['createdAt'] = DateTime.now().toIso8601String();
//         purchaseData['updatedAt'] = DateTime.now().toIso8601String();
//         purchaseData.remove('id'); // Remove ID to let auto-increment work
//
//         final purchaseId = await txn.insert('purchases', purchaseData);
//
//         // Create purchase object with assigned ID
//         createdPurchase = Purchase(
//           id: purchaseId,
//           receiptNumber: purchase.receiptNumber,
//           farmerId: purchase.farmerId,
//           buyerId: purchase.buyerId,
//           clerkId: purchase.clerkId,
//           warehouseId: purchase.warehouseId,
//           totalMass: purchase.totalMass,
//           totalAmount: purchase.totalAmount,
//           loanDeducted: purchase.loanDeducted,
//           amountPaid: purchase.amountPaid,
//           purchaseDate: purchase.purchaseDate,
//           createdAt: purchase.createdAt,
//           updatedAt: purchase.updatedAt,
//           deviceId: purchase.deviceId,
//           bales: bales,
//           farmer: purchase.farmer,
//         );
//
//         // Insert bales
//         for (final bale in bales) {
//           final baleData = bale.toJson();
//           baleData.remove('id');
//           baleData['purchaseId'] = purchaseId;
//           baleData['syncStatus'] = 'pending';
//           baleData['deviceId'] = AppConfig.deviceId;
//           baleData['createdAt'] = DateTime.now().toIso8601String();
//           baleData['updatedAt'] = DateTime.now().toIso8601String();
//
//           await txn.insert('bales', baleData);
//         }
//
//         // Handle loan deduction if applicable
//         if (farmerLoanId != null && loanDeducted > 0) {
//           // Get current loan
//           final loanResult = await txn.query(
//             'farmer_loans',
//             where: 'id = ?',
//             whereArgs: [farmerLoanId],
//           );
//
//           if (loanResult.isNotEmpty) {
//             final loan = loanResult.first;
//             final currentRemaining = (loan['remainingDebt'] as num).toDouble();
//             final newRemaining = currentRemaining - loanDeducted;
//
//             // Update loan
//             await txn.update(
//               'farmer_loans',
//               {
//                 'remainingDebt': newRemaining > 0 ? newRemaining : 0,
//                 'status': newRemaining <= 0 ? 'completed' : 'active',
//                 'syncStatus': 'pending',
//                 'updatedAt': DateTime.now().toIso8601String(),
//               },
//               where: 'id = ?',
//               whereArgs: [farmerLoanId],
//             );
//
//             // Create loan deduction record
//             final deductionData = {
//               'purchaseId': purchaseId,
//               'farmerLoanId': farmerLoanId,
//               'deductedAmount': loanDeducted,
//               'deductionDate': purchase.purchaseDate.toIso8601String(),
//               'syncStatus': 'pending',
//               'deviceId': AppConfig.deviceId,
//               'createdAt': DateTime.now().toIso8601String(),
//               'updatedAt': DateTime.now().toIso8601String(),
//             };
//
//             await txn.insert('loan_deductions', deductionData);
//
//             // Update farmer's total debt
//             final farmerResult = await txn.query(
//               'farmers',
//               columns: ['totalDebt'],
//               where: 'id = ?',
//               whereArgs: [purchase.farmerId],
//             );
//
//             if (farmerResult.isNotEmpty) {
//               final currentDebt = (farmerResult.first['totalDebt'] as num?)?.toDouble() ?? 0;
//               final newDebt = currentDebt - loanDeducted;
//
//               await txn.update(
//                 'farmers',
//                 {
//                   'totalDebt': newDebt > 0 ? newDebt : 0,
//                   'syncStatus': 'pending',
//                   'updatedAt': DateTime.now().toIso8601String(),
//                 },
//                 where: 'id = ?',
//                 whereArgs: [purchase.farmerId],
//               );
//             }
//           }
//         }
//
//         // Add to sync queue
//         await _syncQueue.addToQueue(
//           tableName: 'purchases',
//           recordId: purchaseId.toString(),
//           operation: 'CREATE',
//           data: {
//             ...purchaseData,
//             'id': purchaseId,
//             'bales': bales.map((b) => {...b.toJson(), 'purchaseId': purchaseId}).toList(),
//           },
//         );
//       });
//
//       Logger.info('Purchase created locally: ${purchase.receiptNumber}');
//       return createdPurchase;
//     } catch (e) {
//       Logger.error('Create purchase error', e);
//       ErrorHandler.logError(e, null, screen: 'PurchaseRepository', action: 'createPurchaseWithLoanDeduction');
//       rethrow;
//     }
//   }
//
//   Future<List<Purchase>> getPurchases({int? farmerId}) async {
//     final db = await _database.database;
//
//     var whereClause = '';
//     final whereArgs = <dynamic>[];
//
//     if (farmerId != null) {
//       whereClause = 'WHERE farmerId = ?';
//       whereArgs.add(farmerId);
//     }
//
//     final result = await db.rawQuery(
//       'SELECT * FROM purchases $whereClause ORDER BY purchaseDate DESC',
//       whereArgs,
//     );
//
//     return result.map((json) => Purchase.fromJson(json)).toList();
//   }
//
//   Future<List<Bale>> getBalesByPurchaseId(int purchaseId) async {
//     final db = await _database.database;
//
//     final result = await db.query(
//       'bales',
//       where: 'purchaseId = ?',
//       whereArgs: [purchaseId],
//     );
//
//     return result.map((json) => Bale.fromJson(json)).toList();
//   }
//
//   Future<int> getPendingPurchasesCount() async {
//     final db = await _database.database;
//
//     final result = await db.rawQuery(
//         "SELECT COUNT(*) as count FROM purchases WHERE syncStatus = 'pending'"
//     );
//
//     return result.first['count'] as int? ?? 0;
//   }
// }
// lib/repositories/purchase_repository.dart
// Fixed version - passes transaction to sync queue

import '../core/database/app_database.dart';
import '../core/sync/sync_queue.dart';
import '../models/purchase.dart';
import '../models/bale.dart';
import '../config/app_config.dart';
import '../core/utils/logger.dart';
import '../core/utils/error_handler.dart';

class PurchaseRepository {
  final AppDatabase _database = AppDatabase();
  final SyncQueue _syncQueue = SyncQueue();

  Future<Purchase?> createPurchaseWithLoanDeduction(
      Purchase purchase,
      List<Bale> bales, {
        int? farmerLoanId,
        double loanDeducted = 0,
      }) async {
    final db = await _database.database;

    try {
      Purchase? createdPurchase;

      await db.transaction((txn) async {
        // Insert purchase
        final purchaseData = purchase.toJson();
        purchaseData['syncStatus'] = 'pending';
        purchaseData['deviceId'] = AppConfig.deviceId;
        purchaseData['createdAt'] = DateTime.now().toIso8601String();
        purchaseData['updatedAt'] = DateTime.now().toIso8601String();
        purchaseData.remove('id'); // Remove ID to let auto-increment work

        final purchaseId = await txn.insert('purchases', purchaseData);

        // Create purchase object with assigned ID
        createdPurchase = Purchase(
          id: purchaseId,
          receiptNumber: purchase.receiptNumber,
          farmerId: purchase.farmerId,
          buyerId: purchase.buyerId,
          clerkId: purchase.clerkId,
          warehouseId: purchase.warehouseId,
          totalMass: purchase.totalMass,
          totalAmount: purchase.totalAmount,
          loanDeducted: purchase.loanDeducted,
          amountPaid: purchase.amountPaid,
          purchaseDate: purchase.purchaseDate,
          createdAt: purchase.createdAt,
          updatedAt: purchase.updatedAt,
          deviceId: purchase.deviceId,
          bales: bales,
          farmer: purchase.farmer,
        );

        // Insert bales
        for (final bale in bales) {
          final baleData = bale.toJson();
          baleData.remove('id');
          baleData['purchaseId'] = purchaseId;
          baleData['syncStatus'] = 'pending';
          baleData['deviceId'] = AppConfig.deviceId;
          baleData['createdAt'] = DateTime.now().toIso8601String();
          baleData['updatedAt'] = DateTime.now().toIso8601String();

          await txn.insert('bales', baleData);
        }

        // Handle loan deduction if applicable
        if (farmerLoanId != null && loanDeducted > 0) {
          // Get current loan
          final loanResult = await txn.query(
            'farmer_loans',
            where: 'id = ?',
            whereArgs: [farmerLoanId],
          );

          if (loanResult.isNotEmpty) {
            final loan = loanResult.first;
            final currentRemaining = (loan['remainingDebt'] as num).toDouble();
            final newRemaining = currentRemaining - loanDeducted;

            // Update loan
            await txn.update(
              'farmer_loans',
              {
                'remainingDebt': newRemaining > 0 ? newRemaining : 0,
                'status': newRemaining <= 0 ? 'completed' : 'active',
                'syncStatus': 'pending',
                'updatedAt': DateTime.now().toIso8601String(),
              },
              where: 'id = ?',
              whereArgs: [farmerLoanId],
            );

            // Create loan deduction record
            final deductionData = {
              'purchaseId': purchaseId,
              'farmerLoanId': farmerLoanId,
              'deductedAmount': loanDeducted,
              'deductionDate': purchase.purchaseDate.toIso8601String(),
              'syncStatus': 'pending',
              'deviceId': AppConfig.deviceId,
              'createdAt': DateTime.now().toIso8601String(),
              'updatedAt': DateTime.now().toIso8601String(),
            };

            await txn.insert('loan_deductions', deductionData);

            // Update farmer's total debt
            final farmerResult = await txn.query(
              'farmers',
              columns: ['totalDebt'],
              where: 'id = ?',
              whereArgs: [purchase.farmerId],
            );

            if (farmerResult.isNotEmpty) {
              final currentDebt = (farmerResult.first['totalDebt'] as num?)?.toDouble() ?? 0;
              final newDebt = currentDebt - loanDeducted;

              await txn.update(
                'farmers',
                {
                  'totalDebt': newDebt > 0 ? newDebt : 0,
                  'syncStatus': 'pending',
                  'updatedAt': DateTime.now().toIso8601String(),
                },
                where: 'id = ?',
                whereArgs: [purchase.farmerId],
              );
            }
          }
          // 🔥 Store farmerLoanId in the sync queue data so sync service can extract it
          purchaseData['farmerLoanId'] = farmerLoanId;
        }

        // 🔥 FIX: Use transaction-aware sync queue method
        await _syncQueue.addToQueueWithTransaction(
          txn: txn,
          tableName: 'purchases',
          recordId: purchaseId.toString(),
          operation: 'CREATE',
          data: {
            ...purchaseData,
            'id': purchaseId,
            'farmerLoanId': farmerLoanId,  // 🔥 Include this for loan deduction extraction
            'bales': bales.map((b) => {...b.toJson(), 'purchaseId': purchaseId}).toList(),
          },
        );
      });

      Logger.info('Purchase created locally: ${purchase.receiptNumber}');
      return createdPurchase;
    } catch (e) {
      Logger.error('Create purchase error', e);
      ErrorHandler.logError(e, null, screen: 'PurchaseRepository', action: 'createPurchaseWithLoanDeduction');
      rethrow;
    }
  }

  Future<List<Purchase>> getPurchases({int? farmerId}) async {
    final db = await _database.database;

    var whereClause = '';
    final whereArgs = <dynamic>[];

    if (farmerId != null) {
      whereClause = 'WHERE farmerId = ?';
      whereArgs.add(farmerId);
    }

    final result = await db.rawQuery(
      'SELECT * FROM purchases $whereClause ORDER BY purchaseDate DESC',
      whereArgs,
    );

    return result.map((json) => Purchase.fromJson(json)).toList();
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

  Future<int> getPendingPurchasesCount() async {
    final db = await _database.database;

    final result = await db.rawQuery(
        "SELECT COUNT(*) as count FROM purchases WHERE syncStatus = 'pending'"
    );

    return result.first['count'] as int? ?? 0;
  }
}