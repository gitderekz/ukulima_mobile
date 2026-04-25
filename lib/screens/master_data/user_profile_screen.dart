// // lib/screens/master_data/user_profile_screen.dart
// import 'package:connectivity_plus/connectivity_plus.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:sqflite_common_ffi/sqflite_ffi.dart';
// import 'package:ukulima_mobile_v1/core/database/app_database.dart';
// import 'package:ukulima_mobile_v1/providers/sync_provider.dart';
// import '../../l10n/app_localizations.dart';
// import 'package:ukulima_mobile_v1/l10n/app_localizations.dart';
// import '../../providers/auth_provider.dart';
// import '../../providers/theme_provider.dart';
// import '../../providers/language_provider.dart';
// import '../../widgets/common/animated_app_bar.dart';
// import '../../config/app_config.dart';
// import 'dart:io';
//
// class UserProfileScreen extends StatefulWidget {
//   const UserProfileScreen({super.key});
//
//   @override
//   State<UserProfileScreen> createState() => _UserProfileScreenState();
// }
//
// class _UserProfileScreenState extends State<UserProfileScreen>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _animationController;
//   final _formKey = GlobalKey<FormState>();
//
//   late TextEditingController _firstNameController;
//   late TextEditingController _lastNameController;
//   late TextEditingController _emailController;
//   late TextEditingController _phoneController;
//
//   bool _isEditing = false;
//   bool _isLoading = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _animationController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 600),
//     )..forward();
//     _initializeControllers();
//   }
//
//   @override
//   void dispose() {
//     _animationController.dispose();
//     _firstNameController.dispose();
//     _lastNameController.dispose();
//     _emailController.dispose();
//     _phoneController.dispose();
//     super.dispose();
//   }
//
//   void _initializeControllers() {
//     final user = context.read<AuthProvider>().currentUser;
//     _firstNameController = TextEditingController(text: user?.firstName ?? '');
//     _lastNameController = TextEditingController(text: user?.lastName ?? '');
//     _emailController = TextEditingController(text: user?.email ?? '');
//     _phoneController = TextEditingController(text: user?.phone ?? '');
//   }
//
//   Future<void> _saveProfile() async {
//     if (!_formKey.currentState!.validate()) return;
//
//     setState(() => _isLoading = true);
//
//     try {
//       // Update profile logic here
//       await Future.delayed(const Duration(seconds: 1));
//
//       setState(() => _isEditing = false);
//       _showSnackBar('Profile updated successfully');
//     } catch (e) {
//       _showSnackBar('Failed to update profile: $e', isError: true);
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }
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
//   // Add these methods inside _UserProfileScreenState class
//
//   Future<double> _getDeductionPercentage() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       return prefs.getDouble('deduction_percentage') ?? 30.0;
//     } catch (_) {
//       return 30.0;
//     }
//   }
//
//   Future<String> _getDatabaseSize() async {
//     try {
//       final db = await AppDatabase().database;
//       final dbPath = await getDatabasesPath();
//       final file = File('$dbPath/${AppConfig.databaseName}');
//       if (await file.exists()) {
//         final size = await file.length();
//         if (size < 1024) return '$size B';
//         if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)} KB';
//         return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
//       }
//       return 'Unknown';
//     } catch (_) {
//       return 'Unknown';
//     }
//   }
//
//   Future<int> _getErrorLogsCount() async {
//     try {
//       final db = await AppDatabase().database;
//       final result = await db.rawQuery('SELECT COUNT(*) as count FROM error_logs');
//       return result.first['count'] as int? ?? 0;
//     } catch (_) {
//       return 0;
//     }
//   }
//
//   Stream<bool> _checkConnectivity() async* {
//     final connectivity = Connectivity();
//     final initial = await connectivity.checkConnectivity();
//     yield initial != ConnectivityResult.none;
//     await for (final result in connectivity.onConnectivityChanged) {
//       yield result != ConnectivityResult.none;
//     }
//   }
//
//   String _formatDateTime(DateTime dateTime) {
//     return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final l10n = AppLocalizations.of(context)!;
//     final authProvider = context.watch<AuthProvider>();
//     final themeProvider = context.watch<ThemeProvider>();
//     final languageProvider = context.watch<LanguageProvider>();
//     final user = authProvider.currentUser;
//
//     return Scaffold(
//       appBar: AnimatedAppBar(
//         title: 'Profile',
//         actions: [
//           if (!_isEditing)
//             IconButton(
//               icon: const Icon(Icons.edit),
//               onPressed: () => setState(() => _isEditing = true),
//             ),
//           if (_isEditing)
//             IconButton(
//               icon: const Icon(Icons.close),
//               onPressed: () {
//                 setState(() => _isEditing = false);
//                 _initializeControllers();
//               },
//             ),
//         ],
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           children: [
//             // Profile Header
//             Center(
//               child: Column(
//                 children: [
//                   Stack(
//                     children: [
//                       Container(
//                         width: 100,
//                         height: 100,
//                         decoration: BoxDecoration(
//                           gradient: LinearGradient(
//                             colors: [
//                               theme.colorScheme.primary,
//                               theme.colorScheme.secondary,
//                             ],
//                           ),
//                           shape: BoxShape.circle,
//                           boxShadow: [
//                             BoxShadow(
//                               color: theme.colorScheme.primary.withOpacity(0.3),
//                               blurRadius: 20,
//                               offset: const Offset(0, 8),
//                             ),
//                           ],
//                         ),
//                         child: Center(
//                           child: Text(
//                             user?.firstName[0] ?? 'U',
//                             style: const TextStyle(
//                               fontSize: 40,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.white,
//                             ),
//                           ),
//                         ),
//                       ),
//                       if (!_isEditing)
//                         Positioned(
//                           bottom: 0,
//                           right: 0,
//                           child: Container(
//                             padding: const EdgeInsets.all(4),
//                             decoration: BoxDecoration(
//                               color: Colors.green,
//                               shape: BoxShape.circle,
//                               border: Border.all(
//                                 color: theme.scaffoldBackgroundColor,
//                                 width: 3,
//                               ),
//                             ),
//                             child: const Icon(
//                               Icons.check,
//                               size: 16,
//                               color: Colors.white,
//                             ),
//                           ),
//                         ),
//                     ],
//                   ),
//                   const SizedBox(height: 16),
//                   Text(
//                     '${user?.firstName} ${user?.lastName}',
//                     style: const TextStyle(
//                       fontSize: 24,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                   Text(
//                     user?.role.toUpperCase() ?? '',
//                     style: TextStyle(
//                       fontSize: 14,
//                       color: Colors.grey.shade600,
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 12,
//                       vertical: 4,
//                     ),
//                     decoration: BoxDecoration(
//                       color: authProvider.isOfflineMode
//                           ? Colors.orange.shade100
//                           : Colors.green.shade100,
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                     child: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Icon(
//                           authProvider.isOfflineMode
//                               ? Icons.wifi_off
//                               : Icons.wifi,
//                           size: 14,
//                           color: authProvider.isOfflineMode
//                               ? Colors.orange.shade700
//                               : Colors.green.shade700,
//                         ),
//                         const SizedBox(width: 4),
//                         Text(
//                           authProvider.isOfflineMode
//                               ? 'Offline Mode'
//                               : 'Online',
//                           style: TextStyle(
//                             fontSize: 12,
//                             color: authProvider.isOfflineMode
//                                 ? Colors.orange.shade700
//                                 : Colors.green.shade700,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//
//             const SizedBox(height: 32),
//
//             // Profile Form
//             Form(
//               key: _formKey,
//               child: Column(
//                 children: [
//                   _buildTextField(
//                     controller: _firstNameController,
//                     label: 'First Name',
//                     icon: Icons.person_outline,
//                     enabled: _isEditing,
//                   ),
//                   const SizedBox(height: 16),
//                   _buildTextField(
//                     controller: _lastNameController,
//                     label: 'Last Name',
//                     icon: Icons.person_outline,
//                     enabled: _isEditing,
//                   ),
//                   const SizedBox(height: 16),
//                   _buildTextField(
//                     controller: _emailController,
//                     label: 'Email',
//                     icon: Icons.email_outlined,
//                     enabled: _isEditing,
//                     keyboardType: TextInputType.emailAddress,
//                   ),
//                   const SizedBox(height: 16),
//                   _buildTextField(
//                     controller: _phoneController,
//                     label: 'Phone',
//                     icon: Icons.phone_outlined,
//                     enabled: _isEditing,
//                     keyboardType: TextInputType.phone,
//                   ),
//
//                   if (_isEditing) ...[
//                     const SizedBox(height: 24),
//                     SizedBox(
//                       width: double.infinity,
//                       child: ElevatedButton(
//                         onPressed: _isLoading ? null : _saveProfile,
//                         style: ElevatedButton.styleFrom(
//                           padding: const EdgeInsets.symmetric(vertical: 16),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                         ),
//                         child: _isLoading
//                             ? const SizedBox(
//                           width: 20,
//                           height: 20,
//                           child: CircularProgressIndicator(
//                             strokeWidth: 2,
//                             color: Colors.white,
//                           ),
//                         )
//                             : const Text(
//                           'Save Changes',
//                           style: TextStyle(fontSize: 16),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ],
//               ),
//             ),
//
//             const SizedBox(height: 32),
//
//             // Settings Section
//             Container(
//               padding: const EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                 color: theme.cardColor,
//                 borderRadius: BorderRadius.circular(16),
//                 border: Border.all(color: Colors.grey.shade200),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'App Settings',
//                     style: theme.textTheme.titleMedium?.copyWith(
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                   const SizedBox(height: 16),
//
//                   // Dark Mode Toggle
//                   SwitchListTile(
//                     contentPadding: EdgeInsets.zero,
//                     title: const Text('Dark Mode'),
//                     subtitle: Text(
//                       themeProvider.isDarkMode ? 'Enabled' : 'Disabled',
//                     ),
//                     secondary: Icon(
//                       themeProvider.isDarkMode
//                           ? Icons.dark_mode
//                           : Icons.light_mode,
//                     ),
//                     value: themeProvider.isDarkMode,
//                     onChanged: (_) => themeProvider.toggleTheme(),
//                   ),
//
//                   // Language Selection
//                   ListTile(
//                     contentPadding: EdgeInsets.zero,
//                     title: const Text('Language'),
//                     subtitle: Text(_getLanguageName(languageProvider.languageCode)),
//                     leading: const Icon(Icons.language),
//                     trailing: const Icon(Icons.chevron_right),
//                     onTap: _showLanguageDialog,
//                   ),
//
//                   const Divider(),
//
//                   // App Info
//                   ListTile(
//                     contentPadding: EdgeInsets.zero,
//                     title: const Text('App Version'),
//                     subtitle: Text('v${AppConfig.version}'),
//                     leading: const Icon(Icons.info_outline),
//                   ),
//                   ListTile(
//                     contentPadding: EdgeInsets.zero,
//                     title: const Text('Device ID'),
//                     subtitle: Text(AppConfig.deviceId),
//                     leading: const Icon(Icons.devices),
//                   ),
//
//                   // lib/screens/master_data/user_profile_screen.dart
// // Add these ListTile items below the Device ID section
// // 🔥 NEW: Sync Status
//                   ListTile(
//                     contentPadding: EdgeInsets.zero,
//                     title: const Text('Sync Status'),
//                     subtitle: Consumer<SyncProvider>(
//                       builder: (context, syncProvider, _) {
//                         return Text(
//                           syncProvider.hasPendingSync
//                               ? '${syncProvider.pendingCount} items pending'
//                               : 'All synced',
//                           style: TextStyle(
//                             color: syncProvider.hasPendingSync ? Colors.orange : Colors.green,
//                             fontWeight: FontWeight.w500,
//                           ),
//                         );
//                       },
//                     ),
//                     leading: Consumer<SyncProvider>(
//                       builder: (context, syncProvider, _) {
//                         return Icon(
//                           syncProvider.hasPendingSync ? Icons.sync : Icons.cloud_done,
//                           color: syncProvider.hasPendingSync ? Colors.orange : Colors.green,
//                         );
//                       },
//                     ),
//                   ),
//
// // 🔥 NEW: Last Sync Time
//                   Consumer<SyncProvider>(
//                     builder: (context, syncProvider, _) {
//                       return ListTile(
//                         contentPadding: EdgeInsets.zero,
//                         title: const Text('Last Sync'),
//                         subtitle: Text(
//                           syncProvider.lastSync != null
//                               ? _formatDateTime(syncProvider.lastSync!)
//                               : 'Never synced',
//                           style: TextStyle(
//                             color: Colors.grey.shade600,
//                             fontSize: 13,
//                           ),
//                         ),
//                         leading: const Icon(Icons.history),
//                       );
//                     },
//                   ),
//
// // 🔥 NEW: Network Status
//                   StreamBuilder<bool>(
//                     stream: _checkConnectivity(),
//                     builder: (context, snapshot) {
//                       final isConnected = snapshot.data ?? false;
//                       return ListTile(
//                         contentPadding: EdgeInsets.zero,
//                         title: const Text('Network Status'),
//                         subtitle: Text(
//                           isConnected ? 'Online' : 'Offline',
//                           style: TextStyle(
//                             color: isConnected ? Colors.green : Colors.red,
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                         leading: Icon(
//                           isConnected ? Icons.wifi : Icons.wifi_off,
//                           color: isConnected ? Colors.green : Colors.red,
//                         ),
//                       );
//                     },
//                   ),
//
// // 🔥 NEW: Deduction Percentage
//                   FutureBuilder<double>(
//                     future: _getDeductionPercentage(),
//                     builder: (context, snapshot) {
//                       final percentage = snapshot.data ?? 30.0;
//                       return ListTile(
//                         contentPadding: EdgeInsets.zero,
//                         title: const Text('Deduction Percentage'),
//                         subtitle: Text(
//                           '${percentage.toStringAsFixed(0)}%',
//                           style: const TextStyle(fontWeight: FontWeight.w500),
//                         ),
//                         leading: const Icon(Icons.percent),
//                       );
//                     },
//                   ),
//
// // 🔥 NEW: Database Size
//                   FutureBuilder<String>(
//                     future: _getDatabaseSize(),
//                     builder: (context, snapshot) {
//                       return ListTile(
//                         contentPadding: EdgeInsets.zero,
//                         title: const Text('Local Database'),
//                         subtitle: Text(
//                           snapshot.data ?? 'Calculating...',
//                           style: TextStyle(color: Colors.grey.shade600),
//                         ),
//                         leading: const Icon(Icons.storage),
//                       );
//                     },
//                   ),
//
// // 🔥 NEW: Error Logs Count (Developer only)
//                   if (authProvider.isDeveloper)
//                     FutureBuilder<int>(
//                       future: _getErrorLogsCount(),
//                       builder: (context, snapshot) {
//                         final count = snapshot.data ?? 0;
//                         return ListTile(
//                           contentPadding: EdgeInsets.zero,
//                           title: const Text('Error Logs'),
//                           subtitle: Text(
//                             '$count error${count == 1 ? '' : 's'} recorded',
//                             style: TextStyle(
//                               color: count > 0 ? Colors.red : Colors.green,
//                               fontWeight: FontWeight.w500,
//                             ),
//                           ),
//                           leading: Icon(
//                             Icons.error_outline,
//                             color: count > 0 ? Colors.red : Colors.green,
//                           ),
//                           trailing: const Icon(Icons.chevron_right),
//                           onTap: () => Navigator.pushNamed(context, '/error-logs'),
//                         );
//                       },
//                     ),
//                 ],
//               ),
//             ),
//
//             const SizedBox(height: 24),
//
//             // Logout Button
//             SizedBox(
//               width: double.infinity,
//               child: OutlinedButton.icon(
//                 onPressed: () => _confirmLogout(),
//                 icon: Icon(Icons.logout, color: Colors.red.shade400),
//                 label: Text(
//                   'Logout',
//                   style: TextStyle(color: Colors.red.shade400),
//                 ),
//                 style: OutlinedButton.styleFrom(
//                   padding: const EdgeInsets.symmetric(vertical: 16),
//                   side: BorderSide(color: Colors.red.shade200),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//               ),
//             ),
//
//             const SizedBox(height: 20),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildTextField({
//     required TextEditingController controller,
//     required String label,
//     required IconData icon,
//     bool enabled = true,
//     TextInputType? keyboardType,
//   }) {
//     return TextFormField(
//       controller: controller,
//       enabled: enabled,
//       decoration: InputDecoration(
//         labelText: label,
//         prefixIcon: Icon(icon),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//         ),
//         filled: true,
//         fillColor: enabled ? null : Colors.grey.shade100,
//       ),
//       keyboardType: keyboardType,
//       validator: (value) {
//         if (value == null || value.isEmpty) {
//           return 'This field is required';
//         }
//         return null;
//       },
//     );
//   }
//
//   String _getLanguageName(String code) {
//     switch (code) {
//       case 'en':
//         return 'English';
//       case 'sw':
//         return 'Swahili';
//       case 'fr':
//         return 'French';
//       default:
//         return code;
//     }
//   }
//
//   void _showLanguageDialog() {
//     final languageProvider = context.read<LanguageProvider>();
//
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Select Language'),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             RadioListTile<String>(
//               title: const Text('English'),
//               value: 'en',
//               groupValue: languageProvider.languageCode,
//               onChanged: (value) {
//                 if (value != null) {
//                   languageProvider.setLanguage(value);
//                   Navigator.pop(context);
//                 }
//               },
//             ),
//             RadioListTile<String>(
//               title: const Text('Swahili'),
//               value: 'sw',
//               groupValue: languageProvider.languageCode,
//               onChanged: (value) {
//                 if (value != null) {
//                   languageProvider.setLanguage(value);
//                   Navigator.pop(context);
//                 }
//               },
//             ),
//             RadioListTile<String>(
//               title: const Text('French'),
//               value: 'fr',
//               groupValue: languageProvider.languageCode,
//               onChanged: (value) {
//                 if (value != null) {
//                   languageProvider.setLanguage(value);
//                   Navigator.pop(context);
//                 }
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   void _confirmLogout() {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Logout'),
//         content: const Text('Are you sure you want to logout?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               Navigator.pop(context);
//               context.read<AuthProvider>().logout();
//               Navigator.pushReplacementNamed(context, '/login');
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.red,
//             ),
//             child: const Text('Logout'),
//           ),
//         ],
//       ),
//     );
//   }
// }

// lib/screens/master_data/user_profile_screen.dart
// Simplified - only user-related information

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/language_provider.dart';
import '../../widgets/common/animated_app_bar.dart';
import '../../config/app_config.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;

  bool _isEditing = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _initializeControllers();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _initializeControllers() {
    final user = context.read<AuthProvider>().currentUser;
    _firstNameController = TextEditingController(text: user?.firstName ?? '');
    _lastNameController = TextEditingController(text: user?.lastName ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await Future.delayed(const Duration(seconds: 1));
      setState(() => _isEditing = false);
      _showSnackBar('Profile updated successfully');
    } catch (e) {
      _showSnackBar('Failed to update profile: $e', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser;

    return Scaffold(
      appBar: AnimatedAppBar(
        title: 'Profile',
        actions: [
          if (!_isEditing)
            IconButton(icon: const Icon(Icons.edit), onPressed: () => setState(() => _isEditing = true)),
          if (_isEditing)
            IconButton(icon: const Icon(Icons.close), onPressed: () {
              setState(() => _isEditing = false);
              _initializeControllers();
            }),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Profile Avatar & Name
            Center(
              child: Column(
                children: [
                  Stack(
                    children: [
                      Container(
                        width: 100, height: 100,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [theme.colorScheme.primary, theme.colorScheme.secondary],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: theme.colorScheme.primary.withOpacity(0.3),
                              blurRadius: 20, offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            user?.firstName.isNotEmpty == true ? user!.firstName[0] : 'U',
                            style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${user?.firstName} ${user?.lastName}',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  Text(user?.role?.toUpperCase() ?? '', style: TextStyle(color: Colors.grey.shade600)),
                  Text(user?.email ?? '', style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Profile Form
            Form(
              key: _formKey,
              child: Column(
                children: [
                  _buildTextField(controller: _firstNameController, label: 'First Name', icon: Icons.person_outline, enabled: _isEditing),
                  const SizedBox(height: 16),
                  _buildTextField(controller: _lastNameController, label: 'Last Name', icon: Icons.person_outline, enabled: _isEditing),
                  const SizedBox(height: 16),
                  _buildTextField(controller: _emailController, label: 'Email', icon: Icons.email_outlined, enabled: false),
                  const SizedBox(height: 16),
                  _buildTextField(controller: _phoneController, label: 'Phone', icon: Icons.phone_outlined, enabled: _isEditing),

                  if (_isEditing) ...[
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _saveProfile,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: _isLoading
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Text('Save Changes', style: TextStyle(fontSize: 16)),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Logout Button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _confirmLogout(),
                icon: Icon(Icons.logout, color: Colors.red.shade400),
                label: Text('Logout', style: TextStyle(color: Colors.red.shade400)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: BorderSide(color: Colors.red.shade200),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool enabled = true,
  }) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: enabled ? null : Colors.grey.shade100,
      ),
      validator: (v) => v?.isEmpty == true ? 'Required' : null,
    );
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AuthProvider>().logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}