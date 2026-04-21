// lib/providers/database_provider.dart
import 'package:flutter/material.dart';
import 'package:ukulima_mobile_v1/config/app_config.dart';
import '../core/database/app_database.dart';
import '../core/utils/logger.dart';

class DatabaseProvider extends ChangeNotifier {
  final AppDatabase _database = AppDatabase();

  Map<String, int> _tableStats = {};
  bool _isLoading = false;

  Map<String, int> get tableStats => _tableStats;
  bool get isLoading => _isLoading;
  int get totalRecords => _tableStats.values.fold(0, (sum, count) => sum + count);

  Future<void> loadStats() async {
    _isLoading = true;
    notifyListeners();

    try {
      _tableStats = await _database.getTableStats();
    } catch (e) {
      Logger.error('Load database stats error', e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> clearAllTables() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _database.clearAllTables();
      await loadStats();
    } catch (e) {
      Logger.error('Clear tables error', e);
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteDatabase() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _database.deleteDatabase(AppConfig.databaseName);
      _tableStats = {};
    } catch (e) {
      Logger.error('Delete database error', e);
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}