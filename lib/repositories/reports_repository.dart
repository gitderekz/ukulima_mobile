// // lib/repositories/reports_repository.dart
// import '../core/database/app_database.dart';
//
// class ReportsRepository {
//   final AppDatabase _database = AppDatabase();
//
//   Future<Map<String, dynamic>> getPurchaseReport(DateTime startDate, DateTime endDate) async {
//     final db = await _database.database;
//
//     final result = await db.rawQuery('''
//       SELECT
//         p.receiptNumber,
//         p.purchaseDate,
//         p.totalMass,
//         p.totalAmount,
//         p.loanDeducted,
//         p.amountPaid,
//         f.firstName || ' ' || f.lastName as farmerName,
//         f.code as farmerCode
//       FROM purchases p
//       LEFT JOIN farmers f ON p.farmerId = f.id
//       WHERE date(p.purchaseDate) BETWEEN ? AND ?
//       ORDER BY p.purchaseDate DESC
//     ''', [startDate.toIso8601String().split('T')[0], endDate.toIso8601String().split('T')[0]]);
//
//     final summary = {
//       'total': result.length,
//       'totalAmount': result.fold(0.0, (sum, r) => sum + (r['totalAmount'] as double?)!),
//       'totalMass': result.fold(0.0, (sum, r) => sum + (r['totalMass'] as double?)!),
//     };
//
//     return {
//       'data': result,
//       'summary': summary,
//     };
//   }
//
//   Future<Map<String, dynamic>> getRebaleReport(DateTime startDate, DateTime endDate) async {
//     final db = await _database.database;
//
//     final result = await db.rawQuery('''
//       SELECT
//         r.rebaleTag,
//         r.receiptNumber,
//         r.rebaleDate,
//         r.totalMass,
//         r.price,
//         r.totalAmount,
//         r.status,
//         c.name as cropName,
//         g.name as gradeName
//       FROM rebales r
//       LEFT JOIN crops c ON r.cropId = c.id
//       LEFT JOIN grades g ON r.gradeId = g.id
//       WHERE date(r.rebaleDate) BETWEEN ? AND ?
//       ORDER BY r.rebaleDate DESC
//     ''', [startDate.toIso8601String().split('T')[0], endDate.toIso8601String().split('T')[0]]);
//
//     final summary = {
//       'total': result.length,
//       'totalAmount': result.fold(0.0, (sum, r) => sum + (r['totalAmount'] as double?)!),
//       'totalMass': result.fold(0.0, (sum, r) => sum + (r['totalMass'] as double?)!),
//     };
//
//     return {
//       'data': result,
//       'summary': summary,
//     };
//   }
//
//   Future<Map<String, dynamic>> getTransportReport(DateTime startDate, DateTime endDate) async {
//     final db = await _database.database;
//
//     final result = await db.rawQuery('''
//       SELECT
//         t.receiptNumber,
//         t.transportDate,
//         t.driverName,
//         t.driverPhone,
//         t.truckPlate1,
//         t.truckPlate2,
//         t.totalMass,
//         t.totalAmount,
//         t.status,
//         o.name as originLocation,
//         d.name as destinationLocation
//       FROM transports t
//       LEFT JOIN locations o ON t.originLocationId = o.id
//       LEFT JOIN locations d ON t.destinationLocationId = d.id
//       WHERE date(t.transportDate) BETWEEN ? AND ?
//       ORDER BY t.transportDate DESC
//     ''', [startDate.toIso8601String().split('T')[0], endDate.toIso8601String().split('T')[0]]);
//
//     final summary = {
//       'total': result.length,
//       'totalAmount': result.fold(0.0, (sum, r) => sum + (r['totalAmount'] as double?)!),
//       'totalMass': result.fold(0.0, (sum, r) => sum + (r['totalMass'] as double?)!),
//     };
//
//     return {
//       'data': result,
//       'summary': summary,
//     };
//   }
//
//   Future<Map<String, dynamic>> getLoanReport() async {
//     final db = await _database.database;
//
//     final result = await db.rawQuery('''
//       SELECT
//         fl.id,
//         fl.quantity,
//         fl.totalAmount,
//         fl.remainingDebt,
//         fl.issuedDate,
//         fl.status,
//         f.firstName || ' ' || f.lastName as farmerName,
//         f.code as farmerCode,
//         l.name as loanType,
//         l.unit
//       FROM farmer_loans fl
//       LEFT JOIN farmers f ON fl.farmerId = f.id
//       LEFT JOIN loans l ON fl.loanId = l.id
//       ORDER BY fl.issuedDate DESC
//     ''');
//
//     final summary = {
//       'total': result.length,
//       'totalAmount': result.fold(0.0, (sum, r) => sum + (r['totalAmount'] as double?)!),
//       'totalRemaining': result.fold(0.0, (sum, r) => sum + (r['remainingDebt'] as double?)!),
//       'activeLoans': result.where((r) => r['status'] == 'active').length,
//       'completedLoans': result.where((r) => r['status'] == 'completed').length,
//     };
//
//     return {
//       'data': result,
//       'summary': summary,
//     };
//   }
// }
// lib/repositories/reports_repository.dart
// Complete with all report methods

