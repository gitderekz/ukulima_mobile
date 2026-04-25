// // lib/screens/home/main_navigation.dart
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../../providers/auth_provider.dart';
// import '../home/dashboard_screen.dart';
// import '../operations/buying_screen.dart';
// import '../operations/loan_assignment_screen.dart';
// import '../operations/rebale_screen.dart';
// import '../operations/transport_screen.dart';
// import '../reports/receipts_screen.dart';
// import '../sync/sync_screen.dart';
// import '../master_data/user_profile_screen.dart';
//
// class MainNavigation extends StatefulWidget {
//   const MainNavigation({super.key});
//
//   @override
//   State<MainNavigation> createState() => _MainNavigationState();
// }
//
// class _MainNavigationState extends State<MainNavigation> {
//   int _selectedIndex = 0;
//
//   late final List<Widget> _screens;
//
//   @override
//   void initState() {
//     super.initState();
//     _screens = [
//       const DashboardScreen(),
//       const BuyingScreen(),
//       const RebaleScreen(),
//       const TransportScreen(),
//       const ReceiptsScreen(),
//     ];
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final authProvider = context.watch<AuthProvider>();
//
//     return Scaffold(
//       body: _screens[_selectedIndex],
//       bottomNavigationBar: NavigationBar(
//         selectedIndex: _selectedIndex,
//         onDestinationSelected: (index) {
//           setState(() => _selectedIndex = index);
//         },
//         destinations: [
//           const NavigationDestination(
//             icon: Icon(Icons.dashboard_outlined),
//             selectedIcon: Icon(Icons.dashboard),
//             label: 'Home',
//           ),
//           const NavigationDestination(
//             icon: Icon(Icons.shopping_cart_outlined),
//             selectedIcon: Icon(Icons.shopping_cart),
//             label: 'Buying',
//           ),
//           const NavigationDestination(
//             icon: Icon(Icons.inventory_outlined),
//             selectedIcon: Icon(Icons.inventory),
//             label: 'Rebale',
//           ),
//           const NavigationDestination(
//             icon: Icon(Icons.local_shipping_outlined),
//             selectedIcon: Icon(Icons.local_shipping),
//             label: 'Transport',
//           ),
//           const NavigationDestination(
//             icon: Icon(Icons.receipt_outlined),
//             selectedIcon: Icon(Icons.receipt),
//             label: 'Receipts',
//           ),
//         ],
//       ),
//       drawer: NavigationDrawer(
//         onDestinationSelected: (index) {
//           Navigator.pop(context);
//           _handleDrawerNavigation(index, authProvider);
//         },
//         children: [
//           DrawerHeader(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 CircleAvatar(
//                   radius: 30,
//                   backgroundColor: Theme.of(context).colorScheme.primary,
//                   child: Text(
//                     authProvider.currentUser?.firstName[0] ?? 'U',
//                     style: const TextStyle(
//                       fontSize: 28,
//                       color: Colors.white,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 12),
//                 Text(
//                   '${authProvider.currentUser?.firstName} ${authProvider.currentUser?.lastName}',
//                   style: const TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 Text(
//                   authProvider.currentUser?.role ?? '',
//                   style: TextStyle(
//                     color: Colors.grey.shade600,
//                     fontSize: 14,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const NavigationDrawerDestination(
//             icon: Icon(Icons.sync_outlined),
//             label: Text('Sync Center'),
//           ),
//           const NavigationDrawerDestination(
//             icon: Icon(Icons.people_outline),
//             label: Text('Farmers'),
//           ),
//           const NavigationDrawerDestination(
//             icon: Icon(Icons.account_balance_outlined),
//             label: Text('Farmer Loans'),
//           ),
//           const NavigationDrawerDestination(
//             icon: Icon(Icons.assessment_outlined),
//             label: Text('Reports'),
//           ),
//           const Divider(),
//           const NavigationDrawerDestination(
//             icon: Icon(Icons.person_outline),
//             label: Text('Profile'),
//           ),
//           const NavigationDrawerDestination(
//             icon: Icon(Icons.settings_outlined),
//             label: Text('Settings'),
//           ),
//           if (authProvider.isDeveloper)
//             const NavigationDrawerDestination(
//               icon: Icon(Icons.storage_outlined),
//               label: Text('Database Manager'),
//             ),
//           const Divider(),
//           NavigationDrawerDestination(
//             icon: Icon(Icons.logout, color: Colors.red.shade400),
//             label: Text(
//               'Logout',
//               style: TextStyle(color: Colors.red.shade400),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _handleDrawerNavigation(int index, AuthProvider authProvider) {
//     switch (index) {
//       case 0:
//         Navigator.pushNamed(context, '/sync');
//         break;
//       case 1:
//         Navigator.pushNamed(context, '/farmers');
//         break;
//       case 2:
//         Navigator.pushNamed(context, '/farmer-loans');
//         break;
//       case 3:
//         Navigator.pushNamed(context, '/reports');
//         break;
//       case 4:
//         Navigator.pushNamed(context, '/profile');
//         break;
//       case 5:
//         Navigator.pushNamed(context, '/settings');
//         break;
//       case 6:
//         if (authProvider.isDeveloper) {
//           Navigator.pushNamed(context, '/database-manager');
//         }
//         break;
//       case 7:
//         authProvider.logout();
//         Navigator.pushReplacementNamed(context, '/login');
//         break;
//     }
//   }
// }
// lib/screens/home/main_navigation.dart
// Replace the entire file with this complete implementation

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ukulima_mobile_v1/l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../providers/sync_provider.dart';
import '../../providers/theme_provider.dart';
import '../home/dashboard_screen.dart';
import '../operations/buying_screen.dart';
import '../operations/loan_assignment_screen.dart';
import '../operations/rebale_screen.dart';
import '../operations/transport_screen.dart';
import '../reports/receipts_screen.dart';
import '../reports/reports_screen.dart';
import '../sync/sync_screen.dart';
import '../master_data/farmers_screen.dart';
import '../master_data/farmer_loans_screen.dart';
import '../master_data/user_profile_screen.dart';
import '../developer/database_manager_screen.dart';
import '../../config/app_config.dart';
import '../../widgets/common/badge.dart' as CustomBadge;

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      const DashboardScreen(),
      const BuyingScreen(),
      const RebaleScreen(),
      const TransportScreen(),
      const ReceiptsScreen(),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _navigateTo(String route) {
    Navigator.pop(context); // Close drawer
    Navigator.pushNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final authProvider = context.watch<AuthProvider>();
    final syncProvider = context.watch<SyncProvider>();
    final user = authProvider.currentUser;

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: Text(_getTitle(_selectedIndex, l10n)),
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        actions: [
          // Sync status indicator
          if (syncProvider.hasPendingSync)
            IconButton(
              icon: CustomBadge.Badge(
                // label: Text('${syncProvider.pendingCount}'),
                label: '${syncProvider.pendingCount}',
                child: const Icon(Icons.sync_outlined),
              ),
              onPressed: () => _navigateTo('/sync'),
              tooltip: '${syncProvider.pendingCount} items pending sync',
            )
          else
            IconButton(
              icon: const Icon(Icons.sync_outlined),
              onPressed: () => _navigateTo('/sync'),
              tooltip: 'Sync',
            ),

          // Notifications
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),

          // User avatar
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => _navigateTo('/profile'),
              child: CircleAvatar(
                radius: 16,
                backgroundColor: theme.colorScheme.primary,
                child: Text(
                  user?.firstName[0] ?? 'U',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      drawer: _buildDrawer(context, authProvider, syncProvider),
      body: _screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onItemTapped,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.dashboard_outlined),
            selectedIcon: const Icon(Icons.dashboard),
            label: l10n.dashboard,
          ),
          NavigationDestination(
            icon: const Icon(Icons.shopping_cart_outlined),
            selectedIcon: const Icon(Icons.shopping_cart),
            label: l10n.buying,
          ),
          NavigationDestination(
            icon: const Icon(Icons.inventory_outlined),
            selectedIcon: const Icon(Icons.inventory),
            label: l10n.rebale,
          ),
          NavigationDestination(
            icon: const Icon(Icons.local_shipping_outlined),
            selectedIcon: const Icon(Icons.local_shipping),
            label: l10n.transport,
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long),
            label: l10n.receipts,
          ),
        ],
      ),
    );
  }

  String _getTitle(int index, AppLocalizations l10n) {
    switch (index) {
      case 0:
        return l10n.dashboard;
      case 1:
        return l10n.buying;
      case 2:
        return l10n.rebale;
      case 3:
        return l10n.transport;
      case 4:
        return l10n.receipts;
      default:
        return AppConfig.appName;
    }
  }

  Widget _buildDrawer(BuildContext context, AuthProvider authProvider, SyncProvider syncProvider) {
    final theme = Theme.of(context);
    final user = authProvider.currentUser;

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            // User Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.primary,
                    theme.colorScheme.secondary,
                  ],
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: Colors.white.withOpacity(0.2),
                        child: Text(
                          user?.firstName[0] ?? 'U',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${user?.firstName} ${user?.lastName}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        user?.role.toUpperCase() ?? '',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: authProvider.isOfflineMode
                              ? Colors.orange.shade700
                              : Colors.green.shade700,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              authProvider.isOfflineMode
                                  ? Icons.wifi_off
                                  : Icons.wifi,
                              size: 14,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              authProvider.isOfflineMode ? 'Offline' : 'Online',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Sync Status Banner
            if (syncProvider.hasPendingSync)
              Container(
                padding: const EdgeInsets.all(12),
                color: Colors.orange.shade100,
                child: Row(
                  children: [
                    Icon(Icons.sync, color: Colors.orange.shade700, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${syncProvider.pendingCount} items pending sync',
                        style: TextStyle(
                          color: Colors.orange.shade700,
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Navigation Items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _buildDrawerItem(
                    icon: Icons.sync_outlined,
                    title: 'Sync Center',
                    onTap: () => _navigateTo('/sync'),
                  ),
                  _buildDrawerItem(
                    icon: Icons.account_balance_outlined,
                    title: 'Loan Assignment',
                    onTap: () => _navigateTo('/loan-assignment'),
                  ),
                  const Divider(),
                  _buildDrawerItem(
                    icon: Icons.people_outline,
                    title: 'Farmers',
                    onTap: () => _navigateTo('/farmers'),
                  ),
                  _buildDrawerItem(
                    icon: Icons.account_balance_wallet_outlined,
                    title: 'Farmer Loans',
                    onTap: () => _navigateTo('/farmer-loans'),
                  ),
                  const Divider(),
                  _buildDrawerItem(
                    icon: Icons.assessment_outlined,
                    title: 'Reports',
                    onTap: () => _navigateTo('/reports'),
                  ),
                  const Divider(),
                  _buildDrawerItem(
                    icon: Icons.person_outline,
                    title: 'Profile',
                    onTap: () => _navigateTo('/profile'),
                  ),
                  _buildDrawerItem(
                    icon: Icons.settings_outlined,
                    title: 'Settings',
                    onTap: () => _navigateTo('/settings'),
                  ),

                  // Developer-only items
                  if (authProvider.isDeveloper) ...[
                    const Divider(),
                    _buildDrawerItem(
                      icon: Icons.storage_outlined,
                      title: 'Database Manager',
                      onTap: () => _navigateTo('/database-manager'),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.red.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'DEV',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.red.shade700,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    // const Divider(),
                    _buildDrawerItem(
                      icon: Icons.error_outline,
                      title: 'Error Logs',
                      onTap: () => _navigateTo('/error-logs'),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.red.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'DEV',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.red.shade700,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],

                  const Divider(),

                  // Logout
                  _buildDrawerItem(
                    icon: Icons.logout,
                    title: 'Logout',
                    iconColor: Colors.red,
                    textColor: Colors.red,
                    onTap: () => _confirmLogout(),
                  ),

                  const SizedBox(height: 16),

                  // App Version
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'v${AppConfig.version}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? iconColor,
    Color? textColor,
    Widget? trailing,
  }) {
    final theme = Theme.of(context);

    return ListTile(
      leading: Icon(
        icon,
        color: iconColor ?? theme.colorScheme.primary,
        size: 22,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: trailing,
      onTap: onTap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AuthProvider>().logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}