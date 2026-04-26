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

import 'package:ukulima_mobile_v1/models/loan.dart';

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

  Future<Purchase?> createPurchaseWithLoanDeduction(Purchase purchase, List<Bale> bales, {int? farmerLoanId, double loanDeducted = 0,}) async {
    // /**/
    // // Redirect to cascading method with single loan
    // final activeLoans = <FarmerLoan>[];
    // if (farmerLoanId != null) {
    //   final db = await _database.database;
    //   final result = await db.query('farmer_loans', where: 'id = ?', whereArgs: [farmerLoanId]);
    //   if (result.isNotEmpty) {
    //     activeLoans.add(FarmerLoan.fromJson(result.first));
    //   }
    // }
    // return createPurchaseWithCascadingLoanDeduction(
    //   purchase, bales,
    //   activeLoans: activeLoans,
    //   totalDeductionAmount: loanDeducted,
    // );
    // /**/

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

  Future<Purchase?> createPurchaseWithCascadingLoanDeduction1(Purchase purchase, List<Bale> bales, {required List<FarmerLoan> activeLoans, double totalDeductionAmount = 0,}) async {
    final db = await _database.database;

    try {
      Purchase? createdPurchase;
      final deductionRecords = <Map<String, dynamic>>[]; // Track all deductions

      await db.transaction((txn) async {
        // ==================== INSERT PURCHASE ====================
        final purchaseData = purchase.toJson();
        purchaseData['syncStatus'] = 'pending';
        purchaseData['deviceId'] = AppConfig.deviceId;
        purchaseData['createdAt'] = DateTime.now().toIso8601String();
        purchaseData['updatedAt'] = DateTime.now().toIso8601String();
        purchaseData.remove('id');

        final purchaseId = await txn.insert('purchases', purchaseData);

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

        // ==================== INSERT BALES ====================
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

        // ==================== CASCADING LOAN DEDUCTION ====================
        if (activeLoans.isNotEmpty && totalDeductionAmount > 0) {
          double remainingToDeduct = totalDeductionAmount;

          // 🔥 Sort loans by priority (oldest first or highest interest first)
          // Here we sort by remainingDebt ascending to clear small loans first
          final sortedLoans = List<FarmerLoan>.from(activeLoans)
            ..sort((a, b) => a.remainingDebt.compareTo(b.remainingDebt));

          for (final loan in sortedLoans) {
            if (remainingToDeduct <= 0) break;

            // Get latest loan data from database
            final loanResult = await txn.query(
              'farmer_loans',
              where: 'id = ?',
              whereArgs: [loan.id],
            );

            if (loanResult.isEmpty) continue;

            final currentLoan = loanResult.first;
            final currentRemaining = (currentLoan['remainingDebt'] as num).toDouble();

            if (currentRemaining <= 0) continue;

            // 🔥 Calculate deduction for THIS loan
            final deductFromThisLoan = remainingToDeduct >= currentRemaining
                ? currentRemaining  // Pay off this loan completely
                : remainingToDeduct; // Partial payment

            final newRemaining = currentRemaining - deductFromThisLoan;
            final newStatus = newRemaining <= 0 ? 'completed' : 'active';

            // 🔥 Update THIS loan
            await txn.update(
              'farmer_loans',
              {
                'remainingDebt': newRemaining > 0 ? newRemaining : 0,
                'status': newStatus,
                'syncStatus': 'pending',
                'updatedAt': DateTime.now().toIso8601String(),
              },
              where: 'id = ?',
              whereArgs: [loan.id],
            );

            // 🔥 Create loan deduction record for THIS loan
            final deductionData = {
              'purchaseId': purchaseId,
              'farmerLoanId': loan.id,
              'deductedAmount': deductFromThisLoan,
              'deductionDate': purchase.purchaseDate.toIso8601String(),
              'syncStatus': 'pending',
              'deviceId': AppConfig.deviceId,
              'createdAt': DateTime.now().toIso8601String(),
              'updatedAt': DateTime.now().toIso8601String(),
            };

            await txn.insert('loan_deductions', deductionData);

            // Track this deduction
            deductionRecords.add({
              ...deductionData,
              'loanId': loan.id,
              'loanRemainingBefore': currentRemaining,
              'loanRemainingAfter': newRemaining,
            });

            Logger.info('💰 Deducted TZS $deductFromThisLoan from Loan #${loan.id} (Remaining: $newRemaining, Status: $newStatus)');

            // Decrease remaining to deduct
            remainingToDeduct -= deductFromThisLoan;
          }

          // 🔥 Update farmer's total debt
          final farmerResult = await txn.query(
            'farmers',
            columns: ['totalDebt'],
            where: 'id = ?',
            whereArgs: [purchase.farmerId],
          );

          if (farmerResult.isNotEmpty) {
            final currentDebt = (farmerResult.first['totalDebt'] as num?)?.toDouble() ?? 0;
            final newDebt = currentDebt - totalDeductionAmount;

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

            Logger.info('👨‍🌾 Farmer #${purchase.farmerId} debt updated: $currentDebt -> $newDebt');
          }

          // Store deduction summary in purchase data for sync
          purchaseData['loanDeductionSummary'] = deductionRecords;
        }

        // ==================== SYNC QUEUE ====================
        await _syncQueue.addToQueueWithTransaction(
          txn: txn,
          tableName: 'purchases',
          recordId: purchaseId.toString(),
          operation: 'CREATE',
          data: {
            ...purchaseData,
            'id': purchaseId,
            'deductionRecords': deductionRecords,
            'bales': bales.map((b) => {...b.toJson(), 'purchaseId': purchaseId}).toList(),
          },
        );
      });

      Logger.info('✅ Purchase created locally: ${purchase.receiptNumber} with cascading loan deductions');
      return createdPurchase;
    } catch (e) {
      Logger.error('❌ Create purchase error', e);
      ErrorHandler.logError(e, null, screen: 'PurchaseRepository', action: 'createPurchaseWithCascadingLoanDeduction');
      rethrow;
    }
  }

// add loan deductions to sync queue AFTER the transaction
  Future<Purchase?> createPurchaseWithCascadingLoanDeduction(
      Purchase purchase,
      List<Bale> bales, {
        required List<FarmerLoan> activeLoans,
        double totalDeductionAmount = 0,
      }) async {
    final db = await _database.database;

    try {
      Purchase? createdPurchase;
      final deductionRecords = <Map<String, dynamic>>[];
      final loanDeductionIds = <int>[]; // 🔥 Track deduction IDs for sync queue

      await db.transaction((txn) async {
        // ==================== INSERT PURCHASE ====================
        final purchaseData = purchase.toJson();
        purchaseData['syncStatus'] = 'pending';
        purchaseData['deviceId'] = AppConfig.deviceId;
        purchaseData['createdAt'] = DateTime.now().toIso8601String();
        purchaseData['updatedAt'] = DateTime.now().toIso8601String();
        purchaseData.remove('id');

        final purchaseId = await txn.insert('purchases', purchaseData);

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

        // ==================== INSERT BALES ====================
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

        // ==================== CASCADING LOAN DEDUCTION ====================
        if (activeLoans.isNotEmpty && totalDeductionAmount > 0) {
          double remainingToDeduct = totalDeductionAmount;

          final sortedLoans = List<FarmerLoan>.from(activeLoans)
            ..sort((a, b) => a.remainingDebt.compareTo(b.remainingDebt));

          for (final loan in sortedLoans) {
            if (remainingToDeduct <= 0) break;

            final loanResult = await txn.query(
              'farmer_loans',
              where: 'id = ?',
              whereArgs: [loan.id],
            );

            if (loanResult.isEmpty) continue;

            final currentLoan = loanResult.first;
            final currentRemaining = (currentLoan['remainingDebt'] as num).toDouble();

            if (currentRemaining <= 0) continue;

            final deductFromThisLoan = remainingToDeduct >= currentRemaining
                ? currentRemaining
                : remainingToDeduct;

            final newRemaining = currentRemaining - deductFromThisLoan;
            final newStatus = newRemaining <= 0 ? 'completed' : 'active';

            // Update THIS loan
            await txn.update(
              'farmer_loans',
              {
                'remainingDebt': newRemaining > 0 ? newRemaining : 0,
                'status': newStatus,
                'syncStatus': 'pending',
                'updatedAt': DateTime.now().toIso8601String(),
              },
              where: 'id = ?',
              whereArgs: [loan.id],
            );

            // 🔥 Create loan deduction record and capture its ID
            final deductionData = {
              'purchaseId': purchaseId,
              'farmerLoanId': loan.id,
              'deductedAmount': deductFromThisLoan,
              'deductionDate': purchase.purchaseDate.toIso8601String(),
              'syncStatus': 'pending',
              'deviceId': AppConfig.deviceId,
              'createdAt': DateTime.now().toIso8601String(),
              'updatedAt': DateTime.now().toIso8601String(),
            };

            final deductionId = await txn.insert('loan_deductions', deductionData);
            loanDeductionIds.add(deductionId); // 🔥 Capture the ID

            deductionRecords.add({
              ...deductionData,
              'id': deductionId,
              'loanId': loan.id,
              'loanRemainingBefore': currentRemaining,
              'loanRemainingAfter': newRemaining,
            });

            Logger.info('💰 Deducted TZS $deductFromThisLoan from Loan #${loan.id} (New Remaining: $newRemaining)');

            remainingToDeduct -= deductFromThisLoan;
          }

          // Update farmer's total debt
          final farmerResult = await txn.query(
            'farmers',
            columns: ['totalDebt'],
            where: 'id = ?',
            whereArgs: [purchase.farmerId],
          );
          print('farmerResult: ${farmerResult.length}, '
              '${farmerResult.isNotEmpty},'
              '${farmerResult.first['totalDebt']},'
              '${farmerResult.first['totalDebt'].runtimeType}');

          if (farmerResult.isNotEmpty) {
            final currentDebt = (farmerResult.first['totalDebt'] as num?)?.toDouble() ?? 0;
            final newDebt = currentDebt - totalDeductionAmount;
            print('currentDebt: $currentDebt, totalDeductionAmount: $totalDeductionAmount');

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

        // ==================== SYNC QUEUE - Purchase ====================
        await _syncQueue.addToQueueWithTransaction(
          txn: txn,
          tableName: 'purchases',
          recordId: purchaseId.toString(),
          operation: 'CREATE',
          data: {
            ...purchaseData,
            'id': purchaseId,
            'bales': bales.map((b) => {...b.toJson(), 'purchaseId': purchaseId}).toList(),
          },
        );
      });

      // 🔥 ADD LOAN DEDUCTIONS TO SYNC QUEUE OUTSIDE TRANSACTION
      for (final deduction in deductionRecords) {
        await _syncQueue.addToQueue(
          tableName: 'loan_deductions',
          recordId: deduction['id'].toString(),
          operation: 'CREATE',
          data: deduction,
        );
        Logger.info('📤 Added loan deduction #${deduction['id']} to sync queue');
      }

      Logger.info('✅ Purchase created: ${purchase.receiptNumber} with ${deductionRecords.length} loan deductions queued');
      return createdPurchase;
    } catch (e) {
      Logger.error('❌ Create purchase error', e);
      ErrorHandler.logError(e, null, screen: 'PurchaseRepository', action: 'createPurchaseWithCascadingLoanDeduction');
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