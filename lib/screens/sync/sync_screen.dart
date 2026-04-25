// // lib/screens/sync/sync_screen.dart
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../../providers/sync_provider.dart';
// import '../../core/sync/sync_service.dart';
// import '../../widgets/common/animated_app_bar.dart';
//
// class SyncScreen extends StatefulWidget {
//   const SyncScreen({super.key});
//
//   @override
//   State<SyncScreen> createState() => _SyncScreenState();
// }
//
// class _SyncScreenState extends State<SyncScreen>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _animationController;
//   final SyncService _syncService = SyncService();
//
//   SyncStatus _currentStatus = SyncStatus.idle;
//   String _statusMessage = 'Ready to sync';
//   double _progress = 0;
//   SyncSummary? _lastSyncSummary;
//
//   @override
//   void initState() {
//     super.initState();
//     _animationController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 1500),
//     )..repeat();
//   }
//
//   @override
//   void dispose() {
//     _animationController.dispose();
//     super.dispose();
//   }
//
//   // Future<void> _performSync() async {
//   //   setState(() {
//   //     _currentStatus = SyncStatus.syncing;
//   //     _statusMessage = 'Downloading reference data...';
//   //     _progress = 0.2;
//   //   });
//   //
//   //   try {
//   //     // Download reference data
//   //     final downloadResult = await _syncService.downloadReferenceData();
//   //     print('Download result: ${downloadResult.success}, ${downloadResult.error}');
//   //     print('Download result: ${downloadResult}}');
//   //
//   //     if (!downloadResult.success) {
//   //       throw Exception(downloadResult.error);
//   //     }
//   //
//   //     setState(() {
//   //       _progress = 0.5;
//   //       _statusMessage = 'Uploading pending records...';
//   //     });
//   //
//   //     // Upload pending records
//   //     final uploadResult = await _syncService.uploadPendingRecords();
//   //
//   //     setState(() {
//   //       _progress = 1.0;
//   //       _currentStatus = SyncStatus.completed;
//   //       _statusMessage = 'Sync completed successfully';
//   //       _lastSyncSummary = SyncSummary(
//   //         timestamp: DateTime.now(),
//   //         recordsSynced: uploadResult.data?['total'] ?? 0,
//   //       );
//   //     });
//   //
//   //     // Update provider
//   //     if (mounted) {
//   //       context.read<SyncProvider>().updateLastSync();
//   //     }
//   //
//   //   } catch (e) {
//   //     setState(() {
//   //       _currentStatus = SyncStatus.error;
//   //       _statusMessage = 'Sync failed: ${e.toString()}';
//   //       _progress = 0;
//   //     });
//   //   }
//   // }
//   // lib/screens/sync/sync_screen.dart
// // Updated _performSync method - UPLOAD FIRST to prevent data loss
//
//
//   void _showSnackBar(String message, {bool isError = false}) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: isError ? Colors.red : Colors.green,
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//       ),
//     );
//   }
//
//   Future<void> _performSync() async {
//     print('Performing sync...');
//     setState(() {
//       _currentStatus = SyncStatus.syncing;
//       _statusMessage = 'Checking pending records...';
//       _progress = 0.1;
//     });
//
//     try {
//       // 🔥 STEP 1: UPLOAD FIRST - Prevent data loss!
//       setState(() {
//         _progress = 0.2;
//         _statusMessage = 'Uploading pending records...';
//       });
//
//       final uploadResult = await _syncService.uploadPendingRecords();
//       print('uploadResult : ${uploadResult.success}, ${uploadResult.error}, ${uploadResult.data}');
//
//       if (!uploadResult.success) {
//         // Don't throw - continue with download even if upload fails
//         _showSnackBar('Upload completed with issues: ${uploadResult.error}', isError: true);
//       }
//
//       setState(() {
//         _progress = 0.5;
//         _statusMessage = 'Downloading reference data...';
//       });
//
//       // 🔥 STEP 2: DOWNLOAD REFERENCE DATA
//       final downloadResult = await _syncService.downloadReferenceData();
//       print('downloadResult : ${downloadResult.success}, ${downloadResult.error}, ${downloadResult.data}');
//
//       if (!downloadResult.success) {
//         throw Exception(downloadResult.error);
//       }
//
//       setState(() {
//         _progress = 1.0;
//         _currentStatus = SyncStatus.completed;
//         _statusMessage = 'Sync completed successfully';
//         _lastSyncSummary = SyncSummary(
//           timestamp: DateTime.now(),
//           recordsSynced: uploadResult.data?['total'] ?? 0,
//         );
//       });
//
//       // Update provider
//       if (mounted) {
//         context.read<SyncProvider>().updateLastSync();
//         await context.read<SyncProvider>().refreshPendingCounts();
//       }
//
//     } catch (e) {
//       setState(() {
//         _currentStatus = SyncStatus.error;
//         _statusMessage = 'Sync failed: ${e.toString()}';
//         _progress = 0;
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final syncProvider = context.watch<SyncProvider>();
//
//     return Scaffold(
//       appBar: AnimatedAppBar(
//         title: 'Sync Center',
//         actions: [
//           if (_currentStatus != SyncStatus.syncing)
//             IconButton(
//               icon: const Icon(Icons.refresh),
//               onPressed: _performSync,
//             ),
//         ],
//       ),
//       body: Container(
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             colors: [
//               theme.colorScheme.primary.withOpacity(0.05),
//               Colors.transparent,
//             ],
//           ),
//         ),
//         child: Column(
//           children: [
//             Expanded(
//               child: SingleChildScrollView(
//                 padding: const EdgeInsets.all(24),
//                 child: Column(
//                   children: [
//                     // Sync Status Card
//                     _buildSyncStatusCard(theme),
//                     const SizedBox(height: 24),
//
//                     // Last Sync Info
//                     _buildLastSyncCard(theme, syncProvider),
//                     const SizedBox(height: 24),
//
//                     // Pending Records
//                     _buildPendingRecordsCard(theme),
//                     const SizedBox(height: 24),
//
//                     // Network Status
//                     _buildNetworkStatusCard(theme),
//                   ],
//                 ),
//               ),
//             ),
//
//             // Sync Button
//             _buildSyncButton(theme),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSyncStatusCard(ThemeData theme) {
//     return Container(
//       padding: const EdgeInsets.all(24),
//       decoration: BoxDecoration(
//         color: theme.cardColor,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 20,
//             offset: const Offset(0, 8),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           // Animated Sync Icon
//           RotationTransition(
//             turns: _currentStatus == SyncStatus.syncing
//                 ? _animationController
//                 : AlwaysStoppedAnimation(0),
//             child: Container(
//               width: 80,
//               height: 80,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 gradient: LinearGradient(
//                   colors: [
//                     theme.colorScheme.primary,
//                     theme.colorScheme.secondary,
//                   ],
//                 ),
//               ),
//               child: Icon(
//                 _getStatusIcon(),
//                 size: 40,
//                 color: Colors.white,
//               ),
//             ),
//           ),
//           const SizedBox(height: 20),
//
//           Text(
//             _statusMessage,
//             style: const TextStyle(
//               fontSize: 18,
//               fontWeight: FontWeight.bold,
//             ),
//             textAlign: TextAlign.center,
//           ),
//
//           if (_currentStatus == SyncStatus.syncing) ...[
//             const SizedBox(height: 20),
//             LinearProgressIndicator(
//               value: _progress,
//               backgroundColor: Colors.grey.shade200,
//               valueColor: AlwaysStoppedAnimation(theme.colorScheme.primary),
//               minHeight: 6,
//               borderRadius: BorderRadius.circular(3),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               '${(_progress * 100).toInt()}%',
//               style: TextStyle(
//                 color: Colors.grey.shade600,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ],
//         ],
//       ),
//     );
//   }
//
//   IconData _getStatusIcon() {
//     switch (_currentStatus) {
//       case SyncStatus.idle:
//         return Icons.cloud_outlined;
//       case SyncStatus.syncing:
//         return Icons.sync;
//       case SyncStatus.completed:
//         return Icons.cloud_done;
//       case SyncStatus.error:
//         return Icons.cloud_off;
//     }
//   }
//
//   Widget _buildLastSyncCard(ThemeData theme, SyncProvider provider) {
//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: theme.cardColor,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: Colors.grey.shade200),
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: theme.colorScheme.primary.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Icon(
//               Icons.history,
//               color: theme.colorScheme.primary,
//             ),
//           ),
//           const SizedBox(width: 16),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text(
//                   'Last Synchronization',
//                   style: TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 16,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   provider.lastSync != null
//                       ? _formatDateTime(provider.lastSync!)
//                       : 'Never synced',
//                   style: TextStyle(
//                     color: Colors.grey.shade600,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           if (provider.hasPendingSync)
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//               decoration: BoxDecoration(
//                 color: Colors.orange.shade100,
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(
//                     Icons.warning_amber,
//                     size: 16,
//                     color: Colors.orange.shade700,
//                   ),
//                   const SizedBox(width: 4),
//                   Text(
//                     'Pending',
//                     style: TextStyle(
//                       fontSize: 12,
//                       fontWeight: FontWeight.w500,
//                       color: Colors.orange.shade700,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildPendingRecordsCard(ThemeData theme) {
//     return FutureBuilder<Map<String, int>>(
//       future: _getPendingCounts(),
//       builder: (context, snapshot) {
//         final counts = snapshot.data ?? {};
//         final total = counts.values.fold(0, (sum, count) => sum + count);
//
//         return Container(
//           padding: const EdgeInsets.all(20),
//           decoration: BoxDecoration(
//             color: theme.cardColor,
//             borderRadius: BorderRadius.circular(16),
//             border: Border.all(color: Colors.grey.shade200),
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 children: [
//                   Icon(
//                     Icons.pending_actions,
//                     color: theme.colorScheme.secondary,
//                   ),
//                   const SizedBox(width: 12),
//                   Text(
//                     'Pending Uploads',
//                     style: TextStyle(
//                       fontWeight: FontWeight.bold,
//                       fontSize: 16,
//                       color: theme.colorScheme.secondary,
//                     ),
//                   ),
//                   const Spacer(),
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 12,
//                       vertical: 4,
//                     ),
//                     decoration: BoxDecoration(
//                       color: theme.colorScheme.secondary,
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                     child: Text(
//                       '$total',
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               if (total > 0) ...[
//                 const SizedBox(height: 16),
//                 const Divider(),
//                 const SizedBox(height: 12),
//                 ...counts.entries.map((entry) => Padding(
//                   padding: const EdgeInsets.symmetric(vertical: 4),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         _formatTableName(entry.key),
//                         style: TextStyle(color: Colors.grey.shade600),
//                       ),
//                       Text(
//                         '${entry.value}',
//                         style: const TextStyle(fontWeight: FontWeight.w600),
//                       ),
//                     ],
//                   ),
//                 )),
//               ],
//             ],
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _buildNetworkStatusCard(ThemeData theme) {
//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: theme.cardColor,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: Colors.grey.shade200),
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: Colors.green.shade50,
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Icon(
//               Icons.wifi,
//               color: Colors.green.shade600,
//             ),
//           ),
//           const SizedBox(width: 16),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text(
//                   'Network Status',
//                   style: TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 16,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 StreamBuilder<bool>(
//                   stream: _checkConnectivity(),
//                   builder: (context, snapshot) {
//                     final isConnected = snapshot.data ?? false;
//                     return Row(
//                       children: [
//                         Container(
//                           width: 8,
//                           height: 8,
//                           decoration: BoxDecoration(
//                             shape: BoxShape.circle,
//                             color: isConnected ? Colors.green : Colors.red,
//                           ),
//                         ),
//                         const SizedBox(width: 8),
//                         Text(
//                           isConnected ? 'Connected' : 'No Internet',
//                           style: TextStyle(
//                             color: isConnected ? Colors.green : Colors.red,
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                       ],
//                     );
//                   },
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildSyncButton(ThemeData theme) {
//     return Container(
//       padding: const EdgeInsets.all(24),
//       decoration: BoxDecoration(
//         color: theme.scaffoldBackgroundColor,
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, -4),
//           ),
//         ],
//       ),
//       child: SafeArea(
//         child: SizedBox(
//           width: double.infinity,
//           child: ElevatedButton(
//             onPressed: _currentStatus == SyncStatus.syncing
//                 ? null
//                 : _performSync,
//             style: ElevatedButton.styleFrom(
//               padding: const EdgeInsets.symmetric(vertical: 18),
//               backgroundColor: theme.colorScheme.primary,
//               foregroundColor: Colors.white,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(16),
//               ),
//               elevation: 0,
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 if (_currentStatus == SyncStatus.syncing)
//                   const SizedBox(
//                     width: 20,
//                     height: 20,
//                     child: CircularProgressIndicator(
//                       strokeWidth: 2,
//                       color: Colors.white,
//                     ),
//                   )
//                 else
//                   const Icon(Icons.sync),
//                 const SizedBox(width: 12),
//                 Text(
//                   _currentStatus == SyncStatus.syncing
//                       ? 'Syncing...'
//                       : 'Sync Now',
//                   style: const TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   String _formatDateTime(DateTime dateTime) {
//     return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
//   }
//
//   String _formatTableName(String tableName) {
//     return tableName
//         .split('_')
//         .map((word) => word[0].toUpperCase() + word.substring(1))
//         .join(' ');
//   }
//
//   Future<Map<String, int>> _getPendingCounts() async {
//     // Query sync_queue for pending counts by table
//     return {};
//   }
//
//   Stream<bool> _checkConnectivity() async* {
//     // Check internet connectivity
//     yield true;
//   }
// }
//
// enum SyncStatus { idle, syncing, completed, error }
//
// class SyncSummary {
//   final DateTime timestamp;
//   final int recordsSynced;
//
//   SyncSummary({
//     required this.timestamp,
//     required this.recordsSynced,
//   });
// }
// lib/screens/sync/sync_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ukulima_mobile_v1/core/database/app_database.dart';
import '../../providers/sync_provider.dart';
import '../../core/sync/sync_service.dart';
import '../../core/sync/sync_queue.dart';
import '../../widgets/common/animated_app_bar.dart';

class SyncScreen extends StatefulWidget {
  const SyncScreen({super.key});

  @override
  State<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends State<SyncScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  final SyncService _syncService = SyncService();
  final SyncQueue _syncQueue = SyncQueue();

  SyncStatus _currentStatus = SyncStatus.idle;
  String _statusMessage = 'Ready to sync';
  double _progress = 0;
  SyncSummary? _lastSyncSummary;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> _performSync1() async {
    setState(() {
      _currentStatus = SyncStatus.syncing;
      _statusMessage = 'Checking pending records...';
      _progress = 0.1;
    });

    try {
      // 🔥 STEP 1: UPLOAD FIRST - Prevent data loss!
      setState(() {
        _progress = 0.2;
        _statusMessage = 'Uploading pending records...';
      });

      final uploadResult = await _syncService.uploadPendingRecords();
      print('uploadResult: ${uploadResult.success}, ${uploadResult.error}, ${uploadResult.data}');
      if (!uploadResult.success) {
        _showSnackBar('Upload completed with issues: ${uploadResult.error}', isError: true);
      }

      setState(() {
        _progress = 0.5;
        _statusMessage = 'Downloading reference data...';
      });

      // 🔥 STEP 2: DOWNLOAD REFERENCE DATA
      final downloadResult = await _syncService.downloadReferenceData();

      if (!downloadResult.success) {
        throw Exception(downloadResult.error);
      }

      setState(() {
        _progress = 1.0;
        _currentStatus = SyncStatus.completed;
        _statusMessage = 'Sync completed successfully';
        _lastSyncSummary = SyncSummary(
          timestamp: DateTime.now(),
          recordsSynced: uploadResult.data?['total']?.toInt() ?? 0,
        );
      });

      // Update provider
      if (mounted) {
        context.read<SyncProvider>().updateLastSync();
        await context.read<SyncProvider>().refreshPendingCounts();
      }

      // Refresh the pending counts display
      setState(() {});

    } catch (e) {
      setState(() {
        _currentStatus = SyncStatus.error;
        _statusMessage = 'Sync failed: ${e.toString()}';
        _progress = 0;
      });
    }
  }

  // lib/screens/sync/sync_screen.dart
// Updated _performSync method with settings sync

  Future<void> _performSync() async {
    setState(() {
      _currentStatus = SyncStatus.syncing;
      _statusMessage = 'Checking pending records...';
      _progress = 0.1;
    });

    try {
      // 🔥 STEP 1: UPLOAD FIRST - Prevent data loss!
      setState(() {
        _progress = 0.2;
        _statusMessage = 'Uploading pending records...';
      });

      final uploadResult = await _syncService.uploadPendingRecords();
      print('uploadResult: ${uploadResult.success}, ${uploadResult.error}, ${uploadResult.data}');
      if (!uploadResult.success) {
        _showSnackBar('Upload completed with issues: ${uploadResult.error}', isError: true);
      }

      setState(() {
        _progress = 0.5;
        _statusMessage = 'Downloading reference data...';
      });

      // 🔥 STEP 2: DOWNLOAD REFERENCE DATA
      final downloadResult = await _syncService.downloadReferenceData();

      if (!downloadResult.success) {
        throw Exception(downloadResult.error);
      }

      // 🔥 STEP 3: SYNC DEDUCTION PERCENTAGE TO SHARED PREFERENCES
      await _syncDeductionSettings();

      setState(() {
        _progress = 1.0;
        _currentStatus = SyncStatus.completed;
        _statusMessage = 'Sync completed successfully';
        _lastSyncSummary = SyncSummary(
          timestamp: DateTime.now(),
          recordsSynced: uploadResult.data?['total']?.toInt() ?? 0,
        );
      });

      // Update provider
      if (mounted) {
        context.read<SyncProvider>().updateLastSync();
        await context.read<SyncProvider>().refreshPendingCounts();
      }

      // Refresh the pending counts display
      setState(() {});

    } catch (e) {
      setState(() {
        _currentStatus = SyncStatus.error;
        _statusMessage = 'Sync failed: ${e.toString()}';
        _progress = 0;
      });
    }
  }

// 🔥 NEW METHOD: Sync deduction percentage from local settings table to SharedPreferences
  Future<void> _syncDeductionSettings() async {
    try {
      AppDatabase appDatabase = AppDatabase();
      final db = await appDatabase.database;
      final result = await db.query('settings', limit: 1);

      if (result.isNotEmpty) {
        final settings = result.first;
        final percentage = settings['deductionPercentage'];

        if (percentage != null) {
          // Convert to double
          final deductionValue = (percentage is num)
              ? percentage.toDouble()
              : double.tryParse(percentage.toString()) ?? 30.0;

          // Save to SharedPreferences for quick access
          final prefs = await SharedPreferences.getInstance();
          await prefs.setDouble('deduction_percentage', deductionValue);

          print('✅ Deduction percentage synced: $deductionValue%');
        } else {
          // Default fallback
          final prefs = await SharedPreferences.getInstance();
          await prefs.setDouble('deduction_percentage', 30.0);
          print('⚠️ Deduction percentage not found, using default: 30%');
        }
      } else {
        // No settings found, use default
        final prefs = await SharedPreferences.getInstance();
        await prefs.setDouble('deduction_percentage', 30.0);
        print('⚠️ No settings table data, using default deduction: 30%');
      }
    } catch (e) {
      print('❌ Failed to sync deduction settings: $e');
      // Still set a default
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setDouble('deduction_percentage', 30.0);
      } catch (_) {}
    }
  }

  // 🔥 FIXED: Proper implementation to get pending counts
  Future<Map<String, int>> _getPendingCounts() async {
    try {
      return await _syncQueue.getPendingCountsByTable();
    } catch (e) {
      return {};
    }
  }

  // 🔥 FIXED: Proper implementation to check connectivity
  Stream<bool> _checkConnectivity() async* {
    final connectivity = Connectivity();

    // Initial check
    final initialResult = await connectivity.checkConnectivity();
    yield initialResult != ConnectivityResult.none;

    // Listen to changes
    await for (final result in connectivity.onConnectivityChanged) {
      yield result != ConnectivityResult.none;
    }
  }

  // 🔥 ADDED: Manual refresh of pending counts
  Future<void> _refreshPendingCounts() async {
    await context.read<SyncProvider>().refreshPendingCounts();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final syncProvider = context.watch<SyncProvider>();

    return Scaffold(
      appBar: AnimatedAppBar(
        title: 'Sync Center',
        actions: [
          if (_currentStatus != SyncStatus.syncing) ...[
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                _refreshPendingCounts();
                _performSync();
              },
              tooltip: 'Sync Now',
            ),
          ],
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.colorScheme.primary.withOpacity(0.05),
              Colors.transparent,
            ],
          ),
        ),
        child: RefreshIndicator(
          onRefresh: _refreshPendingCounts,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      // Sync Status Card
                      _buildSyncStatusCard(theme),
                      const SizedBox(height: 24),

                      // Last Sync Info
                      _buildLastSyncCard(theme, syncProvider),
                      const SizedBox(height: 24),

                      // Pending Records - 🔥 Using syncProvider directly for consistency
                      _buildPendingRecordsCard(theme, syncProvider),
                      const SizedBox(height: 24),

                      // Network Status
                      _buildNetworkStatusCard(theme),
                    ],
                  ),
                ),
              ),

              // Sync Button
              _buildSyncButton(theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSyncStatusCard(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          RotationTransition(
            turns: _currentStatus == SyncStatus.syncing
                ? _animationController
                : const AlwaysStoppedAnimation(0),
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.primary,
                    theme.colorScheme.secondary,
                  ],
                ),
              ),
              child: Icon(
                _getStatusIcon(),
                size: 40,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            _statusMessage,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          if (_currentStatus == SyncStatus.syncing) ...[
            const SizedBox(height: 20),
            LinearProgressIndicator(
              value: _progress,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation(theme.colorScheme.primary),
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
            const SizedBox(height: 8),
            Text(
              '${(_progress * 100).toInt()}%',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }

  IconData _getStatusIcon() {
    switch (_currentStatus) {
      case SyncStatus.idle:
        return Icons.cloud_outlined;
      case SyncStatus.syncing:
        return Icons.sync;
      case SyncStatus.completed:
        return Icons.cloud_done;
      case SyncStatus.error:
        return Icons.cloud_off;
    }
  }

  Widget _buildLastSyncCard(ThemeData theme, SyncProvider provider) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.history,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Last Synchronization',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  provider.lastSync != null
                      ? _formatDateTime(provider.lastSync!)
                      : 'Never synced',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          if (provider.hasPendingSync)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.orange.shade100,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.warning_amber,
                    size: 16,
                    color: Colors.orange.shade700,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${provider.pendingCount} Pending',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.orange.shade700,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // 🔥 FIXED: Now uses SyncProvider directly for consistency with app bar badge
  Widget _buildPendingRecordsCard(ThemeData theme, SyncProvider provider) {
    final counts = provider.pendingCounts;
    final total = provider.pendingCount;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.pending_actions,
                color: theme.colorScheme.secondary,
              ),
              const SizedBox(width: 12),
              Text(
                'Pending Uploads',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: theme.colorScheme.secondary,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: total > 0 ? Colors.orange : theme.colorScheme.secondary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$total',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (total > 0 && counts.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            ...counts.entries.map((entry) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _formatTableName(entry.key),
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${entry.value}',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.primary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            )),
          ] else if (total > 0 && counts.isEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'Loading details...',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
            ),
          ] else if (total == 0) ...[
            const SizedBox(height: 16),
            Center(
              child: Column(
                children: [
                  Icon(Icons.check_circle, color: Colors.green.shade400, size: 32),
                  const SizedBox(height: 8),
                  Text(
                    'All data synced!',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNetworkStatusCard(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          StreamBuilder<bool>(
            stream: _checkConnectivity(),
            builder: (context, snapshot) {
              final isConnected = snapshot.data ?? false;
              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isConnected ? Colors.green.shade50 : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isConnected ? Icons.wifi : Icons.wifi_off,
                  color: isConnected ? Colors.green.shade600 : Colors.red.shade600,
                ),
              );
            },
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Network Status',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                StreamBuilder<bool>(
                  stream: _checkConnectivity(),
                  builder: (context, snapshot) {
                    final isConnected = snapshot.data ?? false;
                    return Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isConnected ? Colors.green : Colors.red,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isConnected ? 'Connected to Internet' : 'No Internet Connection',
                          style: TextStyle(
                            color: isConnected ? Colors.green : Colors.red,
                            fontWeight: FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSyncButton(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _currentStatus == SyncStatus.syncing
                ? null
                : _performSync,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 18),
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_currentStatus == SyncStatus.syncing)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                else
                  const Icon(Icons.sync),
                const SizedBox(width: 12),
                Text(
                  _currentStatus == SyncStatus.syncing
                      ? 'Syncing...'
                      : 'Sync Now',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String _formatTableName(String tableName) {
    final formatted = tableName
        .split('_')
        .map((word) => word.isNotEmpty ? word[0].toUpperCase() + word.substring(1) : '')
        .join(' ');

    // Map common table names to user-friendly names
    const mappings = {
      'purchases': 'Purchases',
      'bales': 'Bales',
      'rebales': 'Rebales',
      'rebale bales': 'Rebale Bales (Junction)',
      'transports': 'Transports',
      'transport rebales': 'Transport Rebales (Junction)',
      'farmer loans': 'Farmer Loans',
      'loan deductions': 'Loan Deductions',
      'farmers': 'Farmers',
    };

    return mappings[tableName] ?? formatted;
  }
}

enum SyncStatus { idle, syncing, completed, error }

class SyncSummary {
  final DateTime timestamp;
  final int recordsSynced;

  SyncSummary({
    required this.timestamp,
    required this.recordsSynced,
  });
}