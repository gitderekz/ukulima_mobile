// lib/screens/reports/receipts_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../models/purchase.dart';
import '../../models/rebale.dart';
import '../../models/transport.dart';
import '../../models/loan.dart';
import '../../repositories/purchase_repository.dart';
import '../../repositories/rebale_repository.dart';
import '../../repositories/transport_repository.dart';
import '../../repositories/loan_repository.dart';
import '../../widgets/common/animated_app_bar.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/cards/receipt_card.dart';

enum ReceiptFilter { all, buying, rebale, transport, loan }

class ReceiptsScreen extends StatefulWidget {
  const ReceiptsScreen({super.key});

  @override
  State<ReceiptsScreen> createState() => _ReceiptsScreenState();
}

class _ReceiptsScreenState extends State<ReceiptsScreen>
    with TickerProviderStateMixin {
  final PurchaseRepository _purchaseRepository = PurchaseRepository();
  final RebaleRepository _rebaleRepository = RebaleRepository();
  final TransportRepository _transportRepository = TransportRepository();
  final LoanRepository _loanRepository = LoanRepository();

  late AnimationController _animationController;
  late TabController _tabController;

  final TextEditingController _searchController = TextEditingController();

  List<ReceiptItem> _allReceipts = [];
  List<ReceiptItem> _filteredReceipts = [];
  ReceiptFilter _currentFilter = ReceiptFilter.all;
  DateTime _selectedDate = DateTime.now();

  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _tabController = TabController(length: 5, vsync: this);
    _tabController.addListener(_onTabChanged);
    _loadReceipts();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging) {
      setState(() {
        _currentFilter = ReceiptFilter.values[_tabController.index];
      });
      _filterReceipts();
    }
  }

  Future<void> _loadReceipts() async {
    setState(() => _isLoading = true);

    try {
      final allReceipts = <ReceiptItem>[];

      // Load purchases
      final purchases = await _purchaseRepository.getPurchases();
      for (final p in purchases) {
        if (_isSameDay(p.purchaseDate, _selectedDate)) {
          allReceipts.add(ReceiptItem(
            id: 'p-${p.id}',
            type: 'buying',
            receiptNumber: p.receiptNumber,
            date: p.purchaseDate,
            amount: p.totalAmount,
            farmerName: p.farmer?.fullName,
            data: p,
          ));
        }
      }

      // Load rebales
      final rebales = await _rebaleRepository.getRebales();
      for (final r in rebales) {
        if (_isSameDay(r.rebaleDate, _selectedDate)) {
          allReceipts.add(ReceiptItem(
            id: 'r-${r.id}',
            type: 'rebale',
            receiptNumber: r.receiptNumber,
            date: r.rebaleDate,
            amount: r.totalAmount,
            data: r,
          ));
        }
      }

      // Load transports
      final transports = await _transportRepository.getTransports();
      for (final t in transports) {
        if (_isSameDay(t.transportDate, _selectedDate)) {
          allReceipts.add(ReceiptItem(
            id: 't-${t.id}',
            type: 'transport',
            receiptNumber: t.receiptNumber,
            date: t.transportDate,
            amount: t.totalAmount,
            data: t,
          ));
        }
      }

      // Load farmer loans
      // This would need a getAllFarmerLoans method

      // Sort by date (newest first)
      allReceipts.sort((a, b) => b.date.compareTo(a.date));

      setState(() {
        _allReceipts = allReceipts;
      });

      _filterReceipts();
    } catch (e) {
      _showSnackBar('Failed to load receipts: $e', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  void _filterReceipts() {
    var filtered = _allReceipts;

    // Filter by type
    if (_currentFilter != ReceiptFilter.all) {
      filtered = filtered.where((r) => r.type == _currentFilter.name).toList();
    }

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((r) {
        return r.receiptNumber.toLowerCase().contains(_searchQuery) ||
            (r.farmerName?.toLowerCase().contains(_searchQuery) ?? false);
      }).toList();
    }

    setState(() => _filteredReceipts = filtered);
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

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
      await _loadReceipts();
    }
  }

  void _showReceiptDetails(ReceiptItem receipt) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ReceiptDetailsSheet(receipt: receipt),
    );
  }

  double get _totalAmount => _filteredReceipts.fold(0.0, (sum, r) => sum + r.amount);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AnimatedAppBar(
        title: l10n.receipts,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: _selectDate,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadReceipts,
          ),
        ],
        // bottom: TabBar(
        leading: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Buying'),
            Tab(text: 'Rebale'),
            Tab(text: 'Transport'),
            Tab(text: 'Loan'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Date Header
          Container(
            padding: const EdgeInsets.all(16),
            color: theme.colorScheme.primaryContainer.withOpacity(0.3),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatDate(_selectedDate),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Total: TZS ${_totalAmount.toStringAsFixed(0)}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),

          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by receipt number or farmer...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                    _filterReceipts();
                  },
                )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: theme.cardColor,
              ),
              onChanged: (value) {
                setState(() => _searchQuery = value);
                _filterReceipts();
              },
            ),
          ),

          // Receipts List
          Expanded(
            child: _isLoading
                ? const Center(child: LoadingIndicator())
                : _filteredReceipts.isEmpty
                ? EmptyState(
              icon: Icons.receipt_long,
              title: 'No receipts found',
              subtitle: _searchQuery.isNotEmpty
                  ? 'Try a different search term'
                  : 'Receipts will appear here',
            )
                : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filteredReceipts.length,
              itemBuilder: (context, index) {
                final receipt = _filteredReceipts[index];
                return ReceiptCard(
                  receiptNumber: receipt.receiptNumber,
                  type: receipt.type,
                  date: _formatTime(receipt.date),
                  amount: receipt.amount,
                  farmerName: receipt.farmerName,
                  onTap: () => _showReceiptDetails(receipt),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}

class ReceiptItem {
  final String id;
  final String type;
  final String receiptNumber;
  final DateTime date;
  final double amount;
  final String? farmerName;
  final dynamic data;

  ReceiptItem({
    required this.id,
    required this.type,
    required this.receiptNumber,
    required this.date,
    required this.amount,
    this.farmerName,
    this.data,
  });
}

class ReceiptDetailsSheet extends StatelessWidget {
  final ReceiptItem receipt;

  const ReceiptDetailsSheet({super.key, required this.receipt});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getTypeColor(receipt.type).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    receipt.type.toUpperCase(),
                    style: TextStyle(
                      color: _getTypeColor(receipt.type),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  receipt.receiptNumber,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _formatDateTime(receipt.date),
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),
          ),

          Expanded(
            child: _buildReceiptContent(context),
          ),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.cardColor,
              border: Border(top: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                    label: const Text('Close'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // Share/Print receipt
                    },
                    icon: const Icon(Icons.share),
                    label: const Text('Share'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptContent(BuildContext context) {
    switch (receipt.type) {
      case 'buying':
        return _buildBuyingReceipt(context);
      case 'rebale':
        return _buildRebaleReceipt(context);
      case 'transport':
        return _buildTransportReceipt(context);
      default:
        return const Center(child: Text('Receipt details not available'));
    }
  }

  Widget _buildBuyingReceipt(BuildContext context) {
    final purchase = receipt.data as Purchase;

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        _buildDetailRow('Farmer', purchase.farmer?.fullName ?? 'N/A'),
        _buildDetailRow('Farmer Code', purchase.farmer?.code ?? 'N/A'),
        _buildDetailRow('Total Mass', '${purchase.totalMass.toStringAsFixed(2)} kg'),
        const Divider(height: 24),
        _buildDetailRow('Total Amount', 'TZS ${purchase.totalAmount.toStringAsFixed(0)}'),
        if (purchase.loanDeducted > 0)
          _buildDetailRow('Loan Deducted', 'TZS ${purchase.loanDeducted.toStringAsFixed(0)}'),
        _buildDetailRow('Amount Paid', 'TZS ${purchase.amountPaid.toStringAsFixed(0)}', isHighlighted: true),
      ],
    );
  }

  Widget _buildRebaleReceipt(BuildContext context) {
    final rebale = receipt.data as Rebale;

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        _buildDetailRow('Rebale Tag', rebale.rebaleTag),
        _buildDetailRow('Total Mass', '${rebale.totalMass.toStringAsFixed(2)} kg'),
        _buildDetailRow('Price', 'TZS ${rebale.price.toStringAsFixed(2)}/kg'),
        const Divider(height: 24),
        _buildDetailRow('Total Amount', 'TZS ${rebale.totalAmount.toStringAsFixed(0)}', isHighlighted: true),
        _buildDetailRow('Status', rebale.status),
      ],
    );
  }

  Widget _buildTransportReceipt(BuildContext context) {
    final transport = receipt.data as Transport;

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        _buildDetailRow('Driver', transport.driverName),
        _buildDetailRow('Phone', transport.driverPhone),
        _buildDetailRow('Truck Plate', transport.truckPlate1),
        if (transport.truckPlate2 != null)
          _buildDetailRow('Trailer Plate', transport.truckPlate2!),
        const Divider(height: 24),
        _buildDetailRow('Total Mass', '${transport.totalMass.toStringAsFixed(2)} kg'),
        _buildDetailRow('Total Amount', 'TZS ${transport.totalAmount.toStringAsFixed(0)}', isHighlighted: true),
        _buildDetailRow('Status', transport.status),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isHighlighted = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600)),
          Text(
            value,
            style: TextStyle(
              fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w500,
              fontSize: isHighlighted ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'buying':
        return Colors.green;
      case 'rebale':
        return Colors.purple;
      case 'transport':
        return Colors.indigo;
      case 'loan':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _formatDateTime(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}