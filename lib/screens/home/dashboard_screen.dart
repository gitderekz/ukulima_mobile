// lib/screens/home/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ukulima_mobile_v1/models/user.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../providers/sync_provider.dart';
import '../../widgets/common/animated_app_bar.dart';
import '../../widgets/cards/stat_card.dart';
import '../../widgets/cards/sync_status_card.dart';
import '../../repositories/purchase_repository.dart';
import '../../repositories/farmer_repository.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  int _totalFarmers = 0;
  int _totalPurchases = 0;
  double _totalRevenue = 0;
  int _pendingSync = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
    _loadStats();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadStats() async {
    setState(() => _isLoading = true);

    try {
      final farmerRepo = FarmerRepository();
      final purchaseRepo = PurchaseRepository();

      final farmers = await farmerRepo.getFarmers();
      final purchases = await purchaseRepo.getPurchases();

      setState(() {
        _totalFarmers = farmers.length;
        _totalPurchases = purchases.length;
        _totalRevenue = purchases.fold(0, (sum, p) => sum + p.totalAmount);
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final authProvider = context.watch<AuthProvider>();
    final syncProvider = context.watch<SyncProvider>();

    return Scaffold(
      // appBar: AnimatedAppBar(
      //   title: l10n.dashboard,
      //   actions: [
      //     IconButton(
      //       icon: const Icon(Icons.sync),
      //       onPressed: () => Navigator.pushNamed(context, '/sync'),
      //     ),
      //     IconButton(
      //       icon: const Icon(Icons.notifications_outlined),
      //       onPressed: () {},
      //     ),
      //   ],
      // ),
      body: RefreshIndicator(
        onRefresh: _loadStats,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Card
              _buildWelcomeCard(theme, authProvider.currentUser),
              const SizedBox(height: 20),

              // Sync Status
              if (syncProvider.hasPendingSync)
                SyncStatusCard(
                  pendingCount: syncProvider.pendingCount,
                  onSync: () => Navigator.pushNamed(context, '/sync'),
                ),
              const SizedBox(height: 20),

              // Stats Grid
              _buildStatsGrid(theme),
              const SizedBox(height: 24),

              // Quick Actions
              _buildQuickActions(theme, l10n),
              const SizedBox(height: 24),

              // Recent Activity
              _buildRecentActivity(theme, l10n),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeCard(ThemeData theme, User? user) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary,
            theme.colorScheme.secondary,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome back,',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user?.firstName ?? 'User',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    user?.role.toUpperCase() ?? '',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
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
        ],
      ),
    );
  }

  Widget _buildStatsGrid(ThemeData theme) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.3,
      children: [
        StatCard(
          title: 'Total Farmers',
          value: _totalFarmers.toString(),
          icon: Icons.people_outline,
          color: Colors.blue,
          isLoading: _isLoading,
        ),
        StatCard(
          title: 'Total Purchases',
          value: _totalPurchases.toString(),
          icon: Icons.shopping_cart_outlined,
          color: Colors.green,
          isLoading: _isLoading,
        ),
        StatCard(
          title: 'Total Revenue',
          value: 'TZS ${(_totalRevenue / 1000000).toStringAsFixed(1)}M',
          icon: Icons.payments_outlined,
          color: Colors.purple,
          isLoading: _isLoading,
        ),
        StatCard(
          title: 'Pending Sync',
          value: _pendingSync.toString(),
          icon: Icons.sync_outlined,
          color: Colors.orange,
          isLoading: _isLoading,
        ),
      ],
    );
  }

  Widget _buildQuickActions(ThemeData theme, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                theme,
                icon: Icons.shopping_cart,
                label: l10n.buying,
                onTap: () => Navigator.pushNamed(context, '/buying'),
                color: Colors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionButton(
                theme,
                icon: Icons.account_balance_wallet,
                label: 'Loan',
                onTap: () => Navigator.pushNamed(context, '/loan-assignment'),
                color: Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionButton(
                theme,
                icon: Icons.inventory,
                label: l10n.rebale,
                onTap: () => Navigator.pushNamed(context, '/rebale'),
                color: Colors.purple,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionButton(
                theme,
                icon: Icons.local_shipping,
                label: l10n.transport,
                onTap: () => Navigator.pushNamed(context, '/transport'),
                color: Colors.indigo,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton(
      ThemeData theme, {
        required IconData icon,
        required String label,
        required VoidCallback onTap,
        required Color color,
      }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivity(ThemeData theme, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Activity',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, '/receipts'),
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: const Center(
            child: Text('No recent activity'),
          ),
        ),
      ],
    );
  }
}