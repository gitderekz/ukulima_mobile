// lib/repositories/reports_repository.dart
import '../core/database/app_database.dart';

class ReportsRepository {
  final AppDatabase _database = AppDatabase();

  Future<Map<String, dynamic>> getPurchaseReport(DateTime startDate, DateTime endDate) async {
    final db = await _database.database;

    final result = await db.rawQuery('''
      SELECT 
        p.receiptNumber,
        p.purchaseDate,
        p.totalMass,
        p.totalAmount,
        p.loanDeducted,
        p.amountPaid,
        f.firstName || ' ' || f.lastName as farmerName,
        f.code as farmerCode
      FROM purchases p
      LEFT JOIN farmers f ON p.farmerId = f.id
      WHERE date(p.purchaseDate) BETWEEN ? AND ?
      ORDER BY p.purchaseDate DESC
    ''', [startDate.toIso8601String().split('T')[0], endDate.toIso8601String().split('T')[0]]);

    final summary = {
      'total': result.length,
      'totalAmount': result.fold(0.0, (sum, r) => sum + (r['totalAmount'] as double?)!),
      'totalMass': result.fold(0.0, (sum, r) => sum + (r['totalMass'] as double?)!),
    };

    return {
      'data': result,
      'summary': summary,
    };
  }

  Future<Map<String, dynamic>> getRebaleReport(DateTime startDate, DateTime endDate) async {
    final db = await _database.database;

    final result = await db.rawQuery('''
      SELECT 
        r.rebaleTag,
        r.receiptNumber,
        r.rebaleDate,
        r.totalMass,
        r.price,
        r.totalAmount,
        r.status,
        c.name as cropName,
        g.name as gradeName
      FROM rebales r
      LEFT JOIN crops c ON r.cropId = c.id
      LEFT JOIN grades g ON r.gradeId = g.id
      WHERE date(r.rebaleDate) BETWEEN ? AND ?
      ORDER BY r.rebaleDate DESC
    ''', [startDate.toIso8601String().split('T')[0], endDate.toIso8601String().split('T')[0]]);

    final summary = {
      'total': result.length,
      'totalAmount': result.fold(0.0, (sum, r) => sum + (r['totalAmount'] as double?)!),
      'totalMass': result.fold(0.0, (sum, r) => sum + (r['totalMass'] as double?)!),
    };

    return {
      'data': result,
      'summary': summary,
    };
  }

  Future<Map<String, dynamic>> getTransportReport(DateTime startDate, DateTime endDate) async {
    final db = await _database.database;

    final result = await db.rawQuery('''
      SELECT 
        t.receiptNumber,
        t.transportDate,
        t.driverName,
        t.driverPhone,
        t.truckPlate1,
        t.truckPlate2,
        t.totalMass,
        t.totalAmount,
        t.status,
        o.name as originLocation,
        d.name as destinationLocation
      FROM transports t
      LEFT JOIN locations o ON t.originLocationId = o.id
      LEFT JOIN locations d ON t.destinationLocationId = d.id
      WHERE date(t.transportDate) BETWEEN ? AND ?
      ORDER BY t.transportDate DESC
    ''', [startDate.toIso8601String().split('T')[0], endDate.toIso8601String().split('T')[0]]);

    final summary = {
      'total': result.length,
      'totalAmount': result.fold(0.0, (sum, r) => sum + (r['totalAmount'] as double?)!),
      'totalMass': result.fold(0.0, (sum, r) => sum + (r['totalMass'] as double?)!),
    };

    return {
      'data': result,
      'summary': summary,
    };
  }

  Future<Map<String, dynamic>> getLoanReport() async {
    final db = await _database.database;

    final result = await db.rawQuery('''
      SELECT 
        fl.id,
        fl.quantity,
        fl.totalAmount,
        fl.remainingDebt,
        fl.issuedDate,
        fl.status,
        f.firstName || ' ' || f.lastName as farmerName,
        f.code as farmerCode,
        l.name as loanType,
        l.unit
      FROM farmer_loans fl
      LEFT JOIN farmers f ON fl.farmerId = f.id
      LEFT JOIN loans l ON fl.loanId = l.id
      ORDER BY fl.issuedDate DESC
    ''');

    final summary = {
      'total': result.length,
      'totalAmount': result.fold(0.0, (sum, r) => sum + (r['totalAmount'] as double?)!),
      'totalRemaining': result.fold(0.0, (sum, r) => sum + (r['remainingDebt'] as double?)!),
      'activeLoans': result.where((r) => r['status'] == 'active').length,
      'completedLoans': result.where((r) => r['status'] == 'completed').length,
    };

    return {
      'data': result,
      'summary': summary,
    };
  }
}