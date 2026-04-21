// lib/screens/reports/reports_screen.dart
import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/common/animated_app_bar.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/cards/stat_card.dart';
import '../../repositories/reports_repository.dart';

enum ReportType {
  buyingGeneral,
  buyingByFarmer,
  buyingByGrade,
  rebaleGeneral,
  rebaleByGrade,
  transportGeneral,
  transportByDriver,
  loanGeneral,
  loanByFarmer,
}

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  ReportType _selectedReport = ReportType.buyingGeneral;
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();

  List<Map<String, dynamic>> _reportData = [];
  Map<String, dynamic>? _summary;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _generateReport() async {
    setState(() => _isLoading = true);

    try {
      final repository = ReportsRepository();
      Map<String, dynamic> result;

      switch (_selectedReport) {
        case ReportType.buyingGeneral:
          result = await repository.getPurchaseReport(_startDate, _endDate);
          break;
        case ReportType.rebaleGeneral:
          result = await repository.getRebaleReport(_startDate, _endDate);
          break;
        case ReportType.transportGeneral:
          result = await repository.getTransportReport(_startDate, _endDate);
          break;
        case ReportType.loanGeneral:
          result = await repository.getLoanReport();
          break;
        default:
          result = {'data': [], 'summary': null};
      }

      setState(() {
        _reportData = result['data'] as List<Map<String, dynamic>>;
        _summary = result['summary'] as Map<String, dynamic>?;
      });
    } catch (e) {
      _showSnackBar('Failed to generate report: $e', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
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

  void _exportReport() {
    // Export functionality
    _showSnackBar('Export feature coming soon');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AnimatedAppBar(
        title: l10n.reports,
        actions: [
          if (_reportData.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.download),
              onPressed: _exportReport,
              tooltip: 'Export',
            ),
        ],
      ),
      body: Column(
        children: [
          // Report Configuration
          Container(
            padding: const EdgeInsets.all(16),
            color: theme.colorScheme.surfaceVariant,
            child: Column(
              children: [
                // Report Type Dropdown
                DropdownButtonFormField<ReportType>(
                  value: _selectedReport,
                  decoration: InputDecoration(
                    labelText: 'Report Type',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: theme.cardColor,
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: ReportType.buyingGeneral,
                      child: Text('Buying - General Report'),
                    ),
                    DropdownMenuItem(
                      value: ReportType.buyingByFarmer,
                      child: Text('Buying - By Farmer'),
                    ),
                    DropdownMenuItem(
                      value: ReportType.buyingByGrade,
                      child: Text('Buying - By Grade'),
                    ),
                    DropdownMenuItem(
                      value: ReportType.rebaleGeneral,
                      child: Text('Rebale - General Report'),
                    ),
                    DropdownMenuItem(
                      value: ReportType.rebaleByGrade,
                      child: Text('Rebale - By Grade'),
                    ),
                    DropdownMenuItem(
                      value: ReportType.transportGeneral,
                      child: Text('Transport - General Report'),
                    ),
                    DropdownMenuItem(
                      value: ReportType.transportByDriver,
                      child: Text('Transport - By Driver'),
                    ),
                    DropdownMenuItem(
                      value: ReportType.loanGeneral,
                      child: Text('Loan - General Report'),
                    ),
                    DropdownMenuItem(
                      value: ReportType.loanByFarmer,
                      child: Text('Loan - By Farmer'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() => _selectedReport = value!);
                  },
                ),

                const SizedBox(height: 12),

                // Date Range Selection
                InkWell(
                  onTap: _selectDateRange,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.calendar_today, size: 20),
                            const SizedBox(width: 12),
                            Text(
                              '${_formatDate(_startDate)} - ${_formatDate(_endDate)}',
                            ),
                          ],
                        ),
                        const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Generate Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _generateReport,
                    icon: const Icon(Icons.analytics),
                    label: const Text('Generate Report'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Report Results
          Expanded(
            child: _isLoading
                ? const Center(child: LoadingIndicator())
                : _reportData.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.assessment_outlined,
                    size: 64,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No report generated',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Select report type and date range, then click Generate',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
                : _buildReportView(theme),
          ),
        ],
      ),
    );
  }

  Widget _buildReportView(ThemeData theme) {
    return Column(
      children: [
        // Summary Cards
        if (_summary != null)
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    theme,
                    title: 'Total Records',
                    value: _summary!['total']?.toString() ?? '0',
                    icon: Icons.receipt_long,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSummaryCard(
                    theme,
                    title: 'Total Amount',
                    value: 'TZS ${(_summary!['totalAmount'] ?? 0).toString()}',
                    icon: Icons.payments,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ),

        // Data Table
        Expanded(
          child: _reportData.isEmpty
              ? const Center(child: Text('No data for selected period'))
              : SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SingleChildScrollView(
              child: DataTable(
                columnSpacing: 20,
                horizontalMargin: 16,
                headingRowColor: WidgetStateProperty.all(
                  theme.colorScheme.primaryContainer.withOpacity(0.3),
                ),
                columns: _reportData.first.keys
                    .map((key) => DataColumn(
                  label: Text(
                    key,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ))
                    .toList(),
                rows: _reportData.map((row) {
                  return DataRow(
                    cells: row.values.map((value) {
                      return DataCell(
                        Text(
                          value?.toString() ?? '-',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(
      ThemeData theme, {
        required String title,
        required String value,
        required IconData icon,
        required Color color,
      }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}