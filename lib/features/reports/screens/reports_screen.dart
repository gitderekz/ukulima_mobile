import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/services/storage_service.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/loading_overlay.dart';

class ReportsScreen extends StatefulWidget {
  @override
  _ReportsScreenState createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String selectedReportType = 'purchases';
  DateTime? startDate;
  DateTime? endDate;
  Map<String, dynamic> reportData = {};
  bool isLoading = false;
  Map<String, dynamic>? currentUser;

  final List<Map<String, String>> reportTypes = [
    {'value': 'purchases', 'label': 'Purchase Report'},
    {'value': 'loans', 'label': 'Loan Report'},
    {'value': 'rebales', 'label': 'Rebale Report'},
    {'value': 'transports', 'label': 'Transport Report'},
  ];

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = StorageService.instance.getUser();
    setState(() => currentUser = user);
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
    }
  }

  Future<void> _generateReport() async {
    if (startDate == null || endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select a date range')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final db = await DatabaseHelper.instance.database;
      final startDateStr = DateFormat('yyyy-MM-dd').format(startDate!);
      final endDateStr = DateFormat('yyyy-MM-dd').format(endDate!);

      Map<String, dynamic> data = {};

      switch (selectedReportType) {
        case 'purchases':
          final purchases = await db.rawQuery('''
            SELECT
              COUNT(*) as totalPurchases,
              SUM(totalMass) as totalMass,
              SUM(totalAmount) as totalAmount,
              SUM(amountPaid) as totalPaid,
              SUM(loanDeducted) as totalLoanDeducted
            FROM purchases
            WHERE purchaseDate BETWEEN ? AND ?
            AND buyerId = ?
          ''', [startDateStr, endDateStr, currentUser!['id']]);

          data = purchases.isNotEmpty ? purchases.first : {};
          break;

        case 'loans':
          final loans = await db.rawQuery('''
            SELECT
              COUNT(*) as totalLoans,
              SUM(totalAmount) as totalAmount,
              SUM(remainingDebt) as totalRemainingDebt
            FROM farmer_loans
            WHERE issuedDate BETWEEN ? AND ?
          ''', [startDateStr, endDateStr]);

          data = loans.isNotEmpty ? loans.first : {};
          break;

        case 'rebales':
          final rebales = await db.rawQuery('''
            SELECT
              COUNT(*) as totalRebales,
              SUM(totalMass) as totalMass,
              SUM(totalAmount) as totalAmount
            FROM rebales
            WHERE rebaleDate BETWEEN ? AND ?
            AND buyerId = ?
          ''', [startDateStr, endDateStr, currentUser!['id']]);

          data = rebales.isNotEmpty ? rebales.first : {};
          break;

        case 'transports':
          final transports = await db.rawQuery('''
            SELECT
              COUNT(*) as totalTransports,
              SUM(totalMass) as totalMass,
              SUM(totalAmount) as totalAmount
            FROM transports
            WHERE transportDate BETWEEN ? AND ?
            AND buyerId = ?
          ''', [startDateStr, endDateStr, currentUser!['id']]);

          data = transports.isNotEmpty ? transports.first : {};
          break;
      }

      setState(() {
        reportData = data;
        isLoading = false;
      });

    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error generating report: $e')),
      );
    }
  }

  void _exportReport() {
    // TODO: Implement PDF/Excel export
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Export functionality coming soon')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Reports'),
        actions: [
          if (reportData.isNotEmpty)
            IconButton(
              icon: Icon(Icons.download),
              onPressed: _exportReport,
              tooltip: 'Export Report',
            ),
        ],
      ),
      body: LoadingOverlay(
        isLoading: isLoading,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Report Type Selection
              Text(
                'Report Type',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: selectedReportType,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                items: reportTypes.map((type) {
                  return DropdownMenuItem(
                    value: type['value'],
                    child: Text(type['label']!),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedReportType = value!;
                    reportData = {};
                  });
                },
              ),
              SizedBox(height: 24),

              // Date Range Selection
              Text(
                'Date Range',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              InkWell(
                onTap: _selectDateRange,
                child: Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.calendar_today),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          startDate != null && endDate != null
                              ? '${DateFormat('MMM dd, yyyy').format(startDate!)} - ${DateFormat('MMM dd, yyyy').format(endDate!)}'
                              : 'Select date range',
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
              SizedBox(height: 24),

              // Generate Report Button
              AppButton(
                text: 'Generate Report',
                onPressed: _generateReport,
                icon: Icons.analytics,
                width: double.infinity,
              ),
              SizedBox(height: 24),

              // Report Results
              if (reportData.isNotEmpty) ...[
                Text(
                  'Report Results',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 16),

                AppCard(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: _buildReportContent(),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildReportContent() {
    switch (selectedReportType) {
      case 'purchases':
        return [
          _buildReportRow('Total Purchases', '${reportData['totalPurchases'] ?? 0}'),
          _buildReportRow('Total Mass', '${reportData['totalMass']?.toStringAsFixed(2) ?? '0.00'} kg'),
          _buildReportRow('Total Amount', '\$${(reportData['totalAmount'] as num?)?.toStringAsFixed(2) ?? '0.00'}'),
          _buildReportRow('Total Paid', '\$${(reportData['totalPaid'] as num?)?.toStringAsFixed(2) ?? '0.00'}'),
          _buildReportRow('Loan Deducted', '\$${(reportData['totalLoanDeducted'] as num?)?.toStringAsFixed(2) ?? '0.00'}'),
        ];

      case 'loans':
        return [
          _buildReportRow('Total Loans', '${reportData['totalLoans'] ?? 0}'),
          _buildReportRow('Total Amount', '\$${(reportData['totalAmount'] as num?)?.toStringAsFixed(2) ?? '0.00'}'),
          _buildReportRow('Remaining Debt', '\$${(reportData['totalRemainingDebt'] as num?)?.toStringAsFixed(2) ?? '0.00'}'),
        ];

      case 'rebales':
        return [
          _buildReportRow('Total Rebales', '${reportData['totalRebales'] ?? 0}'),
          _buildReportRow('Total Mass', '${reportData['totalMass']?.toStringAsFixed(2) ?? '0.00'} kg'),
          _buildReportRow('Total Amount', '\$${(reportData['totalAmount'] as num?)?.toStringAsFixed(2) ?? '0.00'}'),
        ];

      case 'transports':
        return [
          _buildReportRow('Total Transports', '${reportData['totalTransports'] ?? 0}'),
          _buildReportRow('Total Mass', '${reportData['totalMass']?.toStringAsFixed(2) ?? '0.00'} kg'),
          _buildReportRow('Total Amount', '\$${(reportData['totalAmount'] as num?)?.toStringAsFixed(2) ?? '0.00'}'),
        ];

      default:
        return [];
    }
  }

  Widget _buildReportRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 16),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
