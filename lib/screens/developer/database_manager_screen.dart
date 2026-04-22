// lib/screens/developer/database_manager_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ukulima_mobile_v1/config/app_config.dart';
import 'package:ukulima_mobile_v1/screens/developer/table_content_screen.dart';
import '../../providers/auth_provider.dart';
import '../../core/database/app_database.dart';
import '../../widgets/common/animated_app_bar.dart';

class DatabaseManagerScreen extends StatefulWidget {
  const DatabaseManagerScreen({super.key});

  @override
  State<DatabaseManagerScreen> createState() => _DatabaseManagerScreenState();
}

class _DatabaseManagerScreenState extends State<DatabaseManagerScreen> {
  final AppDatabase _database = AppDatabase();
  Map<String, int> _tableStats = {};
  bool _isLoading = false;
  String _dbPath = 'Loading...';

  @override
  void initState() {
    super.initState();
    _loadStats();
    getAppDatabasePath();
  }


  Future<String?> getAppDatabasePath() async {
    SharedPreferences sp = await SharedPreferences.getInstance();
    _dbPath = sp.getString(AppConfig.DB_PATH) ?? 'Failed to load path';
    return sp.getString(AppConfig.DB_PATH);
  }

  Future<void> _loadStats() async {
    setState(() => _isLoading = true);
    try {
      final stats = await _database.getTableStats();
      setState(() => _tableStats = stats);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _clearAllTables() async {
    final confirmed = await _showConfirmDialog(
      'Clear All Data',
      'This will delete all operational data. Reference data will be preserved. This action cannot be undone.',
      isDestructive: true,
    );

    if (confirmed != true) return;

    setState(() => _isLoading = true);
    try {
      await _database.clearAllTables();
      await _loadStats();
      _showSnackBar('All tables cleared successfully');
    } catch (e) {
      _showSnackBar('Error: ${e.toString()}', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteDatabase() async {
    final confirmed = await _showConfirmDialog(
      'Delete Database',
      'This will completely delete the entire database. All data will be lost forever. This action cannot be undone.',
      isDestructive: true,
    );

    if (confirmed != true) return;

    // Second confirmation for safety
    final doubleConfirmed = await _showConfirmDialog(
      'Are you absolutely sure?',
      'All offline data will be permanently deleted. The app will need to be restarted.',
      isDestructive: true,
    );

    if (doubleConfirmed != true) return;

    setState(() => _isLoading = true);
    try {
      await _database.deleteDatabase('${AppConfig.databaseName}.db');
      _showSnackBar('Database deleted. Please restart the app.');

      // Exit app
      Future.delayed(const Duration(seconds: 2), () {
        // Force app restart or exit
      });
    } catch (e) {
      _showSnackBar('Error: ${e.toString()}', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<bool?> _showConfirmDialog(
    String title,
    String message, {
    bool isDestructive = false,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Icon(
              isDestructive ? Icons.warning_amber : Icons.info_outline,
              color: isDestructive ? Colors.red : Colors.blue,
            ),
            const SizedBox(width: 12),
            Text(title),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: isDestructive ? Colors.red : null,
            ),
            child: Text(isDestructive ? 'Delete' : 'Confirm'),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    // Only allow developer role
    if (authProvider.currentUser?.role != 'developer') {
      return Scaffold(
        appBar: AppBar(title: const Text('Access Denied')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.security,
                size: 64,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 16),
              const Text(
                'Access Restricted',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Only developers can access this page',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AnimatedAppBar(
        title: 'Database Manager',
        backgroundColor: Colors.red.shade50,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Warning Banner
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.warning_amber, color: Colors.red.shade700),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Developer Mode - Dangerous operations ahead',
                            style: TextStyle(
                              color: Colors.red.shade700,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Database Info
                  _buildInfoCard(),
                  const SizedBox(height: 24),

                  // Table Statistics
                  _buildTableStatsCard(),
                  const SizedBox(height: 24),

                  // Dangerous Actions
                  _buildDangerZoneCard(),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Database Information',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildInfoRow('Database Name', AppConfig.databaseName),
          _buildInfoRow('Version', AppConfig.databaseVersion.toString()),
          _buildInfoRow('Device ID', AppConfig.deviceId),
          _buildInfoRow('Total Tables', _tableStats.length.toString()),
          _buildInfoRow('Total Records', _getTotalRecords().toString()),
          _buildInfoRow('DB path', _dbPath),
        ],
      ),
    );
  }

  Widget _buildTableStatsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Table Statistics',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _loadStats,
              ),
            ],
          ),
          const SizedBox(height: 16),
          // ..._tableStats.entries.map((entry) => Padding(
          //   padding: const EdgeInsets.symmetric(vertical: 8),
          //   child: Row(
          //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //     children: [
          //       Text(
          //         _formatTableName(entry.key),
          //         style: const TextStyle(fontWeight: FontWeight.w500),
          //       ),
          //       Container(
          //         padding: const EdgeInsets.symmetric(
          //           horizontal: 12,
          //           vertical: 4,
          //         ),
          //         decoration: BoxDecoration(
          //           color: Theme.of(context).colorScheme.primaryContainer,
          //           borderRadius: BorderRadius.circular(20),
          //         ),
          //         child: Text(
          //           '${entry.value} records',
          //           style: TextStyle(
          //             color: Theme.of(context).colorScheme.primary,
          //             fontWeight: FontWeight.w600,
          //             fontSize: 12,
          //           ),
          //         ),
          //       ),
          //     ],
          //   ),
          // )),
          ..._tableStats.entries.map((entry) => InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TableContentScreen(
                    tableName: entry.key,
                  ),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _formatTableName(entry.key),
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${entry.value} records',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )),
          // ..._tableStats.entries.map((entry) => ListTile(
          //   title: Text(_formatTableName(entry.key)),
          //   trailing: Container(
          //     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          //     decoration: BoxDecoration(
          //       color: Theme.of(context).colorScheme.primaryContainer,
          //       borderRadius: BorderRadius.circular(20),
          //     ),
          //     child: Text('${entry.value} rows'),
          //   ),
          //   onTap: () {
          //     Navigator.push(
          //       context,
          //       MaterialPageRoute(
          //         builder: (context) => TableContentScreen(
          //           tableName: entry.key,
          //         ),
          //       ),
          //     );
          //   },
          // )),
        ],
      ),
    );
  }

  Widget _buildDangerZoneCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.dangerous, color: Colors.red.shade700),
              const SizedBox(width: 12),
              Text(
                'Danger Zone',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.red.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'These actions are irreversible. Proceed with extreme caution.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 20),

          // Clear All Tables Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _clearAllTables,
              icon: const Icon(Icons.delete_sweep),
              label: const Text('Clear All Tables'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                foregroundColor: Colors.orange.shade700,
                side: BorderSide(color: Colors.orange.shade300),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Delete Database Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _deleteDatabase,
              icon: const Icon(Icons.delete_forever),
              label: const Text('Delete Entire Database'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.grey.shade600),
          ),
          Expanded(
            child: Text(
              textAlign: TextAlign.right,
              value,
              softWrap: true,
              style: const TextStyle(fontWeight: FontWeight.w600,),
            ),
          ),
        ],
      ),
    );
  }

  int _getTotalRecords() {
    return _tableStats.values.fold(0, (sum, count) => sum + count);
  }

  String _formatTableName(String tableName) {
    return tableName
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }
}