import '../core/database/app_database.dart';

class ReportsRepository {
  final AppDatabase _database = AppDatabase();

  // ==================== PURCHASE/BUYING REPORTS ====================

  Future<Map<String, dynamic>> getPurchaseReport(DateTime startDate, DateTime endDate) async {
    final db = await _database.database;

    final result = await db.rawQuery('''
      SELECT 
        p.receiptNumber as "Receipt No",
        p.purchaseDate as "Date",
        p.totalMass as "Total Mass (kg)",
        p.totalAmount as "Total Amount",
        p.loanDeducted as "Loan Deducted",
        p.amountPaid as "Amount Paid",
        f.firstName || ' ' || f.lastName as "Farmer",
        f.code as "Farmer Code"
      FROM purchases p
      LEFT JOIN farmers f ON p.farmerId = f.id
      WHERE date(p.purchaseDate) BETWEEN ? AND ?
      ORDER BY p.purchaseDate DESC
    ''', [startDate.toIso8601String().split('T')[0], endDate.toIso8601String().split('T')[0]]);

    final summary = {
      'Total Purchases': result.length,
      'Total Amount': 'TZS ${result.fold(0.0, (sum, r) => sum + ((r['Total Amount'] as num?)?.toDouble() ?? 0)).toStringAsFixed(0)}',
      'Total Mass': '${result.fold(0.0, (sum, r) => sum + ((r['Total Mass (kg)'] as num?)?.toDouble() ?? 0)).toStringAsFixed(2)} kg',
      'Unique Farmers': result.map((r) => r['Farmer Code']).toSet().length,
    };

    return {'data': result, 'summary': summary};
  }

  Future<Map<String, dynamic>> getPurchaseByFarmerReport(DateTime startDate, DateTime endDate) async {
    final db = await _database.database;

    final result = await db.rawQuery('''
      SELECT 
        f.firstName || ' ' || f.lastName as "Farmer",
        f.code as "Farmer Code",
        COUNT(p.id) as "Total Purchases",
        SUM(p.totalMass) as "Total Mass (kg)",
        SUM(p.totalAmount) as "Total Amount",
        SUM(p.loanDeducted) as "Total Loan Deducted",
        SUM(p.amountPaid) as "Total Amount Paid"
      FROM purchases p
      LEFT JOIN farmers f ON p.farmerId = f.id
      WHERE date(p.purchaseDate) BETWEEN ? AND ?
      GROUP BY f.id, f.firstName, f.lastName, f.code
      ORDER BY SUM(p.totalAmount) DESC
    ''', [startDate.toIso8601String().split('T')[0], endDate.toIso8601String().split('T')[0]]);

    final summary = {
      'Total Farmers': result.length,
      'Total Purchases': result.fold(0, (sum, r) => sum + ((r['Total Purchases'] as num?)?.toInt() ?? 0)),
      'Total Amount': 'TZS ${result.fold(0.0, (sum, r) => sum + ((r['Total Amount'] as num?)?.toDouble() ?? 0)).toStringAsFixed(0)}',
    };

    return {'data': result, 'summary': summary};
  }

