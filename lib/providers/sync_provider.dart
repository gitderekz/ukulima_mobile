// // lib/providers/sync_provider.dart
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../repositories/sync_repository.dart';
// import '../config/constants.dart';
// import '../core/utils/logger.dart';
//
// class SyncProvider extends ChangeNotifier {
//   final SyncRepository _syncRepository = SyncRepository();
//
//   bool _isSyncing = false;
//   DateTime? _lastSync;
//   int _pendingCount = 0;
//   Map<String, int> _pendingCounts = {};
//   String? _lastError;
//
//   bool get isSyncing => _isSyncing;
//   DateTime? get lastSync => _lastSync;
//   int get pendingCount => _pendingCount;
//   Map<String, int> get pendingCounts => _pendingCounts;
//   String? get lastError => _lastError;
//   bool get hasPendingSync => _pendingCount > 0;
//
//   SyncProvider() {
//     _loadLastSync();
//     _loadPendingCounts();
//   }
//
//   Future<void> _loadLastSync() async {
//     final prefs = await SharedPreferences.getInstance();
//     final lastSyncStr = prefs.getString(AppConstants.keyLastSync);
//
//     if (lastSyncStr != null) {
//       _lastSync = DateTime.parse(lastSyncStr);
//     }
//
//     notifyListeners();
//   }
//
//   Future<void> _loadPendingCounts() async {
//     _pendingCount = await _syncRepository.getPendingCount();
//     _pendingCounts = await _syncRepository.getPendingCountsByTable();
//     notifyListeners();
//   }
//
//   Future<SyncResult> sync() async {
//     if (_isSyncing) return SyncResult.failure('Sync already in progress');
//
//     _isSyncing = true;
//     _lastError = null;
//     notifyListeners();
//
//     try {
//       final result = await _syncRepository.performSync();
//
//       if (result.success) {
//         _lastSync = DateTime.now();
//
//         final prefs = await SharedPreferences.getInstance();
//         await prefs.setString(AppConstants.keyLastSync, _lastSync!.toIso8601String());
//
//         await _loadPendingCounts();
//       } else {
//         _lastError = result.message;
//       }
//
//       return result;
//     } catch (e) {
//       _lastError = e.toString();
//       return SyncResult.failure(e.toString());
//     } finally {
//       _isSyncing = false;
//       notifyListeners();
//     }
//   }
//
//   Future<void> markPendingSync() async {
//     await _loadPendingCounts();
//     notifyListeners();
//   }
//
//   Future<void> updateLastSync() async {
//     _lastSync = DateTime.now();
//
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString(AppConstants.keyLastSync, _lastSync!.toIso8601String());
//
//     notifyListeners();
//   }
//
//   Future<void> retryFailed() async {
//     await _syncRepository.retryFailedRecords();
//     await _loadPendingCounts();
//   }
//
//   void clearError() {
//     _lastError = null;
//     notifyListeners();
//   }
// }
// lib/providers/sync_provider.dart
// Add this method to the existing SyncProvider class

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../repositories/sync_repository.dart';
import '../config/constants.dart';
import '../core/utils/logger.dart';

class SyncProvider extends ChangeNotifier {
  final SyncRepository _syncRepository = SyncRepository();

  bool _isSyncing = false;
  DateTime? _lastSync;
  int _pendingCount = 0;
  Map<String, int> _pendingCounts = {};
  String? _lastError;

  bool get isSyncing => _isSyncing;
  DateTime? get lastSync => _lastSync;
  int get pendingCount => _pendingCount;
  Map<String, int> get pendingCounts => _pendingCounts;
  String? get lastError => _lastError;
  bool get hasPendingSync => _pendingCount > 0;

  SyncProvider() {
    _loadLastSync();
    _loadPendingCounts();
  }

  Future<void> _loadLastSync() async {
    final prefs = await SharedPreferences.getInstance();
    final lastSyncStr = prefs.getString(AppConstants.keyLastSync);

    if (lastSyncStr != null) {
      _lastSync = DateTime.parse(lastSyncStr);
    }

    notifyListeners();
  }

  Future<void> _loadPendingCounts() async {
    _pendingCount = await _syncRepository.getPendingCount();
    _pendingCounts = await _syncRepository.getPendingCountsByTable();
    notifyListeners();
  }

  // 🔥 ADD THIS METHOD
  Future<void> refreshPendingCounts() async {
    await _loadPendingCounts();
  }

  Future<SyncResult> sync() async {
    if (_isSyncing) return SyncResult.failure('Sync already in progress');

    _isSyncing = true;
    _lastError = null;
    notifyListeners();

    try {
      final result = await _syncRepository.performSync();

      if (result.success) {
        _lastSync = DateTime.now();

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.keyLastSync, _lastSync!.toIso8601String());

        await _loadPendingCounts();
      } else {
        _lastError = result.message;
      }

      return result;
    } catch (e) {
      _lastError = e.toString();
      return SyncResult.failure(e.toString());
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  Future<void> markPendingSync() async {
    await _loadPendingCounts();
    notifyListeners();
  }

  Future<void> updateLastSync() async {
    _lastSync = DateTime.now();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyLastSync, _lastSync!.toIso8601String());

    notifyListeners();
  }

  Future<void> retryFailed() async {
    await _syncRepository.retryFailedRecords();
    await _loadPendingCounts();
  }

  void clearError() {
    _lastError = null;
    notifyListeners();
  }
}