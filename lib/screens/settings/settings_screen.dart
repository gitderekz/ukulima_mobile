// lib/screens/settings/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../../providers/theme_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/sync_provider.dart';
import '../../providers/auth_provider.dart';
import '../../core/database/app_database.dart';
import '../../config/app_config.dart';
import '../../widgets/common/animated_app_bar.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  double _deductionPercentage = 30.0;
  String _databaseSize = 'Calculating...';
  int _errorLogsCount = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await Future.wait([
      _loadDeductionPercentage(),
      _getDatabaseSize(),
      _getErrorLogsCount(),
    ]);
  }

  Future<void> _loadDeductionPercentage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final percentage = prefs.getDouble('deduction_percentage') ?? 30.0;
      setState(() => _deductionPercentage = percentage);
    } catch (_) {
      setState(() => _deductionPercentage = 30.0);
    }
  }

  Future<void> _getDatabaseSize() async {
    try {
      final dbPath = await getDatabasesPath();
      final file = File('$dbPath/${AppConfig.databaseName}');
      if (await file.exists()) {
        final size = await file.length();
        if (size < 1024) {
          setState(() => _databaseSize = '$size B');
        } else if (size < 1024 * 1024) {
          setState(() => _databaseSize = '${(size / 1024).toStringAsFixed(1)} KB');
        } else {
          setState(() => _databaseSize = '${(size / (1024 * 1024)).toStringAsFixed(1)} MB');
        }
      } else {
        setState(() => _databaseSize = 'N/A');
      }
    } catch (_) {
      setState(() => _databaseSize = 'Unknown');
    }
  }

  Future<void> _getErrorLogsCount() async {
    try {
      final db = await AppDatabase().database;
      final result = await db.rawQuery('SELECT COUNT(*) as count FROM error_logs');
      setState(() => _errorLogsCount = result.first['count'] as int? ?? 0);
    } catch (_) {
      setState(() => _errorLogsCount = 0);
    }
  }

  Stream<bool> _checkConnectivity() async* {
    final connectivity = Connectivity();
    final initial = await connectivity.checkConnectivity();
    yield initial != ConnectivityResult.none;
    await for (final result in connectivity.onConnectivityChanged) {
      yield result != ConnectivityResult.none;
    }
  }

  String _getLanguageName(String code) {
    switch (code) {
      case 'en': return 'English';
      case 'sw': return 'Swahili';
      case 'fr': return 'French';
      default: return code;
    }
  }

  void _showLanguageDialog() {
    final languageProvider = context.read<LanguageProvider>();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(title: const Text('English'), value: 'en',
                groupValue: languageProvider.languageCode,
                onChanged: (v) { if (v != null) { languageProvider.setLanguage(v); Navigator.pop(context); } }),
            RadioListTile<String>(title: const Text('Swahili'), value: 'sw',
                groupValue: languageProvider.languageCode,
                onChanged: (v) { if (v != null) { languageProvider.setLanguage(v); Navigator.pop(context); } }),
            RadioListTile<String>(title: const Text('French'), value: 'fr',
                groupValue: languageProvider.languageCode,
                onChanged: (v) { if (v != null) { languageProvider.setLanguage(v); Navigator.pop(context); } }),
          ],
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeProvider = context.watch<ThemeProvider>();
    final languageProvider = context.watch<LanguageProvider>();
    final syncProvider = context.watch<SyncProvider>();
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AnimatedAppBar(title: 'Settings'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ==================== APPEARANCE SECTION ====================
            _buildSectionHeader('Appearance', Icons.palette_outlined, theme),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  // Dark Mode
                  SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    title: const Text('Dark Mode'),
                    subtitle: Text(themeProvider.isDarkMode ? 'Enabled' : 'Disabled',
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                    secondary: Icon(
                      themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                      color: theme.colorScheme.primary,
                    ),
                    value: themeProvider.isDarkMode,
                    onChanged: (_) => themeProvider.toggleTheme(),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),

                  // Language
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    title: const Text('Language'),
                    subtitle: Text(_getLanguageName(languageProvider.languageCode),
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                    leading: Icon(Icons.language, color: theme.colorScheme.primary),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _showLanguageDialog,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ==================== SYNC & DATA SECTION ====================
            _buildSectionHeader('Sync & Data', Icons.cloud_outlined, theme),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  // Sync Status
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    leading: Icon(
                      syncProvider.hasPendingSync ? Icons.sync : Icons.cloud_done,
                      color: syncProvider.hasPendingSync ? Colors.orange : Colors.green,
                    ),
                    title: const Text('Sync Status'),
                    subtitle: Text(
                      syncProvider.hasPendingSync ? '${syncProvider.pendingCount} items pending' : 'All synced',
                      style: TextStyle(
                        color: syncProvider.hasPendingSync ? Colors.orange : Colors.green,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.pushNamed(context, '/sync'),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),

                  // Last Sync
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    leading: Icon(Icons.history, color: theme.colorScheme.primary),
                    title: const Text('Last Sync'),
                    subtitle: Text(
                      syncProvider.lastSync != null ? _formatDateTime(syncProvider.lastSync!) : 'Never synced',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                    ),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),

                  // Network Status
                  StreamBuilder<bool>(
                    stream: _checkConnectivity(),
                    builder: (context, snapshot) {
                      final isConnected = snapshot.data ?? false;
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                        leading: Icon(
                          isConnected ? Icons.wifi : Icons.wifi_off,
                          color: isConnected ? Colors.green : Colors.red,
                        ),
                        title: const Text('Network Status'),
                        subtitle: Text(
                          isConnected ? 'Connected to Internet' : 'No Internet Connection',
                          style: TextStyle(
                            color: isConnected ? Colors.green : Colors.red,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),

                  // Local Database Size
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    leading: Icon(Icons.storage, color: theme.colorScheme.primary),
                    title: const Text('Local Database'),
                    subtitle: Text(_databaseSize, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                    trailing: IconButton(
                      icon: const Icon(Icons.refresh, size: 20),
                      onPressed: () async {
                        await _getDatabaseSize();
                        _showSnackBar('Database size refreshed');
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ==================== LOAN SETTINGS SECTION ====================
            _buildSectionHeader('Loan Settings', Icons.account_balance_outlined, theme),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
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
                      Icon(Icons.percent, color: theme.colorScheme.primary),
                      const SizedBox(width: 12),
                      const Text(
                        'Loan Deduction Percentage',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Percentage of crop sale amount deducted as loan repayment',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Slider(
                          value: _deductionPercentage,
                          min: 0,
                          max: 100,
                          divisions: 20,
                          label: '${_deductionPercentage.toStringAsFixed(0)}%',
                          onChanged: (value) {
                            setState(() => _deductionPercentage = value);
                          },
                          onChangeEnd: (value) async {
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setDouble('deduction_percentage', value);
                            _showSnackBar('Deduction set to ${value.toStringAsFixed(0)}%');
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${_deductionPercentage.toStringAsFixed(0)}%',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Quick preset buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [10, 20, 30, 50, 70].map((value) {
                      return ChoiceChip(
                        label: Text('$value%', style: const TextStyle(fontSize: 12)),
                        selected: _deductionPercentage == value.toDouble(),
                        onSelected: (selected) {
                          if (selected) {
                            setState(() => _deductionPercentage = value.toDouble());
                            SharedPreferences.getInstance().then((prefs) {
                              prefs.setDouble('deduction_percentage', value.toDouble());
                            });
                          }
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ==================== SYSTEM INFO SECTION ====================
            _buildSectionHeader('System Information', Icons.info_outline, theme),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    leading: Icon(Icons.info_outline, color: theme.colorScheme.primary),
                    title: const Text('App Version'),
                    subtitle: Text('v${AppConfig.version}',
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    leading: Icon(Icons.devices, color: theme.colorScheme.primary),
                    title: const Text('Device ID'),
                    subtitle: Text(AppConfig.deviceId,
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    leading: Icon(Icons.code, color: theme.colorScheme.primary),
                    title: const Text('Environment'),
                    subtitle: Text('Development',
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                  ),
                ],
              ),
            ),

            // ==================== DEVELOPER SECTION ====================
            if (authProvider.isDeveloper) ...[
              const SizedBox(height: 24),
              _buildSectionHeader('Developer Tools', Icons.code, theme),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Column(
                  children: [
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                      leading: Icon(Icons.error_outline, color: _errorLogsCount > 0 ? Colors.red : Colors.green),
                      title: const Text('Error Logs'),
                      subtitle: Text('$_errorLogsCount error${_errorLogsCount == 1 ? '' : 's'} recorded',
                          style: TextStyle(fontSize: 13,
                              color: _errorLogsCount > 0 ? Colors.red : Colors.green)),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.pushNamed(context, '/error-logs'),
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                      leading: Icon(Icons.storage, color: Colors.red.shade400),
                      title: Text('Database Manager', style: TextStyle(color: Colors.red.shade700)),
                      subtitle: const Text('Manage local database tables',
                          style: TextStyle(fontSize: 13, color: Colors.grey)),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.pushNamed(context, '/database-manager'),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, ThemeData theme) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: theme.colorScheme.primary, size: 18),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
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
}