  Future<Map<String, dynamic>> getPurchaseByGradeReport(DateTime startDate, DateTime endDate) async {
    final db = await _database.database;

    final result = await db.rawQuery('''
      SELECT 
        g.name as "Grade",
        g.code as "Grade Code",
        COUNT(DISTINCT p.id) as "Total Purchases",
        COUNT(b.id) as "Total Bales",
        SUM(b.mass) as "Total Mass (kg)",
        SUM(b.totalAmount) as "Total Amount"
      FROM bales b
      LEFT JOIN purchases p ON b.purchaseId = p.id
      LEFT JOIN grades g ON b.gradeId = g.id
      WHERE date(p.purchaseDate) BETWEEN ? AND ?
      GROUP BY g.id, g.name, g.code
      ORDER BY SUM(b.totalAmount) DESC
    ''', [startDate.toIso8601String().split('T')[0], endDate.toIso8601String().split('T')[0]]);

    final summary = {
      'Total Grades': result.length,
      'Total Bales': result.fold(0, (sum, r) => sum + ((r['Total Bales'] as num?)?.toInt() ?? 0)),
      'Total Amount': 'TZS ${result.fold(0.0, (sum, r) => sum + ((r['Total Amount'] as num?)?.toDouble() ?? 0)).toStringAsFixed(0)}',
    };

    return {'data': result, 'summary': summary};
  }

  // ==================== BALES REPORTS ====================

  Future<Map<String, dynamic>> getBalesReport(DateTime startDate, DateTime endDate) async {
    final db = await _database.database;

    final result = await db.rawQuery('''
      SELECT 
        b.baleTag as "Bale Tag",
        b.createdAt as "Date",
        c.name as "Crop",
        g.name as "Grade",
        b.mass as "Mass (kg)",
        b.price as "Price/kg",
        b.totalAmount as "Total Amount",
        b.status as "Status",
        w.name as "Warehouse"
      FROM bales b
      LEFT JOIN crops c ON b.cropId = c.id
      LEFT JOIN grades g ON b.gradeId = g.id
      LEFT JOIN warehouses w ON b.warehouseId = w.id
      WHERE date(b.createdAt) BETWEEN ? AND ?
      ORDER BY b.createdAt DESC
    ''', [startDate.toIso8601String().split('T')[0], endDate.toIso8601String().split('T')[0]]);

    final summary = {
      'Total Bales': result.length,
      'Total Mass': '${result.fold(0.0, (sum, r) => sum + ((r['Mass (kg)'] as num?)?.toDouble() ?? 0)).toStringAsFixed(2)} kg',
      'Total Amount': 'TZS ${result.fold(0.0, (sum, r) => sum + ((r['Total Amount'] as num?)?.toDouble() ?? 0)).toStringAsFixed(0)}',
      'Purchased': result.where((r) => r['Status'] == 'purchased').length,
      'Rebaled': result.where((r) => r['Status'] == 'rebaled').length,
      'Transported': result.where((r) => r['Status'] == 'transported').length,
    };

    return {'data': result, 'summary': summary};
  }

  Future<Map<String, dynamic>> getBalesByGradeReport(DateTime startDate, DateTime endDate) async {
    final db = await _database.database;

    final result = await db.rawQuery('''
      SELECT 
        g.name as "Grade",
        c.name as "Crop",
        COUNT(b.id) as "Total Bales",
        SUM(b.mass) as "Total Mass (kg)",
        AVG(b.price) as "Avg Price/kg",
        SUM(b.totalAmount) as "Total Amount"
      FROM bales b
      LEFT JOIN crops c ON b.cropId = c.id
      LEFT JOIN grades g ON b.gradeId = g.id
      WHERE date(b.createdAt) BETWEEN ? AND ?
      GROUP BY g.id, c.id, g.name, c.name
      ORDER BY SUM(b.totalAmount) DESC
    ''', [startDate.toIso8601String().split('T')[0], endDate.toIso8601String().split('T')[0]]);

    final summary = {
      'Total Combinations': result.length,
      'Total Bales': result.fold(0, (sum, r) => sum + ((r['Total Bales'] as num?)?.toInt() ?? 0)),
      'Total Amount': 'TZS ${result.fold(0.0, (sum, r) => sum + ((r['Total Amount'] as num?)?.toDouble() ?? 0)).toStringAsFixed(0)}',
    };

    return {'data': result, 'summary': summary};
  }

