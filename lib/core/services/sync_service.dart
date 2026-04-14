import 'package:dio/dio.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:sqflite/sqflite.dart';
import '../constants/api_constants.dart';
import '../database/database_helper.dart';
import 'storage_service.dart';
import '../utils/logger.dart';

class SyncService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConstants.baseUrl,
    connectTimeout: const Duration(minutes: 5),
    receiveTimeout: const Duration(minutes: 5),
  ));

  // Download data from server
  Future<Map<String, dynamic>> downloadData() async {
    try {
      final token = await StorageService.instance.getToken();
      final userId = StorageService.instance.getUserId();
      final locationId = StorageService.instance.getUserLocationId();

      if (token == null || userId == null || locationId == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      _dio.options.headers['Authorization'] = 'Bearer $token';

      // Download data with location filter
      final response = await _dio.post(
        ApiConstants.downloadDataEndpoint,
        data: {'userId': userId,'locationId': locationId},
      );

      if (response.statusCode == 200) {
        final data = response.data;

        // Save to local database
        await _saveToLocalDB(data);

        await StorageService.instance.saveLastSyncTime(DateTime.now());

        AppLogger.info('Data downloaded successfully');
        return {'success': true, 'data': data};
      }

      return {'success': false, 'message': 'Download failed'};
    } catch (e) {
      AppLogger.error('Download error: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<void> _saveToLocalDB(Map<String, dynamic> data) async {
    final db = await DatabaseHelper.instance.database;

    // Clear old data
    await db.delete('farmers');
    await db.delete('crops');
    await db.delete('grades');
    await db.delete('crop_grade_prices');
    await db.delete('loans');
    await db.delete('farmer_loans');

    // Insert farmers
    if (data['farmers'] != null) {
      for (var farmer in data['farmers']) {
        await db.insert('farmers', farmer);
      }
    }

    // Insert crops
    if (data['crops'] != null) {
      for (var crop in data['crops']) {
        await db.insert('crops', crop);
      }
    }

    // Insert grades
    if (data['grades'] != null) {
      for (var grade in data['grades']) {
        await db.insert('grades', grade);
      }
    }

    // Insert prices
    if (data['prices'] != null) {
      for (var price in data['prices']) {
        await db.insert('crop_grade_prices', price);
      }
    }

    // Insert loans
    if (data['loans'] != null) {
      for (var loan in data['loans']) {
        await db.insert('loans', loan);
      }
    }

    // Insert farmer loans
    if (data['farmerLoans'] != null) {
      for (var farmerLoan in data['farmerLoans']) {
        await db.insert('farmer_loans', farmerLoan);
      }
    }

    AppLogger.info('Data saved to local database');
  }

  // Upload data to server
  Future<Map<String, dynamic>> uploadData() async {
    try {
      final token = await StorageService.instance.getToken();

      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      _dio.options.headers['Authorization'] = 'Bearer $token';

      final db = await DatabaseHelper.instance.database;

      // Get unsynced purchases
      final purchases = await db.query(
        'purchases',
        where: 'synced = ?',
        whereArgs: [0],
      );

      // Get unsynced bales
      final bales = await db.query(
        'bales',
        where: 'synced = ?',
        whereArgs: [0],
      );

      // Get unsynced rebales
      final rebales = await db.query(
        'rebales',
        where: 'synced = ?',
        whereArgs: [0],
      );

      // Get unsynced transports
      final transports = await db.query(
        'transports',
        where: 'synced = ?',
        whereArgs: [0],
      );

      // Get unsynced farmer loans
      final farmerLoans = await db.query(
        'farmer_loans',
        where: 'synced = ?',
        whereArgs: [0],
      );

      // Get unsynced loan deductions
      final loanDeductions = await db.query(
        'loan_deductions',
        where: 'synced = ?',
        whereArgs: [0],
      );

      // Prepare upload data
      final uploadData = {
        'purchases': purchases,
        'bales': bales,
        'rebales': rebales,
        'transports': transports,
        'farmerLoans': farmerLoans,
        'loanDeductions': loanDeductions,
      };

      // Upload to server
      final response = await _dio.post(
        ApiConstants.uploadDataEndpoint,
        data: uploadData,
      );

      if (response.statusCode == 200) {
        // Mark as synced
        await _markAsSynced(db, purchases, 'purchases');
        await _markAsSynced(db, bales, 'bales');
        await _markAsSynced(db, rebales, 'rebales');
        await _markAsSynced(db, transports, 'transports');
        await _markAsSynced(db, farmerLoans, 'farmer_loans');
        await _markAsSynced(db, loanDeductions, 'loan_deductions');

        await StorageService.instance.saveLastSyncTime(DateTime.now());

        AppLogger.info('Data uploaded successfully');
        return {
          'success': true,
          'uploaded': {
            'purchases': purchases.length,
            'bales': bales.length,
            'rebales': rebales.length,
            'transports': transports.length,
            'farmerLoans': farmerLoans.length,
            'loanDeductions': loanDeductions.length,
          },
        };
      }

      return {'success': false, 'message': 'Upload failed'};
    } catch (e) {
      AppLogger.error('Upload error: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<void> _markAsSynced(Database db, List<Map<String, dynamic>> records, String table) async {
    for (var record in records) {
      await db.update(
        table,
        {'synced': 1},
        where: 'id = ?',
        whereArgs: [record['id']],
      );
    }
  }

  // Check if internet is available
  Future<bool> hasInternet() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  // Get sync statistics
  Future<Map<String, int>> getSyncStats() async {
    final db = await DatabaseHelper.instance.database;

    final purchasesCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM purchases WHERE synced = 0'),
    ) ?? 0;

    final rebalesCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM rebales WHERE synced = 0'),
    ) ?? 0;

    final transportsCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM transports WHERE synced = 0'),
    ) ?? 0;

    final loansCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM farmer_loans WHERE synced = 0'),
    ) ?? 0;

    return {
      'purchases': purchasesCount,
      'rebales': rebalesCount,
      'transports': transportsCount,
      'loans': loansCount,
      'total': purchasesCount + rebalesCount + transportsCount + loansCount,
    };
  }
}

