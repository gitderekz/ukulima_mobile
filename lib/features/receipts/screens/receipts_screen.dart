import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/services/storage_service.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/loading_overlay.dart';

class ReceiptsScreen extends StatefulWidget {
  @override
  _ReceiptsScreenState createState() => _ReceiptsScreenState();
}

class _ReceiptsScreenState extends State<ReceiptsScreen> {
  List<Map<String, dynamic>> receipts = [];
  List<Map<String, dynamic>> filteredReceipts = [];
  bool isLoading = false;
  Map<String, dynamic>? currentUser;

  String selectedType = 'all';
  DateTime? startDate;
  DateTime? endDate;
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, String>> receiptTypes = [
    {'value': 'all', 'label': 'All Receipts'},
    {'value': 'purchases', 'label': 'Purchase Receipts'},
    {'value': 'rebales', 'label': 'Rebale Receipts'},
    {'value': 'transports', 'label': 'Transport Receipts'},
  ];

  @override
  void initState() {
    super.initState();
    _loadUser();
    _searchController.addListener(_filterReceipts);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUser() async {
    final user = StorageService.instance.getUser();
    setState(() => currentUser = user);
    _loadReceipts();
  }

  Future<void> _loadReceipts() async {
    if (currentUser == null) return;

    setState(() => isLoading = true);

    try {
      final db = await DatabaseHelper.instance.database;
      List<Map<String, dynamic>> allReceipts = [];

      // Load purchase receipts
      if (selectedType == 'all' || selectedType == 'purchases') {
        final purchases = await db.query(
          'purchases',
          where: 'buyerId = ?',
          whereArgs: [currentUser!['id']],
          orderBy: 'createdAt DESC',
        );

        for (final purchase in purchases) {
          allReceipts.add({
            'id': purchase['id'],
            'type': 'purchase',
            'receiptNumber': purchase['receiptNumber'],
            'date': purchase['purchaseDate'],
            'totalMass': purchase['totalMass'],
            'totalAmount': purchase['totalAmount'],
            'amountPaid': purchase['amountPaid'],
            'loanDeducted': purchase['loanDeducted'],
            'farmerName': await _getFarmerName(db, purchase['farmerId']?.toString() ?? ''),
          });
        }
      }

      // Load rebale receipts
      if (selectedType == 'all' || selectedType == 'rebales') {
        final rebales = await db.query(
          'rebales',
          where: 'buyerId = ?',
          whereArgs: [currentUser!['id']],
          orderBy: 'createdAt DESC',
        );

        for (final rebale in rebales) {
          allReceipts.add({
            'id': rebale['id'],
            'type': 'rebale',
            'receiptNumber': rebale['rebaleTag'],
            'date': rebale['rebaleDate'],
            'totalMass': rebale['totalMass'],
            'totalAmount': rebale['totalAmount'],
            'farmerName': 'N/A',
          });
        }
      }

      // Load transport receipts
      if (selectedType == 'all' || selectedType == 'transports') {
        final transports = await db.query(
          'transports',
          where: 'buyerId = ?',
          whereArgs: [currentUser!['id']],
          orderBy: 'createdAt DESC',
        );

        for (final transport in transports) {
          allReceipts.add({
            'id': transport['id'],
            'type': 'transport',
            'receiptNumber': transport['receiptNumber'],
            'date': transport['transportDate'],
            'totalMass': transport['totalMass'],
            'totalAmount': transport['totalAmount'],
            'driverName': transport['driverName'],
            'truckPlate1': transport['truckPlate1'],
          });
        }
      }

      // Apply date filter
      if (startDate != null && endDate != null) {
        final startDateStr = DateFormat('yyyy-MM-dd').format(startDate!);
        final endDateStr = DateFormat('yyyy-MM-dd').format(endDate!);

        allReceipts = allReceipts.where((receipt) {
          final receiptDate = receipt['date'].toString().split('T')[0];
          return receiptDate.compareTo(startDateStr) >= 0 &&
                 receiptDate.compareTo(endDateStr) <= 0;
        }).toList();
      }

      // Sort by date descending
      allReceipts.sort((a, b) => b['date'].compareTo(a['date']));

      setState(() {
        receipts = allReceipts;
        filteredReceipts = allReceipts;
        isLoading = false;
      });

    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading receipts: $e')),
      );
    }
  }

  Future<String> _getFarmerName(Database db, String farmerId) async {
    final farmer = await db.query(
      'farmers',
      where: 'id = ?',
      whereArgs: [farmerId],
      limit: 1,
    );

    if (farmer.isNotEmpty) {
      return '${farmer.first['firstName']} ${farmer.first['lastName']}';
    }
    return 'Unknown Farmer';
  }