  // ==================== REBALE REPORTS ====================

  Future<Map<String, dynamic>> getRebaleReport(DateTime startDate, DateTime endDate) async {
    final db = await _database.database;

    final result = await db.rawQuery('''
      SELECT 
        r.rebaleTag as "Rebale Tag",
        r.receiptNumber as "Receipt No",
        r.rebaleDate as "Date",
        c.name as "Crop",
        g.name as "Grade",
        r.totalMass as "Total Mass (kg)",
        r.price as "Price/kg",
        r.totalAmount as "Total Amount",
        r.status as "Status",
        w.name as "Warehouse"
      FROM rebales r
      LEFT JOIN crops c ON r.cropId = c.id
      LEFT JOIN grades g ON r.gradeId = g.id
      LEFT JOIN warehouses w ON r.warehouseId = w.id
      WHERE date(r.rebaleDate) BETWEEN ? AND ?
      ORDER BY r.rebaleDate DESC
    ''', [startDate.toIso8601String().split('T')[0], endDate.toIso8601String().split('T')[0]]);

    final summary = {
      'Total Rebales': result.length,
      'Total Mass': '${result.fold(0.0, (sum, r) => sum + ((r['Total Mass (kg)'] as num?)?.toDouble() ?? 0)).toStringAsFixed(2)} kg',
      'Total Amount': 'TZS ${result.fold(0.0, (sum, r) => sum + ((r['Total Amount'] as num?)?.toDouble() ?? 0)).toStringAsFixed(0)}',
      'Stored': result.where((r) => r['Status'] == 'stored').length,
      'Transported': result.where((r) => r['Status'] == 'transported').length,
      'Completed': result.where((r) => r['Status'] == 'completed').length,
    };

    return {'data': result, 'summary': summary};
  }

  Future<Map<String, dynamic>> getRebaleByGradeReport(DateTime startDate, DateTime endDate) async {
    final db = await _database.database;

    final result = await db.rawQuery('''
      SELECT 
        g.name as "Grade",
        c.name as "Crop",
        COUNT(r.id) as "Total Rebales",
        SUM(r.totalMass) as "Total Mass (kg)",
        AVG(r.price) as "Avg Price/kg",
        SUM(r.totalAmount) as "Total Amount"
      FROM rebales r
      LEFT JOIN crops c ON r.cropId = c.id
      LEFT JOIN grades g ON r.gradeId = g.id
      WHERE date(r.rebaleDate) BETWEEN ? AND ?
      GROUP BY g.id, c.id, g.name, c.name
      ORDER BY SUM(r.totalAmount) DESC
    ''', [startDate.toIso8601String().split('T')[0], endDate.toIso8601String().split('T')[0]]);

    final summary = {
      'Total Combinations': result.length,
      'Total Rebales': result.fold(0, (sum, r) => sum + ((r['Total Rebales'] as num?)?.toInt() ?? 0)),
      'Total Amount': 'TZS ${result.fold(0.0, (sum, r) => sum + ((r['Total Amount'] as num?)?.toDouble() ?? 0)).toStringAsFixed(0)}',
    };

    return {'data': result, 'summary': summary};
  }

  Future<Map<String, dynamic>> getRebaleBalesReport(DateTime startDate, DateTime endDate) async {
    final db = await _database.database;

    final result = await db.rawQuery('''
      SELECT 
        r.rebaleTag as "Rebale Tag",
        r.rebaleDate as "Date",
        COUNT(rb.baleId) as "Source Bales Count",
        GROUP_CONCAT(b.baleTag, ', ') as "Source Bale Tags",
        SUM(b.mass) as "Source Total Mass (kg)",
        r.totalMass as "Rebale Mass (kg)",
        r.totalAmount as "Rebale Amount"
      FROM rebales r
      LEFT JOIN rebale_bales rb ON r.id = rb.rebaleId
      LEFT JOIN bales b ON rb.baleId = b.id
      WHERE date(r.rebaleDate) BETWEEN ? AND ?
      GROUP BY r.id, r.rebaleTag, r.rebaleDate, r.totalMass, r.totalAmount
      ORDER BY r.rebaleDate DESC
    ''', [startDate.toIso8601String().split('T')[0], endDate.toIso8601String().split('T')[0]]);

    final summary = {
      'Total Rebales': result.length,
      'Total Source Bales': result.fold(0, (sum, r) => sum + ((r['Source Bales Count'] as num?)?.toInt() ?? 0)),
      'Total Rebale Amount': 'TZS ${result.fold(0.0, (sum, r) => sum + ((r['Rebale Amount'] as num?)?.toDouble() ?? 0)).toStringAsFixed(0)}',
    };

    return {'data': result, 'summary': summary};
  }

