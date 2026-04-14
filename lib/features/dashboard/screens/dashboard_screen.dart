import 'package:flutter/material.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/sync_service.dart';
import '../../../shared/widgets/stat_card.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../core/theme/app_colors.dart';
import '../../buying/screens/buying_screen.dart';
import '../../loan_assignment/screens/loan_assignment_screen.dart';
import '../../rebale/screens/rebale_screen.dart';
import '../../transport/screens/transport_screen.dart';
import '../../farmers/screens/farmers_screen.dart';
import '../../reports/screens/reports_screen.dart';
import '../../receipts/screens/receipts_screen.dart';
import '../../sync/screens/sync_screen.dart';
import '../../developer/screens/database_viewer_screen.dart';
import '../../developer/screens/error_logs_screen.dart';
import '../../../features/auth/screens/login_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic>? currentUser;
  Map<String, int> syncStats = {};
  bool isOnline = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final storageService = StorageService.instance;
    final syncService = SyncService();

    final userId = storageService.getUserId();
    final userName = storageService.getUserName();
    final userRole = storageService.getUserRole();

    final stats = await syncService.getSyncStats();
    final online = await syncService.hasInternet();

    setState(() {
      currentUser = {
        'id': userId,
        'name': userName,
        'role': userRole,
      };
      syncStats = stats;
      isOnline = online;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (currentUser == null) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final role = currentUser!['role'] as String?;

    return Scaffold(
      appBar: AppBar(
        title: Text('Ukulima ERP'),
        actions: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(
                  isOnline ? Icons.cloud_done : Icons.cloud_off,
                  color: isOnline ? Colors.green : Colors.orange,
                ),
                SizedBox(width: 8),
                Text(
                  isOnline ? 'Online' : 'Offline',
                  style: TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
      drawer: _buildDrawer(role ?? ''),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          physics: AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppCard(
                child: Row(
                  children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: AppColors.primary,
                child: Text(
                  '${currentUser!['name'].toString()[0]}',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome back,',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          Text(
                            currentUser!['name'] ?? 'User',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            (role ?? '').toUpperCase(),
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24),
              Text(
                'Pending Sync',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                children: [
                  StatCard(
                    title: 'Purchases',
                    value: '${syncStats['purchases'] ?? 0}',
                    icon: Icons.shopping_cart,
                    color: Colors.blue,
                  ),
                  StatCard(
                    title: 'Rebales',
                    value: '${syncStats['rebales'] ?? 0}',
                    icon: Icons.inventory_2,
                    color: Colors.purple,
                  ),
                  StatCard(
                    title: 'Transports',
                    value: '${syncStats['transports'] ?? 0}',
                    icon: Icons.local_shipping,
                    color: Colors.orange,
                  ),
                  StatCard(
                    title: 'Loans',
                    value: '${syncStats['loans'] ?? 0}',
                    icon: Icons.attach_money,
                    color: Colors.green,
                  ),
                ],
              ),
              SizedBox(height: 24),
              Text(
                'Quick Actions',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              SizedBox(height: 12),
              _buildQuickActions(role ?? ''),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer(String role) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.primary.withOpacity(0.7)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(Icons.agriculture, size: 48, color: Colors.white),
                SizedBox(height: 8),
                Text(
                  'Ukulima ERP',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Mobile Edition',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          ListTile(
            leading: Icon(Icons.dashboard),
            title: Text('Dashboard'),
            onTap: () => Navigator.pop(context),
          ),
          if (_canAccess(role, 'buying'))
            ListTile(
              leading: Icon(Icons.shopping_cart),
              title: Text('Buying'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const BuyingScreen()),
                );
              },
            ),
          if (_canAccess(role, 'loan_assignment'))
            ListTile(
              leading: Icon(Icons.attach_money),
              title: Text('Loan Assignment'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoanAssignmentScreen()),
                );
              },
            ),
          if (_canAccess(role, 'rebale'))
            ListTile(
              leading: Icon(Icons.inventory_2),
              title: Text('Rebale'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => RebaleScreen()),
                );
              },
            ),
          if (_canAccess(role, 'transport'))
            ListTile(
              leading: Icon(Icons.local_shipping),
              title: Text('Transport'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => TransportScreen()),
                );
              },
            ),
          ListTile(
            leading: Icon(Icons.people),
            title: Text('Farmers'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => FarmersScreen()),
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.receipt_long),
            title: Text('Receipts'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ReceiptsScreen()),
              );
            },
          ),
          if (_canAccess(role, 'reports'))
            ListTile(
              leading: Icon(Icons.bar_chart),
              title: Text('Reports'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ReportsScreen()),
                );
              },
            ),
          Divider(),
          ListTile(
            leading: Icon(Icons.sync),
            title: Text('Sync Data'),
            trailing: syncStats['total'] != null && syncStats['total']! > 0
                ? Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${syncStats['total']}',
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  )
                : null,
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SyncScreen()),
              );
            },
          ),
          if (role == 'developer') ...[
            Divider(),
            ListTile(
              leading: Icon(Icons.storage),
              title: Text('Database Viewer'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DatabaseViewerScreen()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.bug_report),
              title: Text('Error Logs'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ErrorLogsScreen()),
                );
              },
            ),
          ],
          Divider(),
          ListTile(
            leading: Icon(Icons.logout, color: Colors.red),
            title: Text('Logout', style: TextStyle(color: Colors.red)),
            onTap: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('Logout'),
                  content: Text('Are you sure you want to logout?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: Text('Logout', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );

              if (confirmed == true) {
                await StorageService.instance.clearAll();
                if (mounted) {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                }
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(String role) {
    final actions = <Map<String, dynamic>>[];

    if (_canAccess(role, 'buying')) {
      actions.add({
        'title': 'New Purchase',
        'icon': Icons.shopping_cart,
        'color': Colors.blue,
        'screen': const BuyingScreen(),
      });
    }

    if (_canAccess(role, 'loan_assignment')) {
      actions.add({
        'title': 'Assign Loan',
        'icon': Icons.attach_money,
        'color': Colors.green,
        'screen': const LoanAssignmentScreen(),
      });
    }

    if (_canAccess(role, 'rebale')) {
      actions.add({
        'title': 'New Rebale',
        'icon': Icons.inventory_2,
        'color': Colors.purple,
        'screen': RebaleScreen(),
      });
    }

    if (_canAccess(role, 'transport')) {
      actions.add({
        'title': 'New Transport',
        'icon': Icons.local_shipping,
        'color': Colors.orange,
        'screen': TransportScreen(),
      });
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.5,
      ),
      itemCount: actions.length,
      itemBuilder: (context, index) {
        final action = actions[index];
        return AppCard(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => action['screen']),
            );
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                action['icon'],
                size: 40,
                color: action['color'],
              ),
              SizedBox(height: 8),
              Text(
                action['title'],
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ],
          ),
        );
      },
    );
  }

  bool _canAccess(String role, String feature) {
    const permissions = {
      'admin': ['buying', 'loan_assignment', 'rebale', 'transport', 'reports'],
      'IT': ['buying', 'loan_assignment', 'rebale', 'transport', 'reports'],
      'buyer': ['buying', 'rebale', 'transport'],
      'clerk': ['buying', 'rebale', 'transport'],
      'officer': ['loan_assignment', 'reports'],
      'manager': ['reports'],
      'developer': ['buying', 'loan_assignment', 'rebale', 'transport', 'reports'],
    };

    return permissions[role]?.contains(feature) ?? false;
  }
}