  void _filterReceipts() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      filteredReceipts = receipts.where((receipt) {
        final receiptNumber = receipt['receiptNumber'].toString().toLowerCase();
        final farmerName = (receipt['farmerName'] ?? '').toString().toLowerCase();
        final driverName = (receipt['driverName'] ?? '').toString().toLowerCase();

        return receiptNumber.contains(query) ||
               farmerName.contains(query) ||
               driverName.contains(query);
      }).toList();
    });
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: startDate != null && endDate != null
          ? DateTimeRange(start: startDate!, end: endDate!)
          : null,
    );

    if (picked != null) {
      setState(() {
        startDate = picked.start;
        endDate = picked.end;
      });
      _loadReceipts();
    }
  }

  void _clearFilters() {
    setState(() {
      selectedType = 'all';
      startDate = null;
      endDate = null;
      _searchController.clear();
    });
    _loadReceipts();
  }

  void _showReceiptDetails(Map<String, dynamic> receipt) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${receipt['type'].toString().toUpperCase()} RECEIPT'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: _buildReceiptDetails(receipt),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
          // TODO: Add print functionality
          // ElevatedButton.icon(
          //   onPressed: () => _printReceipt(receipt),
          //   icon: Icon(Icons.print),
          //   label: Text('Print'),
          // ),
        ],
      ),
    );
  }

  List<Widget> _buildReceiptDetails(Map<String, dynamic> receipt) {
    final type = receipt['type'];

    List<Widget> details = [
      Text('Receipt #: ${receipt['receiptNumber']}', style: TextStyle(fontWeight: FontWeight.bold)),
      Divider(),
      Text('Date: ${receipt['date'].toString().split('T')[0]}'),
      Text('Type: ${type.toString().toUpperCase()}'),
    ];

    switch (type) {
      case 'purchase':
        details.addAll([
          SizedBox(height: 8),
          Text('Farmer: ${receipt['farmerName']}'),
          Text('Total Mass: ${receipt['totalMass']} kg'),
          Text('Total Amount: \$${receipt['totalAmount']}'),
          Text('Amount Paid: \$${receipt['amountPaid']}'),
          if (receipt['loanDeducted'] > 0)
            Text('Loan Deducted: \$${receipt['loanDeducted']}', style: TextStyle(color: Colors.orange)),
        ]);
        break;

      case 'rebale':
        details.addAll([
          SizedBox(height: 8),
          Text('Total Mass: ${receipt['totalMass']} kg'),
          Text('Total Amount: \$${receipt['totalAmount']}'),
        ]);
        break;

      case 'transport':
        details.addAll([
          SizedBox(height: 8),
          Text('Driver: ${receipt['driverName']}'),
          Text('Truck Plate: ${receipt['truckPlate1']}'),
          Text('Total Mass: ${receipt['totalMass']} kg'),
          Text('Total Amount: \$${receipt['totalAmount']}'),
        ]);
        break;
    }

    return details;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Receipts'),
        actions: [
          IconButton(
            icon: Icon(Icons.filter_list),
            onPressed: _clearFilters,
            tooltip: 'Clear Filters',
          ),
        ],
      ),
      body: LoadingOverlay(
        isLoading: isLoading,
        child: Column(
          children: [
            // Filters
            Container(
              padding: EdgeInsets.all(16),
              color: Colors.grey[50],
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Type Filter
                  DropdownButtonFormField<String>(
                    value: selectedType,
                    decoration: InputDecoration(
                      labelText: 'Receipt Type',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    ),
                    items: receiptTypes.map((type) {
                      return DropdownMenuItem(
                        value: type['value'],
                        child: Text(type['label']!),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => selectedType = value!);
                      _loadReceipts();
                    },
                  ),
                  SizedBox(height: 12),

                  // Date Range
                  InkWell(
                    onTap: _selectDateRange,
                    child: Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.calendar_today, size: 20),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              startDate != null && endDate != null
                                  ? '${DateFormat('MMM dd').format(startDate!)} - ${DateFormat('MMM dd').format(endDate!)}'
                                  : 'Select date range (optional)',
                              style: TextStyle(
                                color: startDate != null ? Colors.black : Colors.grey,
                              ),
                            ),
                          ),
                          Icon(Icons.arrow_drop_down),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 12),

                  // Search
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search by receipt number, farmer, or driver...',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            // Receipts List
            Expanded(
              child: filteredReceipts.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.receipt_long, size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            _searchController.text.isEmpty && startDate == null
                                ? 'No receipts found'
                                : 'No receipts match your filters',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.all(16),
                      itemCount: filteredReceipts.length,
                      itemBuilder: (context, index) {
                        final receipt = filteredReceipts[index];
                        return AppCard(
                          onTap: () => _showReceiptDetails(receipt),
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      receipt['receiptNumber'],
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Container(
                                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: _getTypeColor(receipt['type']),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        receipt['type'].toString().toUpperCase(),
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Date: ${receipt['date'].toString().split('T')[0]}',
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                                if (receipt['farmerName'] != null)
                                  Text(
                                    'Farmer: ${receipt['farmerName']}',
                                    style: TextStyle(color: Colors.grey[600]),
                                  ),
                                if (receipt['driverName'] != null)
                                  Text(
                                    'Driver: ${receipt['driverName']}',
                                    style: TextStyle(color: Colors.grey[600]),
                                  ),
                                SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${receipt['totalMass']} kg',
                                      style: TextStyle(fontWeight: FontWeight.w500),
                                    ),
                                    Text(
                                      '\$${receipt['totalAmount']}',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'purchase':
        return Colors.green;
      case 'rebale':
        return Colors.blue;
      case 'transport':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}