  // ==================== TRANSPORT REPORTS ====================

  Future<Map<String, dynamic>> getTransportReport(DateTime startDate, DateTime endDate) async {
    final db = await _database.database;

    final result = await db.rawQuery('''
      SELECT 
        t.receiptNumber as "Receipt No",
        t.transportDate as "Date",
        t.driverName as "Driver",
        t.driverPhone as "Driver Phone",
        t.truckPlate1 as "Truck Plate",
        t.truckPlate2 as "Trailer Plate",
        t.totalMass as "Total Mass (kg)",
        t.totalAmount as "Total Amount",
        t.status as "Status",
        o.name as "Origin",
        d.name as "Destination"
      FROM transports t
      LEFT JOIN locations o ON t.originLocationId = o.id
      LEFT JOIN locations d ON t.destinationLocationId = d.id
      WHERE date(t.transportDate) BETWEEN ? AND ?
      ORDER BY t.transportDate DESC
    ''', [startDate.toIso8601String().split('T')[0], endDate.toIso8601String().split('T')[0]]);

    final summary = {
      'Total Transports': result.length,
      'Total Mass': '${result.fold(0.0, (sum, r) => sum + ((r['Total Mass (kg)'] as num?)?.toDouble() ?? 0)).toStringAsFixed(2)} kg',
      'Total Amount': 'TZS ${result.fold(0.0, (sum, r) => sum + ((r['Total Amount'] as num?)?.toDouble() ?? 0)).toStringAsFixed(0)}',
      'In Transit': result.where((r) => r['Status'] == 'in_transit').length,
      'Delivered': result.where((r) => r['Status'] == 'delivered').length,
      'Cancelled': result.where((r) => r['Status'] == 'cancelled').length,
    };

    return {'data': result, 'summary': summary};
  }

  Future<Map<String, dynamic>> getTransportByDriverReport(DateTime startDate, DateTime endDate) async {
    final db = await _database.database;

    final result = await db.rawQuery('''
      SELECT 
        t.driverName as "Driver",
        t.driverPhone as "Phone",
        COUNT(t.id) as "Total Trips",
        SUM(t.totalMass) as "Total Mass (kg)",
        SUM(t.totalAmount) as "Total Amount",
        COUNT(CASE WHEN t.status = 'delivered' THEN 1 END) as "Delivered",
        COUNT(CASE WHEN t.status = 'in_transit' THEN 1 END) as "In Transit"
      FROM transports t
      WHERE date(t.transportDate) BETWEEN ? AND ?
      GROUP BY t.driverName, t.driverPhone
      ORDER BY SUM(t.totalAmount) DESC
    ''', [startDate.toIso8601String().split('T')[0], endDate.toIso8601String().split('T')[0]]);

    final summary = {
      'Total Drivers': result.length,
      'Total Trips': result.fold(0, (sum, r) => sum + ((r['Total Trips'] as num?)?.toInt() ?? 0)),
      'Total Amount': 'TZS ${result.fold(0.0, (sum, r) => sum + ((r['Total Amount'] as num?)?.toDouble() ?? 0)).toStringAsFixed(0)}',
    };

    return {'data': result, 'summary': summary};
  }

