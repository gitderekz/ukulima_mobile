// lib/repositories/sync_repository.dart
import '../core/sync/sync_service.dart';
import '../core/sync/sync_queue.dart';
import '../core/network/network_info.dart';
import '../core/utils/logger.dart';

class SyncRepository {
  final SyncService _syncService = SyncService();
  final SyncQueue _syncQueue = SyncQueue();
  final NetworkInfo _networkInfo = NetworkInfo();

  Future<SyncResult> performSync() async {
    // Check network connectivity
    final hasInternet = await _networkInfo.hasInternetAccess();
    if (!hasInternet) {
      return SyncResult.failure('No internet connection');
    }

    Logger.sync('Starting sync process...');

    try {
      // Step 1: Download reference data
      Logger.sync('Downloading reference data...');
      final downloadResult = await _syncService.downloadReferenceData();

      if (!downloadResult.success) {
        return SyncResult.failure(downloadResult.error ?? 'Download failed');
      }

      // Step 2: Upload pending records
      final pendingCount = await _syncQueue.getPendingCount();

      if (pendingCount > 0) {
        Logger.sync('Uploading $pendingCount pending records...');
        final uploadResult = await _syncService.uploadPendingRecords();

        if (!uploadResult.success) {
          return SyncResult.failure(
            uploadResult.error ?? 'Upload failed',
            partial: true,
          );
        }

        return SyncResult.success(
          data: uploadResult.data,
          recordsSynced: pendingCount,
        );
      }

      Logger.sync('Sync completed successfully');
      return SyncResult.success(message: 'Already up to date');

    } catch (e) {
      Logger.error('Sync error', e);
      return SyncResult.failure(e.toString());
    }
  }

  Future<int> getPendingCount() async {
    return await _syncQueue.getPendingCount();
  }

  Future<Map<String, int>> getPendingCountsByTable() async {
    return await _syncQueue.getPendingCountsByTable();
  }

  Future<void> retryFailedRecords() async {
    await _syncQueue.retryFailedRecords();
  }

  Future<void> clearFailedRecords() async {
    await _syncQueue.clearFailedRecords();
  }
}

class SyncResult {
  final bool success;
  final String? message;
  final dynamic data;
  final int recordsSynced;
  final bool partial;

  SyncResult.success({
    this.message,
    this.data,
    this.recordsSynced = 0,
  }) : success = true, partial = false;

  SyncResult.failure(
      String error, {
        this.partial = false,
      }) : success = false,
        message = error,
        data = null,
        recordsSynced = 0;
}