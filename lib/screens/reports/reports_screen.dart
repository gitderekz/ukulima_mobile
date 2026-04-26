// // // lib/screens/reports/reports_screen.dart
// // import 'package:flutter/material.dart';
// // import '../../l10n/app_localizations.dart';
// // import '../../widgets/common/animated_app_bar.dart';
// // import '../../widgets/common/loading_indicator.dart';
// // import '../../widgets/cards/stat_card.dart';
// // import '../../repositories/reports_repository.dart';
// //
// // enum ReportType {
// //   buyingGeneral,
// //   buyingByFarmer,
// //   buyingByGrade,
// //   rebaleGeneral,
// //   rebaleByGrade,
// //   transportGeneral,
// //   transportByDriver,
// //   loanGeneral,
// //   loanByFarmer,
// // }
// //
// // class ReportsScreen extends StatefulWidget {
// //   const ReportsScreen({super.key});
// //
// //   @override
// //   State<ReportsScreen> createState() => _ReportsScreenState();
// // }
// //
// // class _ReportsScreenState extends State<ReportsScreen>
// //     with SingleTickerProviderStateMixin {
// //   late AnimationController _animationController;
// //
// //   ReportType _selectedReport = ReportType.buyingGeneral;
// //   DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
// //   DateTime _endDate = DateTime.now();
// //
// //   List<Map<String, dynamic>> _reportData = [];
// //   Map<String, dynamic>? _summary;
// //   bool _isLoading = false;
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     _animationController = AnimationController(
// //       vsync: this,
// //       duration: const Duration(milliseconds: 600),
// //     )..forward();
// //   }
// //
// //   @override
// //   void dispose() {
// //     _animationController.dispose();
// //     super.dispose();
// //   }
// //
// //   Future<void> _generateReport() async {
// //     setState(() => _isLoading = true);
// //
// //     try {
// //       final repository = ReportsRepository();
// //       Map<String, dynamic> result;
// //
// //       switch (_selectedReport) {
// //         case ReportType.buyingGeneral:
// //           result = await repository.getPurchaseReport(_startDate, _endDate);
// //           break;
// //         case ReportType.rebaleGeneral:
// //           result = await repository.getRebaleReport(_startDate, _endDate);
// //           break;
// //         case ReportType.transportGeneral:
// //           result = await repository.getTransportReport(_startDate, _endDate);
// //           break;
// //         case ReportType.loanGeneral:
// //           result = await repository.getLoanReport();
// //           break;
// //         default:
// //           result = {'data': [], 'summary': null};
// //       }
// //
// //       setState(() {
// //         _reportData = result['data'] as List<Map<String, dynamic>>;
// //         _summary = result['summary'] as Map<String, dynamic>?;
// //       });
// //     } catch (e) {
// //       _showSnackBar('Failed to generate report: $e', isError: true);
// //     } finally {
// //       setState(() => _isLoading = false);
// //     }
// //   }
// //
// //   Future<void> _selectDateRange() async {
// //     final picked = await showDateRangePicker(
// //       context: context,
// //       firstDate: DateTime(2020),
// //       lastDate: DateTime.now(),
// //       initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
// //     );
// //
// //     if (picked != null) {
// //       setState(() {
// //         _startDate = picked.start;
// //         _endDate = picked.end;
// //       });
// //     }
// //   }
// //
// //   void _showSnackBar(String message, {bool isError = false}) {
// //     ScaffoldMessenger.of(context).showSnackBar(
// //       SnackBar(
// //         content: Text(message),
// //         backgroundColor: isError ? Colors.red : Colors.green,
// //         behavior: SnackBarBehavior.floating,
// //         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
// //       ),
// //     );
// //   }
// //
// //   void _exportReport() {
// //     // Export functionality
// //     _showSnackBar('Export feature coming soon');
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     final theme = Theme.of(context);
// //     final l10n = AppLocalizations.of(context)!;
// //
// //     return Scaffold(
// //       appBar: AnimatedAppBar(
// //         title: l10n.reports,
// //         actions: [
// //           if (_reportData.isNotEmpty)
// //             IconButton(
// //               icon: const Icon(Icons.download),
// //               onPressed: _exportReport,
// //               tooltip: 'Export',
// //             ),
// //         ],
// //       ),
// //       body: Column(
// //         children: [
// //           // Report Configuration
// //           Container(
// //             padding: const EdgeInsets.all(16),
// //             color: theme.colorScheme.surfaceVariant,
// //             child: Column(
// //               children: [
// //                 // Report Type Dropdown
// //                 DropdownButtonFormField<ReportType>(
// //                   value: _selectedReport,
// //                   decoration: InputDecoration(
// //                     labelText: 'Report Type',
// //                     border: OutlineInputBorder(
// //                       borderRadius: BorderRadius.circular(12),
// //                     ),
// //                     filled: true,
// //                     fillColor: theme.cardColor,
// //                   ),
// //                   items: const [
// //                     DropdownMenuItem(
// //                       value: ReportType.buyingGeneral,
// //                       child: Text('Buying - General Report'),
// //                     ),
// //                     DropdownMenuItem(
// //                       value: ReportType.buyingByFarmer,
// //                       child: Text('Buying - By Farmer'),
// //                     ),
// //                     DropdownMenuItem(
// //                       value: ReportType.buyingByGrade,
// //                       child: Text('Buying - By Grade'),
// //                     ),
// //                     DropdownMenuItem(
// //                       value: ReportType.rebaleGeneral,
// //                       child: Text('Rebale - General Report'),
// //                     ),
// //                     DropdownMenuItem(
// //                       value: ReportType.rebaleByGrade,
// //                       child: Text('Rebale - By Grade'),
// //                     ),
// //                     DropdownMenuItem(
// //                       value: ReportType.transportGeneral,
// //                       child: Text('Transport - General Report'),
// //                     ),
// //                     DropdownMenuItem(
// //                       value: ReportType.transportByDriver,
// //                       child: Text('Transport - By Driver'),
// //                     ),
// //                     DropdownMenuItem(
// //                       value: ReportType.loanGeneral,
// //                       child: Text('Loan - General Report'),
// //                     ),
// //                     DropdownMenuItem(
// //                       value: ReportType.loanByFarmer,
// //                       child: Text('Loan - By Farmer'),
// //                     ),
// //                   ],
// //                   onChanged: (value) {
// //                     setState(() => _selectedReport = value!);
// //                   },
// //                 ),
// //
// //                 const SizedBox(height: 12),
// //
// //                 // Date Range Selection
// //                 InkWell(
// //                   onTap: _selectDateRange,
// //                   borderRadius: BorderRadius.circular(12),
// //                   child: Container(
// //                     padding: const EdgeInsets.all(12),
// //                     decoration: BoxDecoration(
// //                       color: theme.cardColor,
// //                       borderRadius: BorderRadius.circular(12),
// //                       border: Border.all(color: Colors.grey.shade300),
// //                     ),
// //                     child: Row(
// //                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                       children: [
// //                         Row(
// //                           children: [
// //                             const Icon(Icons.calendar_today, size: 20),
// //                             const SizedBox(width: 12),
// //                             Text(
// //                               '${_formatDate(_startDate)} - ${_formatDate(_endDate)}',
// //                             ),
// //                           ],
// //                         ),
// //                         const Icon(Icons.arrow_drop_down),
// //                       ],
// //                     ),
// //                   ),
// //                 ),
// //
// //                 const SizedBox(height: 16),
// //
// //                 // Generate Button
// //                 SizedBox(
// //                   width: double.infinity,
// //                   child: ElevatedButton.icon(
// //                     onPressed: _isLoading ? null : _generateReport,
// //                     icon: const Icon(Icons.analytics),
// //                     label: const Text('Generate Report'),
// //                     style: ElevatedButton.styleFrom(
// //                       padding: const EdgeInsets.symmetric(vertical: 14),
// //                     ),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //
// //           // Report Results
// //           Expanded(
// //             child: _isLoading
// //                 ? const Center(child: LoadingIndicator())
// //                 : _reportData.isEmpty
// //                 ? Center(
// //               child: Column(
// //                 mainAxisAlignment: MainAxisAlignment.center,
// //                 children: [
// //                   Icon(
// //                     Icons.assessment_outlined,
// //                     size: 64,
// //                     color: Colors.grey.shade400,
// //                   ),
// //                   const SizedBox(height: 16),
// //                   Text(
// //                     'No report generated',
// //                     style: TextStyle(
// //                       fontSize: 16,
// //                       color: Colors.grey.shade600,
// //                     ),
// //                   ),
// //                   const SizedBox(height: 8),
// //                   Text(
// //                     'Select report type and date range, then click Generate',
// //                     style: TextStyle(
// //                       fontSize: 13,
// //                       color: Colors.grey.shade500,
// //                     ),
// //                     textAlign: TextAlign.center,
// //                   ),
// //                 ],
// //               ),
// //             )
// //                 : _buildReportView(theme),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Widget _buildReportView(ThemeData theme) {
// //     return Column(
// //       children: [
// //         // Summary Cards
// //         if (_summary != null)
// //           Container(
// //             padding: const EdgeInsets.all(16),
// //             child: Row(
// //               children: [
// //                 Expanded(
// //                   child: _buildSummaryCard(
// //                     theme,
// //                     title: 'Total Records',
// //                     value: _summary!['total']?.toString() ?? '0',
// //                     icon: Icons.receipt_long,
// //                     color: Colors.blue,
// //                   ),
// //                 ),
// //                 const SizedBox(width: 12),
// //                 Expanded(
// //                   child: _buildSummaryCard(
// //                     theme,
// //                     title: 'Total Amount',
// //                     value: 'TZS ${(_summary!['totalAmount'] ?? 0).toString()}',
// //                     icon: Icons.payments,
// //                     color: Colors.green,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //
// //         // Data Table
// //         Expanded(
// //           child: _reportData.isEmpty
// //               ? const Center(child: Text('No data for selected period'))
// //               : SingleChildScrollView(
// //             scrollDirection: Axis.horizontal,
// //             child: SingleChildScrollView(
// //               child: DataTable(
// //                 columnSpacing: 20,
// //                 horizontalMargin: 16,
// //                 headingRowColor: WidgetStateProperty.all(
// //                   theme.colorScheme.primaryContainer.withOpacity(0.3),
// //                 ),
// //                 columns: _reportData.first.keys
// //                     .map((key) => DataColumn(
// //                   label: Text(
// //                     key,
// //                     style: const TextStyle(fontWeight: FontWeight.bold),
// //                   ),
// //                 ))
// //                     .toList(),
// //                 rows: _reportData.map((row) {
// //                   return DataRow(
// //                     cells: row.values.map((value) {
// //                       return DataCell(
// //                         Text(
// //                           value?.toString() ?? '-',
// //                           maxLines: 1,
// //                           overflow: TextOverflow.ellipsis,
// //                         ),
// //                       );
// //                     }).toList(),
// //                   );
// //                 }).toList(),
// //               ),
// //             ),
// //           ),
// //         ),
// //       ],
// //     );
// //   }
// //
// //   Widget _buildSummaryCard(
// //       ThemeData theme, {
// //         required String title,
// //         required String value,
// //         required IconData icon,
// //         required Color color,
// //       }) {
// //     return Container(
// //       padding: const EdgeInsets.all(16),
// //       decoration: BoxDecoration(
// //         color: theme.cardColor,
// //         borderRadius: BorderRadius.circular(12),
// //         border: Border.all(color: Colors.grey.shade200),
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Row(
// //             children: [
// //               Icon(icon, size: 20, color: color),
// //               const SizedBox(width: 8),
// //               Expanded(
// //                 child: Text(
// //                   title,
// //                   style: TextStyle(
// //                     fontSize: 12,
// //                     color: Colors.grey.shade600,
// //                   ),
// //                 ),
// //               ),
// //             ],
// //           ),
// //           const SizedBox(height: 8),
// //           Text(
// //             value,
// //             style: TextStyle(
// //               fontSize: 18,
// //               fontWeight: FontWeight.bold,
// //               color: color,
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   String _formatDate(DateTime date) {
// //     return '${date.day}/${date.month}/${date.year}';
// //   }
// // }
// // lib/screens/reports/reports_screen.dart
// // Complete with PDF, Excel, CSV export and additional report types
//
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:printing/printing.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pw;
// import 'package:share_plus/share_plus.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:excel/excel.dart' hide Border;
// import 'dart:convert';
// import '../../l10n/app_localizations.dart';
// import '../../widgets/common/animated_app_bar.dart';
// import '../../widgets/common/loading_indicator.dart';
// import '../../widgets/cards/stat_card.dart';
// import '../../repositories/reports_repository.dart';
//
// enum ReportType {
//   buyingGeneral,
//   buyingByFarmer,
//   buyingByGrade,
//   balesGeneral,
//   balesByGrade,
//   rebaleGeneral,
//   rebaleByGrade,
//   rebaleBales,
//   transportGeneral,
//   transportByDriver,
//   transportRebales,
//   loanGeneral,
//   loanByFarmer,
// }
//
// enum ExportFormat { pdf, excel, csv }
//
// class ReportsScreen extends StatefulWidget {
//   const ReportsScreen({super.key});
//
//   @override
//   State<ReportsScreen> createState() => _ReportsScreenState();
// }
//
// class _ReportsScreenState extends State<ReportsScreen>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _animationController;
//
//   ReportType _selectedReport = ReportType.buyingGeneral;
//   DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
//   DateTime _endDate = DateTime.now();
//   ExportFormat _exportFormat = ExportFormat.pdf;
//
//   List<Map<String, dynamic>> _reportData = [];
//   Map<String, dynamic>? _summary;
//   bool _isLoading = false;
//   bool _isExporting = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _animationController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 600),
//     )..forward();
//   }
//
//   @override
//   void dispose() {
//     _animationController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _generateReport() async {
//     setState(() => _isLoading = true);
//
//     try {
//       final repository = ReportsRepository();
//       Map<String, dynamic> result;
//
//       switch (_selectedReport) {
//         case ReportType.buyingGeneral:
//           result = await repository.getPurchaseReport(_startDate, _endDate);
//           break;
//         case ReportType.buyingByFarmer:
//           result = await repository.getPurchaseByFarmerReport(_startDate, _endDate);
//           break;
//         case ReportType.buyingByGrade:
//           result = await repository.getPurchaseByGradeReport(_startDate, _endDate);
//           break;
//         case ReportType.balesGeneral:
//           result = await repository.getBalesReport(_startDate, _endDate);
//           break;
//         case ReportType.balesByGrade:
//           result = await repository.getBalesByGradeReport(_startDate, _endDate);
//           break;
//         case ReportType.rebaleGeneral:
//           result = await repository.getRebaleReport(_startDate, _endDate);
//           break;
//         case ReportType.rebaleByGrade:
//           result = await repository.getRebaleByGradeReport(_startDate, _endDate);
//           break;
//         case ReportType.rebaleBales:
//           result = await repository.getRebaleBalesReport(_startDate, _endDate);
//           break;
//         case ReportType.transportGeneral:
//           result = await repository.getTransportReport(_startDate, _endDate);
//           break;
//         case ReportType.transportByDriver:
//           result = await repository.getTransportByDriverReport(_startDate, _endDate);
//           break;
//         case ReportType.transportRebales:
//           result = await repository.getTransportRebalesReport(_startDate, _endDate);
//           break;
//         case ReportType.loanGeneral:
//           result = await repository.getLoanReport();
//           break;
//         case ReportType.loanByFarmer:
//           result = await repository.getLoanByFarmerReport();
//           break;
//       }
//
//       setState(() {
//         _reportData = result['data'] as List<Map<String, dynamic>>;
//         _summary = result['summary'] as Map<String, dynamic>?;
//       });
//     } catch (e) {
//       _showSnackBar('Failed to generate report: $e', isError: true);
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }
//
//   Future<void> _exportReport() async {
//     if (_reportData.isEmpty) {
//       _showSnackBar('No data to export', isError: true);
//       return;
//     }
//
//     setState(() => _isExporting = true);
//
//     try {
//       switch (_exportFormat) {
//         case ExportFormat.pdf:
//           await _exportToPdf();
//           break;
//         case ExportFormat.excel:
//           await _exportToExcel();
//           break;
//         case ExportFormat.csv:
//           await _exportToCsv();
//           break;
//       }
//       _showSnackBar('Report exported successfully');
//     } catch (e) {
//       _showSnackBar('Export failed: $e', isError: true);
//     } finally {
//       setState(() => _isExporting = false);
//     }
//   }
//
//   // Future<void> _exportToPdf() async {
//   //   final pdf = pw.Document();
//   //
//   //   pdf.addPage(
//   //     pw.MultiPage(
//   //       pageFormat: PdfPageFormat.a4.landscape,
//   //       build: (pw.Context context) {
//   //         return [
//   //           pw.Header(
//   //             level: 0,
//   //             child: pw.Column(
//   //               children: [
//   //                 pw.Text('UKULIMA ERP - ${_getReportTitle()}',
//   //                     style: pw.TextStyle(
//   //                         fontSize: 18, fontWeight: pw.FontWeight.bold)),
//   //                 pw.SizedBox(height: 4),
//   //                 pw.Text(
//   //                     'Period: ${_formatDate(_startDate)} - ${_formatDate(_endDate)}'),
//   //                 pw.SizedBox(height: 20),
//   //               ],
//   //             ),
//   //           ),
//   //           if (_summary != null) ...[
//   //             pw.Row(
//   //               mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
//   //               children: _summary!.entries.map((entry) {
//   //                 return pw.Text('${entry.key}: ${entry.value}',
//   //                     style: pw.TextStyle(fontWeight: pw.FontWeight.bold));
//   //               }).toList(),
//   //             ),
//   //             pw.SizedBox(height: 20),
//   //           ],
//   //           pw.Table.fromTextArray(
//   //             headers: _reportData.first.keys.toList(),
//   //             data: _reportData.map((row) => row.values.map((v) => v?.toString() ?? '').toList()).toList(),
//   //             headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
//   //             cellAlignments: _getCellAlignments(_reportData.first.keys.length),
//   //           ),
//   //         ];
//   //       },
//   //     ),
//   //   );
//   //
//   //   await Printing.layoutPdf(
//   //     onLayout: (PdfPageFormat format) async => pdf.save(),
//   //   );
//   // }
//   // In reports_screen.dart - fix the _exportToPdf method
//
//   Future<void> _exportToPdf() async {
//     final pdf = pw.Document();
//
//     pdf.addPage(
//       pw.MultiPage(
//         pageFormat: PdfPageFormat.a4.landscape,
//         build: (pw.Context context) {
//           return [
//             pw.Header(
//               level: 0,
//               child: pw.Column(
//                 children: [
//                   pw.Text('UKULIMA ERP - ${_getReportTitle()}',
//                       style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
//                   pw.SizedBox(height: 4),
//                   pw.Text('Period: ${_formatDate(_startDate)} - ${_formatDate(_endDate)}'),
//                   pw.SizedBox(height: 20),
//                 ],
//               ),
//             ),
//             if (_summary != null) ...[
//               pw.Wrap(
//                 spacing: 20,
//                 runSpacing: 10,
//                 children: _summary!.entries.map((entry) {
//                   return pw.Text('${entry.key}: ${entry.value}',
//                       style:  pw.TextStyle(fontWeight: pw.FontWeight.bold));
//                 }).toList(),
//               ),
//               pw.SizedBox(height: 20),
//             ],
//             pw.Table.fromTextArray(
//               headers: _reportData.first.keys.toList(),
//               data: _reportData.map((row) => row.values.map((v) => v?.toString() ?? '').toList()).toList(),
//               headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
//               headerDecoration: pw.BoxDecoration(color: PdfColors.grey300),
//               cellAlignments: _getCellAlignments(_reportData.first.keys.length), // 🔥 This is correct - returns Map<int, Alignment>
//               cellPadding: const pw.EdgeInsets.all(5),
//               border: pw.TableBorder.all(),
//             ),
//           ];
//         },
//       ),
//     );
//
//     await Printing.layoutPdf(
//       onLayout: (PdfPageFormat format) async => pdf.save(),
//     );
//   }
//
// // 🔥 FIX: Return Map<int, Alignment> instead of List<Alignment>
//   Map<int, pw.Alignment> _getCellAlignments(int count) {
//     final alignments = <int, pw.Alignment>{};
//     for (var i = 0; i < count; i++) {
//       // First column left-aligned, others right-aligned (for numbers)
//       alignments[i] = i == 0 ? pw.Alignment.centerLeft : pw.Alignment.centerRight;
//     }
//     return alignments;
//   }
//
//   Future<void> _exportToExcel() async {
//     final excel = Excel.createExcel();
//     final sheet = excel['Report'];
//
//     // Add headers
//     final headers = _reportData.first.keys.toList();
//     for (var i = 0; i < headers.length; i++) {
//       sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0))
//         ..value = TextCellValue(headers[i])
//         ..cellStyle = CellStyle(bold: true);
//     }
//
//     // Add data
//     for (var rowIndex = 0; rowIndex < _reportData.length; rowIndex++) {
//       final row = _reportData[rowIndex];
//       final values = row.values.toList();
//       for (var colIndex = 0; colIndex < values.length; colIndex++) {
//         sheet.cell(CellIndex.indexByColumnRow(columnIndex: colIndex, rowIndex: rowIndex + 1))
//           ..value = TextCellValue(values[colIndex]?.toString() ?? '');
//       }
//     }
//
//     final bytes = excel.encode();
//     final dir = await getApplicationDocumentsDirectory();
//     final file = File('${dir.path}/report_${DateTime.now().millisecondsSinceEpoch}.xlsx');
//     await file.writeAsBytes(bytes!);
//
//     await Share.shareXFiles([XFile(file.path)],
//         text: 'Ukulima ERP - ${_getReportTitle()}');
//   }
//
//   Future<void> _exportToCsv() async {
//     final headers = _reportData.first.keys.join(',');
//     final rows = _reportData.map((row) {
//       return row.values.map((v) => '"${v?.toString() ?? ''}"').join(',');
//     }).join('\n');
//
//     final csv = '$headers\n$rows';
//     final dir = await getApplicationDocumentsDirectory();
//     final file = File('${dir.path}/report_${DateTime.now().millisecondsSinceEpoch}.csv');
//     await file.writeAsString(csv);
//
//     await Share.shareXFiles([XFile(file.path)],
//         text: 'Ukulima ERP - ${_getReportTitle()}');
//   }
//
//   String _getReportTitle() {
//     return _selectedReport.toString().split('.').last;
//   }
//
//   // List<pw.Alignment> _getCellAlignments(int count) {
//   //   return List.generate(count, (index) => index == 0 ? pw.Alignment.centerLeft : pw.Alignment.centerRight);
//   // }
//
//   Future<void> _selectDateRange() async {
//     final picked = await showDateRangePicker(
//       context: context,
//       firstDate: DateTime(2020),
//       lastDate: DateTime.now(),
//       initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
//     );
//
//     if (picked != null) {
//       setState(() {
//         _startDate = picked.start;
//         _endDate = picked.end;
//       });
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
//   String _formatDate(DateTime date) {
//     return '${date.day}/${date.month}/${date.year}';
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final l10n = AppLocalizations.of(context)!;
//
//     return Scaffold(
//       appBar: AnimatedAppBar(
//         title: l10n.reports,
//         actions: [
//           if (_reportData.isNotEmpty)
//             PopupMenuButton<ExportFormat>(
//               icon: const Icon(Icons.download),
//               tooltip: 'Export',
//               onSelected: (format) {
//                 setState(() => _exportFormat = format);
//                 _exportReport();
//               },
//               itemBuilder: (context) => [
//                 const PopupMenuItem(
//                   value: ExportFormat.pdf,
//                   child: ListTile(
//                     leading: Icon(Icons.picture_as_pdf),
//                     title: Text('Export as PDF'),
//                   ),
//                 ),
//                 const PopupMenuItem(
//                   value: ExportFormat.excel,
//                   child: ListTile(
//                     leading: Icon(Icons.table_chart),
//                     title: Text('Export as Excel'),
//                   ),
//                 ),
//                 const PopupMenuItem(
//                   value: ExportFormat.csv,
//                   child: ListTile(
//                     leading: Icon(Icons.description),
//                     title: Text('Export as CSV'),
//                   ),
//                 ),
//               ],
//             ),
//           IconButton(
//             icon: const Icon(Icons.print),
//             onPressed: _reportData.isNotEmpty ? _exportToPdf : null,
//             tooltip: 'Print',
//           ),
//         ],
//       ),
//       body: Column(
//         children: [
//           // Report Configuration
//           Container(
//             padding: const EdgeInsets.all(16),
//             color: theme.colorScheme.surfaceVariant,
//             child: Column(
//               children: [
//                 DropdownButtonFormField<ReportType>(
//                   value: _selectedReport,
//                   decoration: InputDecoration(
//                     labelText: 'Report Type',
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     filled: true,
//                     fillColor: theme.cardColor,
//                   ),
//                   items: const [
//                     DropdownMenuItem(value: ReportType.buyingGeneral, child: Text('Buying - General')),
//                     DropdownMenuItem(value: ReportType.buyingByFarmer, child: Text('Buying - By Farmer')),
//                     DropdownMenuItem(value: ReportType.buyingByGrade, child: Text('Buying - By Grade')),
//                     DropdownMenuItem(value: ReportType.balesGeneral, child: Text('Bales - General')),
//                     DropdownMenuItem(value: ReportType.balesByGrade, child: Text('Bales - By Grade')),
//                     DropdownMenuItem(value: ReportType.rebaleGeneral, child: Text('Rebale - General')),
//                     DropdownMenuItem(value: ReportType.rebaleByGrade, child: Text('Rebale - By Grade')),
//                     DropdownMenuItem(value: ReportType.rebaleBales, child: Text('Rebale Bales - Source Tracking')),
//                     DropdownMenuItem(value: ReportType.transportGeneral, child: Text('Transport - General')),
//                     DropdownMenuItem(value: ReportType.transportByDriver, child: Text('Transport - By Driver')),
//                     DropdownMenuItem(value: ReportType.transportRebales, child: Text('Transport Rebales - Load Tracking')),
//                     DropdownMenuItem(value: ReportType.loanGeneral, child: Text('Loan - General')),
//                     DropdownMenuItem(value: ReportType.loanByFarmer, child: Text('Loan - By Farmer')),
//                   ],
//                   onChanged: (value) => setState(() => _selectedReport = value!),
//                 ),
//                 const SizedBox(height: 12),
//                 InkWell(
//                   onTap: _selectDateRange,
//                   borderRadius: BorderRadius.circular(12),
//                   child: Container(
//                     padding: const EdgeInsets.all(12),
//                     decoration: BoxDecoration(
//                       color: theme.cardColor,
//                       borderRadius: BorderRadius.circular(12),
//                       border: Border.all(color: Colors.grey.shade300),
//                     ),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Row(
//                           children: [
//                             const Icon(Icons.calendar_today, size: 20),
//                             const SizedBox(width: 12),
//                             Text('${_formatDate(_startDate)} - ${_formatDate(_endDate)}'),
//                           ],
//                         ),
//                         const Icon(Icons.arrow_drop_down),
//                       ],
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 16),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: ElevatedButton.icon(
//                         onPressed: _isLoading ? null : _generateReport,
//                         icon: const Icon(Icons.analytics),
//                         label: const Text('Generate'),
//                         style: ElevatedButton.styleFrom(
//                           padding: const EdgeInsets.symmetric(vertical: 14),
//                         ),
//                       ),
//                     ),
//                     if (_reportData.isNotEmpty) ...[
//                       const SizedBox(width: 12),
//                       ElevatedButton.icon(
//                         onPressed: _isExporting ? null : _exportReport,
//                         icon: _isExporting
//                             ? const LoadingIndicator(size: 16)
//                             : const Icon(Icons.download),
//                         label: Text('Export',style: TextStyle(color: theme.primaryColorLight),),
//                         style: ElevatedButton.styleFrom(
//                           padding: const EdgeInsets.symmetric(vertical: 14),
//                           backgroundColor: theme.colorScheme.secondary,
//                         ),
//                       ),
//                     ],
//                   ],
//                 ),
//               ],
//             ),
//           ),
//
//           // Report Results
//           Expanded(
//             child: _isLoading
//                 ? const Center(child: LoadingIndicator())
//                 : _reportData.isEmpty
//                 ? Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(Icons.assessment_outlined, size: 64, color: Colors.grey.shade400),
//                   const SizedBox(height: 16),
//                   Text('No report generated', style: TextStyle(fontSize: 16, color: Colors.grey.shade600)),
//                 ],
//               ),
//             )
//                 : _buildReportView(theme),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildReportView(ThemeData theme) {
//     return Column(
//       children: [
//         if (_summary != null)
//           Container(
//             padding: const EdgeInsets.all(16),
//             child: Wrap(
//               spacing: 12,
//               runSpacing: 12,
//               children: _summary!.entries.map((entry) {
//                 return SizedBox(
//                   width: MediaQuery.of(context).size.width * 0.4,
//                   child: _buildSummaryCard(
//                     theme,
//                     title: entry.key,
//                     value: entry.value.toString(),
//                     icon: Icons.analytics,
//                     color: Colors.blue,
//                   ),
//                 );
//               }).toList(),
//             ),
//           ),
//         Expanded(
//           child: SingleChildScrollView(
//             scrollDirection: Axis.horizontal,
//             child: SingleChildScrollView(
//               child: DataTable(
//                 columnSpacing: 20,
//                 horizontalMargin: 16,
//                 headingRowColor: WidgetStateProperty.all(
//                   theme.colorScheme.primaryContainer.withOpacity(0.3),
//                 ),
//                 columns: _reportData.first.keys
//                     .map((key) => DataColumn(label: Text(key, style: const TextStyle(fontWeight: FontWeight.bold))))
//                     .toList(),
//                 rows: _reportData.map((row) {
//                   return DataRow(
//                     cells: row.values.map((value) {
//                       return DataCell(Text(value?.toString() ?? '-', maxLines: 1, overflow: TextOverflow.ellipsis));
//                     }).toList(),
//                   );
//                 }).toList(),
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildSummaryCard(ThemeData theme, {
//     required String title,
//     required String value,
//     required IconData icon,
//     required Color color,
//   }) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: theme.cardColor,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.grey.shade200),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(children: [Icon(icon, size: 20, color: color), const SizedBox(width: 8), Expanded(child: Text(title, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)))]),
//           const SizedBox(height: 8),
//           Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
//         ],
//       ),
//     );
//   }
// }

// lib/screens/reports/reports_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:excel/excel.dart' hide Border;
import 'dart:convert';
import '../../l10n/app_localizations.dart';
import '../../widgets/common/animated_app_bar.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../repositories/reports_repository.dart';

enum ReportType {
  buyingGeneral, buyingByFarmer, buyingByGrade,
  balesGeneral, balesByGrade,
  rebaleGeneral, rebaleByGrade, rebaleBales,
  transportGeneral, transportByDriver, transportRebales,
  loanGeneral, loanByFarmer,
}

enum ExportFormat { pdf, excel, csv }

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
  ExportFormat _exportFormat = ExportFormat.pdf;

  List<Map<String, dynamic>> _reportData = [];
  Map<String, dynamic>? _summary;
  bool _isLoading = false;
  bool _isExporting = false;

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
        case ReportType.buyingByFarmer:
          result = await repository.getPurchaseByFarmerReport(_startDate, _endDate);
          break;
        case ReportType.buyingByGrade:
          result = await repository.getPurchaseByGradeReport(_startDate, _endDate);
          break;
        case ReportType.balesGeneral:
          result = await repository.getBalesReport(_startDate, _endDate);
          break;
        case ReportType.balesByGrade:
          result = await repository.getBalesByGradeReport(_startDate, _endDate);
          break;
        case ReportType.rebaleGeneral:
          result = await repository.getRebaleReport(_startDate, _endDate);
          break;
        case ReportType.rebaleByGrade:
          result = await repository.getRebaleByGradeReport(_startDate, _endDate);
          break;
        case ReportType.rebaleBales:
          result = await repository.getRebaleBalesReport(_startDate, _endDate);
          break;
        case ReportType.transportGeneral:
          result = await repository.getTransportReport(_startDate, _endDate);
          break;
        case ReportType.transportByDriver:
          result = await repository.getTransportByDriverReport(_startDate, _endDate);
          break;
        case ReportType.transportRebales:
          result = await repository.getTransportRebalesReport(_startDate, _endDate);
          break;
        case ReportType.loanGeneral:
          result = await repository.getLoanReport();
          break;
        case ReportType.loanByFarmer:
          result = await repository.getLoanByFarmerReport();
          break;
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

  Future<void> _exportReport() async {
    if (_reportData.isEmpty) {
      _showSnackBar('No data to export', isError: true);
      return;
    }
    setState(() => _isExporting = true);
    try {
      switch (_exportFormat) {
        case ExportFormat.pdf:
          await _exportToPdf();
          break;
        case ExportFormat.excel:
          await _exportToExcel();
          break;
        case ExportFormat.csv:
          await _exportToCsv();
          break;
      }
      _showSnackBar('Report exported successfully');
    } catch (e) {
      _showSnackBar('Export failed: $e', isError: true);
    } finally {
      setState(() => _isExporting = false);
    }
  }

  // ==================== PDF EXPORT ====================
  Future<void> _exportToPdf() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        build: (pw.Context context) {
          return [
            pw.Header(
              level: 0,
              child: pw.Column(
                children: [
                  pw.Text('UKULIMA ERP - ${_getReportTitle()}',
                      style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 4),
                  pw.Text('Period: ${_formatDate(_startDate)} - ${_formatDate(_endDate)}'),
                  pw.SizedBox(height: 20),
                ],
              ),
            ),
            if (_summary != null) ...[
              pw.Wrap(
                spacing: 20,
                runSpacing: 10,
                children: _summary!.entries.map((entry) {
                  return pw.Text('${entry.key}: ${entry.value}',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold));
                }).toList(),
              ),
              pw.SizedBox(height: 20),
            ],
            pw.Table.fromTextArray(
              headers: _reportData.first.keys.toList(),
              data: _reportData.map((row) => row.values.map((v) => v?.toString() ?? '').toList()).toList(),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
              cellAlignments: _getCellAlignments(_reportData.first.keys.length),
              cellPadding: const pw.EdgeInsets.all(5),
              border: pw.TableBorder.all(),
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  Map<int, pw.Alignment> _getCellAlignments(int count) {
    final alignments = <int, pw.Alignment>{};
    for (var i = 0; i < count; i++) {
      alignments[i] = i == 0 ? pw.Alignment.centerLeft : pw.Alignment.centerRight;
    }
    return alignments;
  }

  // ==================== EXCEL EXPORT (Fixed for Linux) ====================
  Future<void> _exportToExcel() async {
    final excel = Excel.createExcel();
    final sheet = excel['Report'];

    // Add headers
    final headers = _reportData.first.keys.toList();
    for (var i = 0; i < headers.length; i++) {
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0))
        ..value = TextCellValue(headers[i])
        ..cellStyle = CellStyle(bold: true);
    }

    // Add data
    for (var rowIndex = 0; rowIndex < _reportData.length; rowIndex++) {
      final row = _reportData[rowIndex];
      final values = row.values.toList();
      for (var colIndex = 0; colIndex < values.length; colIndex++) {
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: colIndex, rowIndex: rowIndex + 1))
          ..value = TextCellValue(values[colIndex]?.toString() ?? '');
      }
    }

    final bytes = excel.encode();
    if (bytes == null) throw Exception('Failed to encode Excel file');

    final dir = await getApplicationDocumentsDirectory();
    final fileName = 'report_${DateTime.now().millisecondsSinceEpoch}.xlsx';
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes);

    // 🔥 Platform-aware sharing
    await _shareFile(file.path, fileName, 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
  }

  // ==================== CSV EXPORT (Fixed for Linux) ====================
  Future<void> _exportToCsv() async {
    final headers = _reportData.first.keys.join(',');
    final rows = _reportData.map((row) {
      return row.values.map((v) => '"${v?.toString() ?? ''}"').join(',');
    }).join('\n');

    final csv = '$headers\n$rows';
    final dir = await getApplicationDocumentsDirectory();
    final fileName = 'report_${DateTime.now().millisecondsSinceEpoch}.csv';
    final file = File('${dir.path}/$fileName');
    await file.writeAsString(csv);

    // 🔥 Platform-aware sharing
    await _shareFile(file.path, fileName, 'text/csv');
  }

  // 🔥 Platform-aware file sharing (works on Linux, Windows, macOS, Android, iOS)
  Future<void> _shareFile(String filePath, String fileName, String mimeType) async {
    try {
      // Try Share.shareXFiles first (works on mobile)
      await Share.shareXFiles(
        [XFile(filePath, mimeType: mimeType)],
        text: 'Ukulima ERP - ${_getReportTitle()}',
      );
    } catch (e) {
      // Fallback: Print the file path so user can access it manually
      print('ShareXFiles not supported on this platform: $e');
      _showSnackBar(
        'File saved to: $filePath\n'
            'You can find it in your documents folder as "$fileName"',
        isError: false,
      );

      // Also try opening with Printing package for PDF
      if (mimeType.contains('pdf')) {
        try {
          final file = File(filePath);
          await Printing.sharePdf(bytes: await file.readAsBytes(), filename: fileName);
        } catch (_) {}
      }
    }
  }

  String _getReportTitle() {
    return _selectedReport.toString().split('.').last;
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
        duration: const Duration(seconds: 4),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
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
            PopupMenuButton<ExportFormat>(
              icon: const Icon(Icons.download),
              tooltip: 'Export',
              onSelected: (format) {
                setState(() => _exportFormat = format);
                _exportReport();
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: ExportFormat.pdf,
                  child: ListTile(leading: Icon(Icons.picture_as_pdf), title: Text('Export as PDF'), contentPadding: EdgeInsets.zero),
                ),
                const PopupMenuItem(
                  value: ExportFormat.excel,
                  child: ListTile(leading: Icon(Icons.table_chart), title: Text('Export as Excel'), contentPadding: EdgeInsets.zero),
                ),
                const PopupMenuItem(
                  value: ExportFormat.csv,
                  child: ListTile(leading: Icon(Icons.description), title: Text('Export as CSV'), contentPadding: EdgeInsets.zero),
                ),
              ],
            ),
          IconButton(
            icon: const Icon(Icons.print),
            onPressed: _reportData.isNotEmpty ? _exportToPdf : null,
            tooltip: 'Print',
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
                DropdownButtonFormField<ReportType>(
                  value: _selectedReport,
                  decoration: InputDecoration(
                    labelText: 'Report Type',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    filled: true,
                    fillColor: theme.cardColor,
                  ),
                  items: const [
                    DropdownMenuItem(value: ReportType.buyingGeneral, child: Text('Buying - General')),
                    DropdownMenuItem(value: ReportType.buyingByFarmer, child: Text('Buying - By Farmer')),
                    DropdownMenuItem(value: ReportType.buyingByGrade, child: Text('Buying - By Grade')),
                    DropdownMenuItem(value: ReportType.balesGeneral, child: Text('Bales - General')),
                    DropdownMenuItem(value: ReportType.balesByGrade, child: Text('Bales - By Grade')),
                    DropdownMenuItem(value: ReportType.rebaleGeneral, child: Text('Rebale - General')),
                    DropdownMenuItem(value: ReportType.rebaleByGrade, child: Text('Rebale - By Grade')),
                    DropdownMenuItem(value: ReportType.rebaleBales, child: Text('Rebale Bales - Source Tracking')),
                    DropdownMenuItem(value: ReportType.transportGeneral, child: Text('Transport - General')),
                    DropdownMenuItem(value: ReportType.transportByDriver, child: Text('Transport - By Driver')),
                    DropdownMenuItem(value: ReportType.transportRebales, child: Text('Transport Rebales - Load Tracking')),
                    DropdownMenuItem(value: ReportType.loanGeneral, child: Text('Loan - General')),
                    DropdownMenuItem(value: ReportType.loanByFarmer, child: Text('Loan - By Farmer')),
                  ],
                  onChanged: (value) => setState(() => _selectedReport = value!),
                ),
                const SizedBox(height: 12),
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
                        Row(children: [
                          const Icon(Icons.calendar_today, size: 20),
                          const SizedBox(width: 12),
                          Text('${_formatDate(_startDate)} - ${_formatDate(_endDate)}'),
                        ]),
                        const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isLoading ? null : _generateReport,
                      icon: const Icon(Icons.analytics),
                      label: const Text('Generate'),
                      style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                    ),
                  ),
                  if (_reportData.isNotEmpty) ...[
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: _isExporting ? null : _exportReport,
                      icon: _isExporting
                          ? const SizedBox(
                        width: 18, height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                          : const Icon(Icons.download_rounded, size: 20),
                      label: Text(_isExporting ? 'Exporting...' : 'Export Report'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        backgroundColor: const Color(0xFF6366F1), // Indigo
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ]),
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
                  Icon(Icons.assessment_outlined, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text('No report generated', style: TextStyle(fontSize: 16, color: Colors.grey.shade600)),
                ],
              ),
            )
                : _buildReportView(theme),
          ),
        ],
      ),
    );
  }

  // ==================== REPORT VIEW WITH BEAUTIFUL SUMMARY CARDS ====================
  Widget _buildReportView(ThemeData theme) {
    return Column(
      children: [
        // 🔥 Beautiful Summary Cards (matching farmer loans screen style)
        if (_summary != null && _summary!.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            child: _summary!.entries.length <= 4
                ? Row(
              children: _summary!.entries.map((entry) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: _buildBeautifulSummaryCard(
                      theme,
                      title: entry.key.toString(),
                      value: entry.value.toString(),
                      color: _getSummaryColor(entry.key.toString()),
                      icon: _getSummaryIcon(entry.key.toString()),
                    ),
                  ),
                );
              }).toList(),
            )
                : Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _summary!.entries.map((entry) {
                return SizedBox(
                  width: (MediaQuery.of(context).size.width - 48) / 2,
                  child: _buildBeautifulSummaryCard(
                    theme,
                    title: entry.key.toString(),
                    value: entry.value.toString(),
                    color: _getSummaryColor(entry.key.toString()),
                    icon: _getSummaryIcon(entry.key.toString()),
                  ),
                );
              }).toList(),
            ),
          ),

        // Data Table
        Expanded(
          child: SingleChildScrollView(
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
                  label: Text(key, style: const TextStyle(fontWeight: FontWeight.bold)),
                ))
                    .toList(),
                rows: _reportData.map((row) {
                  return DataRow(
                    cells: row.values.map((value) {
                      return DataCell(
                        Text(value?.toString() ?? '-', maxLines: 1, overflow: TextOverflow.ellipsis),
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

  // 🔥 Beautiful summary card matching farmer loans screen style
  Widget _buildBeautifulSummaryCard(
      ThemeData theme, {
        required String title,
        required String value,
        required Color color,
        required IconData icon,
      }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              color: color.withOpacity(0.75),
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // 🔥 Color mapping for summary cards
  Color _getSummaryColor(String key) {
    final lowerKey = key.toLowerCase();
    if (lowerKey.contains('total') && lowerKey.contains('amount')) return const Color(0xFF6366F1); // Indigo
    if (lowerKey.contains('total') && lowerKey.contains('mass')) return const Color(0xFF06B6D4); // Cyan
    if (lowerKey.contains('total') || lowerKey.contains('count')) return const Color(0xFF3B82F6); // Blue
    if (lowerKey.contains('active')) return const Color(0xFFF59E0B); // Amber
    if (lowerKey.contains('completed') || lowerKey.contains('paid')) return const Color(0xFF10B981); // Emerald
    if (lowerKey.contains('remaining') || lowerKey.contains('debt')) return const Color(0xFFEF4444); // Red
    if (lowerKey.contains('purchased')) return const Color(0xFF8B5CF6); // Violet
    if (lowerKey.contains('unique') || lowerKey.contains('farmer')) return const Color(0xFFEC4899); // Pink
    if (lowerKey.contains('transport') || lowerKey.contains('driver')) return const Color(0xFFF97316); // Orange
    if (lowerKey.contains('defaulted')) return const Color(0xFFDC2626); // Red
    return const Color(0xFF6B7280); // Gray
  }

  // 🔥 Icon mapping for summary cards
  IconData _getSummaryIcon(String key) {
    final lowerKey = key.toLowerCase();
    if (lowerKey.contains('amount') || lowerKey.contains('revenue')) return Icons.payments;
    if (lowerKey.contains('mass') || lowerKey.contains('weight')) return Icons.scale;
    if (lowerKey.contains('count') || lowerKey.contains('total')) return Icons.receipt_long;
    if (lowerKey.contains('active')) return Icons.hourglass_top;
    if (lowerKey.contains('completed') || lowerKey.contains('paid')) return Icons.check_circle;
    if (lowerKey.contains('remaining') || lowerKey.contains('debt')) return Icons.money_off;
    if (lowerKey.contains('purchased')) return Icons.shopping_cart;
    if (lowerKey.contains('unique') || lowerKey.contains('farmer')) return Icons.people;
    if (lowerKey.contains('transport') || lowerKey.contains('driver')) return Icons.local_shipping;
    if (lowerKey.contains('defaulted')) return Icons.warning;
    if (lowerKey.contains('bale')) return Icons.inventory_2;
    if (lowerKey.contains('rebale')) return Icons.inventory;
    return Icons.analytics;
  }
}