  Future<Map<String, dynamic>> getTransportRebalesReport(DateTime startDate, DateTime endDate) async {
    final db = await _database.database;

    final result = await db.rawQuery('''
      SELECT 
        t.receiptNumber as "Transport Receipt",
        t.transportDate as "Date",
        t.driverName as "Driver",
        r.rebaleTag as "Rebale Tag",
        c.name as "Crop",
        g.name as "Grade",
        r.totalMass as "Mass (kg)",
        r.totalAmount as "Amount",
        tr.loadedAt as "Loaded At"
      FROM transport_rebales tr
      LEFT JOIN transports t ON tr.transportId = t.id
      LEFT JOIN rebales r ON tr.rebaleId = r.id
      LEFT JOIN crops c ON r.cropId = c.id
      LEFT JOIN grades g ON r.gradeId = g.id
      WHERE date(t.transportDate) BETWEEN ? AND ?
      ORDER BY t.transportDate DESC, tr.loadedAt DESC
    ''', [startDate.toIso8601String().split('T')[0], endDate.toIso8601String().split('T')[0]]);

    final summary = {
      'Total Loaded Rebales': result.length,
      'Total Transports': result.map((r) => r['Transport Receipt']).toSet().length,
      'Total Mass': '${result.fold(0.0, (sum, r) => sum + ((r['Mass (kg)'] as num?)?.toDouble() ?? 0)).toStringAsFixed(2)} kg',
      'Total Amount': 'TZS ${result.fold(0.0, (sum, r) => sum + ((r['Amount'] as num?)?.toDouble() ?? 0)).toStringAsFixed(0)}',
    };

    return {'data': result, 'summary': summary};
  }

  // ==================== LOAN REPORTS ====================

  Future<Map<String, dynamic>> getLoanReport() async {
    final db = await _database.database;

    final result = await db.rawQuery('''
      SELECT 
        fl.id as "Loan ID",
        fl.issuedDate as "Issued Date",
        f.firstName || ' ' || f.lastName as "Farmer",
        f.code as "Farmer Code",
        l.name as "Loan Type",
        fl.quantity as "Quantity",
        l.unit as "Unit",
        fl.totalAmount as "Total Amount",
        fl.remainingDebt as "Remaining Debt",
        ROUND((fl.totalAmount - fl.remainingDebt) * 100.0 / fl.totalAmount, 1) as "Repaid %",
        fl.status as "Status"
      FROM farmer_loans fl
      LEFT JOIN farmers f ON fl.farmerId = f.id
      LEFT JOIN loans l ON fl.loanId = l.id
      ORDER BY fl.issuedDate DESC
    ''');

    final summary = {
      'Total Loans': result.length,
      'Total Amount': 'TZS ${result.fold(0.0, (sum, r) => sum + ((r['Total Amount'] as num?)?.toDouble() ?? 0)).toStringAsFixed(0)}',
      'Total Remaining': 'TZS ${result.fold(0.0, (sum, r) => sum + ((r['Remaining Debt'] as num?)?.toDouble() ?? 0)).toStringAsFixed(0)}',
      'Active Loans': result.where((r) => r['Status'] == 'active').length,
      'Completed Loans': result.where((r) => r['Status'] == 'completed').length,
      'Defaulted Loans': result.where((r) => r['Status'] == 'defaulted').length,
    };

    return {'data': result, 'summary': summary};
  }

  Future<Map<String, dynamic>> getLoanByFarmerReport() async {
    final db = await _database.database;

    final result = await db.rawQuery('''
      SELECT 
        f.firstName || ' ' || f.lastName as "Farmer",
        f.code as "Farmer Code",
        COUNT(fl.id) as "Total Loans",
        SUM(fl.totalAmount) as "Total Loan Amount",
        SUM(fl.remainingDebt) as "Total Remaining Debt",
        SUM(fl.totalAmount - fl.remainingDebt) as "Total Repaid",
        COUNT(CASE WHEN fl.status = 'active' THEN 1 END) as "Active Loans",
        COUNT(CASE WHEN fl.status = 'completed' THEN 1 END) as "Completed Loans"
      FROM farmer_loans fl
      LEFT JOIN farmers f ON fl.farmerId = f.id
      GROUP BY f.id, f.firstName, f.lastName, f.code
      ORDER BY SUM(fl.remainingDebt) DESC
    ''');

    final summary = {
      'Total Farmers with Loans': result.length,
      'Total Loans': result.fold(0, (sum, r) => sum + ((r['Total Loans'] as num?)?.toInt() ?? 0)),
      'Total Outstanding': 'TZS ${result.fold(0.0, (sum, r) => sum + ((r['Total Remaining Debt'] as num?)?.toDouble() ?? 0)).toStringAsFixed(0)}',
    };

    return {'data': result, 'summary': summary};
  }
}