// // lib/screens/reports/receipts_screen.dart
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:ukulima_mobile_v1/core/services/printing_service.dart';
// import '../../l10n/app_localizations.dart';
// import '../../providers/auth_provider.dart';
// import '../../models/purchase.dart';
// import '../../models/rebale.dart';
// import '../../models/transport.dart';
// import '../../models/loan.dart';
// import '../../repositories/purchase_repository.dart';
// import '../../repositories/rebale_repository.dart';
// import '../../repositories/transport_repository.dart';
// import '../../repositories/loan_repository.dart';
// import '../../widgets/common/animated_app_bar.dart';
// import '../../widgets/common/loading_indicator.dart';
// import '../../widgets/common/empty_state.dart';
// import '../../widgets/cards/receipt_card.dart';
//
// enum ReceiptFilter { all, buying, rebale, transport, loan }
//
// class ReceiptsScreen extends StatefulWidget {
//   const ReceiptsScreen({super.key});
//
//   @override
//   State<ReceiptsScreen> createState() => _ReceiptsScreenState();
// }
//
// class _ReceiptsScreenState extends State<ReceiptsScreen>
//     with TickerProviderStateMixin {
//   final PurchaseRepository _purchaseRepository = PurchaseRepository();
//   final RebaleRepository _rebaleRepository = RebaleRepository();
//   final TransportRepository _transportRepository = TransportRepository();
//   final LoanRepository _loanRepository = LoanRepository();
//
//   late AnimationController _animationController;
//   late TabController _tabController;
//
//   final TextEditingController _searchController = TextEditingController();
//
//   List<ReceiptItem> _allReceipts = [];
//   List<ReceiptItem> _filteredReceipts = [];
//   ReceiptFilter _currentFilter = ReceiptFilter.all;
//   DateTime _selectedDate = DateTime.now();
//
//   bool _isLoading = true;
//   String _searchQuery = '';
//
//   @override
//   void initState() {
//     super.initState();
//     _animationController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 600),
//     )..forward();
//     _tabController = TabController(length: 5, vsync: this);
//     _tabController.addListener(_onTabChanged);
//     _loadReceipts();
//   }
//
//   @override
//   void dispose() {
//     _animationController.dispose();
//     _tabController.dispose();
//     _searchController.dispose();
//     super.dispose();
//   }
//
//   void _onTabChanged() {
//     if (!_tabController.indexIsChanging) {
//       setState(() {
//         _currentFilter = ReceiptFilter.values[_tabController.index];
//       });
//       _filterReceipts();
//     }
//   }
//
//   Future<void> _loadReceipts1() async {
//     setState(() => _isLoading = true);
//
//     try {
//       final allReceipts = <ReceiptItem>[];
//
//       // Load purchases
//       final purchases = await _purchaseRepository.getPurchases();
//       for (final p in purchases) {
//         if (_isSameDay(p.purchaseDate, _selectedDate)) {
//           allReceipts.add(ReceiptItem(
//             id: 'p-${p.id}',
//             type: 'buying',
//             receiptNumber: p.receiptNumber,
//             date: p.purchaseDate,
//             amount: p.totalAmount,
//             farmerName: p.farmer?.fullName,
//             data: p,
//           ));
//         }
//       }
//
//       // Load rebales
//       final rebales = await _rebaleRepository.getRebales();
//       for (final r in rebales) {
//         if (_isSameDay(r.rebaleDate, _selectedDate)) {
//           allReceipts.add(ReceiptItem(
//             id: 'r-${r.id}',
//             type: 'rebale',
//             receiptNumber: r.receiptNumber,
//             date: r.rebaleDate,
//             amount: r.totalAmount,
//             data: r,
//           ));
//         }
//       }
//
//       // Load transports
//       final transports = await _transportRepository.getTransports();
//       for (final t in transports) {
//         if (_isSameDay(t.transportDate, _selectedDate)) {
//           allReceipts.add(ReceiptItem(
//             id: 't-${t.id}',
//             type: 'transport',
//             receiptNumber: t.receiptNumber,
//             date: t.transportDate,
//             amount: t.totalAmount,
//             data: t,
//           ));
//         }
//       }
//
//       // Load farmer loans
//       // This would need a getAllFarmerLoans method
//
//       // Sort by date (newest first)
//       allReceipts.sort((a, b) => b.date.compareTo(a.date));
//
//       setState(() {
//         _allReceipts = allReceipts;
//       });
//
//       _filterReceipts();
//     } catch (e) {
//       _showSnackBar('Failed to load receipts: $e', isError: true);
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }
//   // 🔥 Group rebale receipts by receipt number
//   Future<void> _loadReceipts() async {
//     setState(() => _isLoading = true);
//     try {
//       final allReceipts = <ReceiptItem>[];
//       final processedRebaleReceipts = <String>{};
//
//       // Load purchases
//       final purchases = await _purchaseRepository.getPurchases();
//       for (final p in purchases) {
//         if (_isSameDay(p.purchaseDate, _selectedDate)) {
//           allReceipts.add(ReceiptItem(
//             id: 'p-${p.id}',
//             type: 'buying',
//             receiptNumber: p.receiptNumber,
//             date: p.purchaseDate,
//             amount: p.totalAmount,
//             farmerName: p.farmer?.fullName,
//             data: p,
//           ));
//         }
//       }
//
//       // 🔥 Load rebales - grouped by receipt number
//       final rebales = await _rebaleRepository.getRebales();
//       final groupedRebales = <String, List<Rebale>>{};
//       for (final r in rebales) {
//         if (_isSameDay(r.rebaleDate, _selectedDate)) {
//           groupedRebales.putIfAbsent(r.receiptNumber, () => []).add(r);
//         }
//       }
//
//       for (final entry in groupedRebales.entries) {
//         final receiptRebales = entry.value;
//         final totalAmount = receiptRebales.fold(0.0, (sum, r) => sum + r.totalAmount);
//         allReceipts.add(ReceiptItem(
//           id: 'r-${entry.key}',
//           type: 'rebale',
//           receiptNumber: entry.key,
//           date: receiptRebales.first.rebaleDate,
//           amount: totalAmount,
//           data: receiptRebales, // Pass list of rebales
//         ));
//       }
//
//       // Load transports
//       final transports = await _transportRepository.getTransports();
//       for (final t in transports) {
//         if (_isSameDay(t.transportDate, _selectedDate)) {
//           allReceipts.add(ReceiptItem(
//             id: 't-${t.id}',
//             type: 'transport',
//             receiptNumber: t.receiptNumber,
//             date: t.transportDate,
//             amount: t.totalAmount,
//             data: t,
//           ));
//         }
//       }
//
//       allReceipts.sort((a, b) => b.date.compareTo(a.date));
//       setState(() => _allReceipts = allReceipts);
//       _filterReceipts();
//     } catch (e) {
//       _showSnackBar('Failed to load receipts: $e', isError: true);
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }
//
//   bool _isSameDay(DateTime a, DateTime b) {
//     return a.year == b.year && a.month == b.month && a.day == b.day;
//   }
//
//   void _filterReceipts() {
//     var filtered = _allReceipts;
//
//     // Filter by type
//     if (_currentFilter != ReceiptFilter.all) {
//       filtered = filtered.where((r) => r.type == _currentFilter.name).toList();
//     }
//
//     // Filter by search query
//     if (_searchQuery.isNotEmpty) {
//       filtered = filtered.where((r) {
//         return r.receiptNumber.toLowerCase().contains(_searchQuery) ||
//             (r.farmerName?.toLowerCase().contains(_searchQuery) ?? false);
//       }).toList();
//     }
//
//     setState(() => _filteredReceipts = filtered);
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
//   Future<void> _selectDate() async {
//     final picked = await showDatePicker(
//       context: context,
//       initialDate: _selectedDate,
//       firstDate: DateTime(2020),
//       lastDate: DateTime.now(),
//     );
//
//     if (picked != null && picked != _selectedDate) {
//       setState(() => _selectedDate = picked);
//       await _loadReceipts();
//     }
//   }
//
//   void _showReceiptDetails(ReceiptItem receipt) {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (context) => ReceiptDetailsSheet(receipt: receipt),
//     );
//   }
//
//   double get _totalAmount => _filteredReceipts.fold(0.0, (sum, r) => sum + r.amount);
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final l10n = AppLocalizations.of(context)!;
//
//     return Scaffold(
//       appBar: AnimatedAppBar(
//         title: l10n.receipts,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.calendar_today),
//             onPressed: _selectDate,
//           ),
//           IconButton(
//             icon: const Icon(Icons.refresh),
//             onPressed: _loadReceipts,
//           ),
//         ],
//         // bottom: TabBar(
//         leading: TabBar(
//           controller: _tabController,
//           isScrollable: true,
//           tabs: const [
//             Tab(text: 'All'),
//             Tab(text: 'Buying'),
//             Tab(text: 'Rebale'),
//             Tab(text: 'Transport'),
//             Tab(text: 'Loan'),
//           ],
//         ),
//       ),
//       body: Column(
//         children: [
//           // Date Header
//           Container(
//             padding: const EdgeInsets.all(16),
//             color: theme.colorScheme.primaryContainer.withOpacity(0.3),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   _formatDate(_selectedDate),
//                   style: const TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 Text(
//                   'Total: TZS ${_totalAmount.toStringAsFixed(0)}',
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.bold,
//                     color: theme.colorScheme.primary,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//
//           // Search Bar
//           Padding(
//             padding: const EdgeInsets.all(16),
//             child: TextField(
//               controller: _searchController,
//               decoration: InputDecoration(
//                 hintText: 'Search by receipt number or farmer...',
//                 prefixIcon: const Icon(Icons.search),
//                 suffixIcon: _searchQuery.isNotEmpty
//                     ? IconButton(
//                   icon: const Icon(Icons.clear),
//                   onPressed: () {
//                     _searchController.clear();
//                     setState(() => _searchQuery = '');
//                     _filterReceipts();
//                   },
//                 )
//                     : null,
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 filled: true,
//                 fillColor: theme.cardColor,
//               ),
//               onChanged: (value) {
//                 setState(() => _searchQuery = value);
//                 _filterReceipts();
//               },
//             ),
//           ),
//
//           // Receipts List
//           Expanded(
//             child: _isLoading
//                 ? const Center(child: LoadingIndicator())
//                 : _filteredReceipts.isEmpty
//                 ? EmptyState(
//               icon: Icons.receipt_long,
//               title: 'No receipts found',
//               subtitle: _searchQuery.isNotEmpty
//                   ? 'Try a different search term'
//                   : 'Receipts will appear here',
//             )
//                 : ListView.builder(
//               padding: const EdgeInsets.symmetric(horizontal: 16),
//               itemCount: _filteredReceipts.length,
//               itemBuilder: (context, index) {
//                 final receipt = _filteredReceipts[index];
//                 return ReceiptCard(
//                   receiptNumber: receipt.receiptNumber,
//                   type: receipt.type,
//                   date: _formatTime(receipt.date),
//                   amount: receipt.amount,
//                   farmerName: receipt.farmerName,
//                   onTap: () => _showReceiptDetails(receipt),
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   String _formatDate(DateTime date) {
//     final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
//     return '${date.day} ${months[date.month - 1]} ${date.year}';
//   }
//
//   String _formatTime(DateTime date) {
//     return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
//   }
// }
//
// class ReceiptItem {
//   final String id;
//   final String type;
//   final String receiptNumber;
//   final DateTime date;
//   final double amount;
//   final String? farmerName;
//   final dynamic data;
//
//   ReceiptItem({
//     required this.id,
//     required this.type,
//     required this.receiptNumber,
//     required this.date,
//     required this.amount,
//     this.farmerName,
//     this.data,
//   });
// }
//
// class ReceiptDetailsSheet extends StatelessWidget {
//   final ReceiptItem receipt;
//
//   const ReceiptDetailsSheet({super.key, required this.receipt});
//
//   Future<void> _printReceipt(BuildContext context) async {
//     final printingService = PrintingService();
//
//     switch (receipt.type) {
//       case 'buying':
//         await _printBuyingReceipt(printingService);
//         break;
//       case 'rebale':
//         await _printRebaleReceipt(printingService);
//         break;
//       case 'transport':
//         await _printTransportReceipt(printingService);
//         break;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//
//     return Container(
//       height: MediaQuery.of(context).size.height * 0.7,
//       decoration: BoxDecoration(
//         color: theme.scaffoldBackgroundColor,
//         borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       child: Column(
//         children: [
//           Container(
//             margin: const EdgeInsets.only(top: 12),
//             width: 40,
//             height: 4,
//             decoration: BoxDecoration(
//               color: Colors.grey.shade300,
//               borderRadius: BorderRadius.circular(2),
//             ),
//           ),
//
//           Padding(
//             padding: const EdgeInsets.all(20),
//             child: Column(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                   decoration: BoxDecoration(
//                     color: _getTypeColor(receipt.type).withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: Text(
//                     receipt.type.toUpperCase(),
//                     style: TextStyle(
//                       color: _getTypeColor(receipt.type),
//                       fontWeight: FontWeight.bold,
//                       fontSize: 12,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 12),
//                 Text(
//                   receipt.receiptNumber,
//                   style: const TextStyle(
//                     fontSize: 22,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 Text(
//                   _formatDateTime(receipt.date),
//                   style: TextStyle(color: Colors.grey.shade600),
//                 ),
//               ],
//             ),
//           ),
//
//           Expanded(
//             child: _buildReceiptContent(context),
//           ),
//
//           Container(
//             padding: const EdgeInsets.all(20),
//             decoration: BoxDecoration(
//               color: theme.cardColor,
//               border: Border(top: BorderSide(color: Colors.grey.shade200)),
//             ),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: OutlinedButton.icon(
//                     onPressed: () => Navigator.pop(context),
//                     icon: const Icon(Icons.close),
//                     label: const Text('Close'),
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: ElevatedButton.icon(
//                     onPressed: () {
//                       // Share/Print receipt
//                     },
//                     icon: const Icon(Icons.share),
//                     label: const Text('Share'),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildReceiptContent(BuildContext context) {
//     switch (receipt.type) {
//       case 'buying':
//         return _buildBuyingReceipt(context);
//       case 'rebale':
//         return _buildRebaleReceipt(context);
//       case 'transport':
//         return _buildTransportReceipt(context);
//       default:
//         return const Center(child: Text('Receipt details not available'));
//     }
//   }
//
//   Widget _buildBuyingReceipt1(BuildContext context) {
//     final purchase = receipt.data as Purchase;
//
//     return ListView(
//       padding: const EdgeInsets.symmetric(horizontal: 20),
//       children: [
//         _buildDetailRow('Farmer', purchase.farmer?.fullName ?? 'N/A'),
//         _buildDetailRow('Farmer Code', purchase.farmer?.code ?? 'N/A'),
//         _buildDetailRow('Total Mass', '${purchase.totalMass.toStringAsFixed(2)} kg'),
//         const Divider(height: 24),
//         _buildDetailRow('Total Amount', 'TZS ${purchase.totalAmount.toStringAsFixed(0)}'),
//         if (purchase.loanDeducted > 0)
//           _buildDetailRow('Loan Deducted', 'TZS ${purchase.loanDeducted.toStringAsFixed(0)}'),
//         _buildDetailRow('Amount Paid', 'TZS ${purchase.amountPaid.toStringAsFixed(0)}', isHighlighted: true),
//       ],
//     );
//   }
//   // 🔥 Updated ReceiptDetailsSheet to show all items
//   Widget _buildBuyingReceipt(BuildContext context) {
//     final purchase = receipt.data as Purchase;
//
//     return ListView(
//       padding: const EdgeInsets.symmetric(horizontal: 20),
//       children: [
//         _buildDetailRow('Farmer', purchase.farmer?.fullName ?? 'N/A'),
//         _buildDetailRow('Farmer Code', purchase.farmer?.code ?? 'N/A'),
//         const SizedBox(height: 12),
//
//         // 🔥 Bales table
//         Text('Bales (${purchase.bales?.length ?? 0})', style: const TextStyle(fontWeight: FontWeight.bold)),
//         const SizedBox(height: 8),
//         ...?purchase.bales?.map((bale) => Card(
//           margin: const EdgeInsets.only(bottom: 6),
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//           child: ListTile(
//             dense: true,
//             leading: CircleAvatar(backgroundColor: Theme.of(context).colorScheme.primaryContainer,
//                 radius: 16, child: const Icon(Icons.inventory_2, size: 16)),
//             title: Text(bale.baleTag, style: const TextStyle(fontSize: 14)),
//             subtitle: Text('${bale.mass.toStringAsFixed(1)} kg @ TZS ${bale.price}', style: const TextStyle(fontSize: 12)),
//             trailing: Text('TZS ${bale.totalAmount.toStringAsFixed(0)}',
//                 style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
//           ),
//         )),
//
//         const Divider(height: 24),
//         _buildDetailRow('Total Mass', '${purchase.totalMass.toStringAsFixed(2)} kg'),
//         _buildDetailRow('Total Amount', 'TZS ${purchase.totalAmount.toStringAsFixed(0)}'),
//         if (purchase.loanDeducted > 0) ...[
//           _buildDetailRow('Loan Deducted', 'TZS ${purchase.loanDeducted.toStringAsFixed(0)}'),
//           _buildDetailRow('Amount Paid', 'TZS ${purchase.amountPaid.toStringAsFixed(0)}', isHighlighted: true),
//         ],
//       ],
//     );
//   }
//
//   Widget _buildRebaleReceipt1(BuildContext context) {
//     final rebale = receipt.data as Rebale;
//
//     return ListView(
//       padding: const EdgeInsets.symmetric(horizontal: 20),
//       children: [
//         _buildDetailRow('Rebale Tag', rebale.rebaleTag),
//         _buildDetailRow('Total Mass', '${rebale.totalMass.toStringAsFixed(2)} kg'),
//         _buildDetailRow('Price', 'TZS ${rebale.price.toStringAsFixed(2)}/kg'),
//         const Divider(height: 24),
//         _buildDetailRow('Total Amount', 'TZS ${rebale.totalAmount.toStringAsFixed(0)}', isHighlighted: true),
//         _buildDetailRow('Status', rebale.status),
//       ],
//     );
//   }
//
//   Widget _buildRebaleReceipt(BuildContext context) {
//     final rebalesList = receipt.data as List<Rebale>;
//     final totalMass = rebalesList.fold(0.0, (sum, r) => sum + r.totalMass);
//     final totalAmount = rebalesList.fold(0.0, (sum, r) => sum + r.totalAmount);
//
//     return ListView(
//       padding: const EdgeInsets.symmetric(horizontal: 20),
//       children: [
//         _buildDetailRow('Receipt', rebalesList.first.receiptNumber),
//         _buildDetailRow('Total Rebales', '${rebalesList.length}'),
//         const SizedBox(height: 12),
//
//         Text('Rebales', style: const TextStyle(fontWeight: FontWeight.bold)),
//         const SizedBox(height: 8),
//         ...rebalesList.asMap().entries.map((entry) {
//           final rebale = entry.value;
//           return Card(
//             margin: const EdgeInsets.only(bottom: 6),
//             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//             child: ListTile(
//               dense: true,
//               leading: CircleAvatar(backgroundColor: Theme.of(context).colorScheme.primaryContainer,
//                   radius: 16, child: Text('${entry.key + 1}', style: const TextStyle(fontSize: 12))),
//               title: Text(rebale.rebaleTag, style: const TextStyle(fontSize: 14)),
//               subtitle: Text('${rebale.totalMass.toStringAsFixed(1)} kg @ TZS ${rebale.price}',
//                   style: const TextStyle(fontSize: 12)),
//               trailing: Text('TZS ${rebale.totalAmount.toStringAsFixed(0)}',
//                   style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
//             ),
//           );
//         }),
//
//         const Divider(height: 24),
//         _buildDetailRow('Total Mass', '${totalMass.toStringAsFixed(2)} kg'),
//         _buildDetailRow('Total Amount', 'TZS ${totalAmount.toStringAsFixed(0)}', isHighlighted: true),
//       ],
//     );
//   }
//
//
//   Widget _buildTransportReceipt(BuildContext context) {
//     final transport = receipt.data as Transport;
//
//     return ListView(
//       padding: const EdgeInsets.symmetric(horizontal: 20),
//       children: [
//         _buildDetailRow('Driver', transport.driverName),
//         _buildDetailRow('Phone', transport.driverPhone),
//         _buildDetailRow('Truck Plate', transport.truckPlate1),
//         if (transport.truckPlate2 != null)
//           _buildDetailRow('Trailer Plate', transport.truckPlate2!),
//         const Divider(height: 24),
//         _buildDetailRow('Total Mass', '${transport.totalMass.toStringAsFixed(2)} kg'),
//         _buildDetailRow('Total Amount', 'TZS ${transport.totalAmount.toStringAsFixed(0)}', isHighlighted: true),
//         _buildDetailRow('Status', transport.status),
//       ],
//     );
//   }
//
//   Widget _buildDetailRow(String label, String value, {bool isHighlighted = false}) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(label, style: TextStyle(color: Colors.grey.shade600)),
//           Text(
//             value,
//             style: TextStyle(
//               fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w500,
//               fontSize: isHighlighted ? 16 : 14,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Color _getTypeColor(String type) {
//     switch (type) {
//       case 'buying':
//         return Colors.green;
//       case 'rebale':
//         return Colors.purple;
//       case 'transport':
//         return Colors.indigo;
//       case 'loan':
//         return Colors.orange;
//       default:
//         return Colors.grey;
//     }
//   }
//
//   String _formatDateTime(DateTime date) {
//     return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
//   }
// }
// lib/screens/reports/receipts_screen.dart
// Complete enhanced version with grouped receipts, detailed previews, and printing

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ukulima_mobile_v1/core/services/printing_service.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../models/purchase.dart';
import '../../models/rebale.dart';
import '../../models/transport.dart';
import '../../models/loan.dart';
import '../../models/bale.dart';
import '../../models/crop.dart';
import '../../models/grade.dart';
import '../../repositories/purchase_repository.dart';
import '../../repositories/rebale_repository.dart';
import '../../repositories/transport_repository.dart';
import '../../repositories/loan_repository.dart';
import '../../repositories/bale_repository.dart';
import '../../repositories/crop_repository.dart';
import '../../repositories/grade_repository.dart';
import '../../widgets/common/animated_app_bar.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/cards/receipt_card.dart';
import '../../config/app_config.dart';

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
  final BaleRepository _baleRepository = BaleRepository();
  final CropRepository _cropRepository = CropRepository();
  final GradeRepository _gradeRepository = GradeRepository();

  late AnimationController _animationController;
  late TabController _tabController;

  final TextEditingController _searchController = TextEditingController();

  List<ReceiptItem> _allReceipts = [];
  List<ReceiptItem> _filteredReceipts = [];
  ReceiptFilter _currentFilter = ReceiptFilter.all;
  DateTime _selectedDate = DateTime.now();

  bool _isLoading = true;
  String _searchQuery = '';

  // Cache for related data
  List<Crop> _crops = [];
  List<Grade> _grades = [];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _tabController = TabController(length: 5, vsync: this);
    _tabController.addListener(_onTabChanged);
    _loadInitialData();
    _loadReceipts();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    try {
      final crops = await _cropRepository.getCrops();
      final grades = await _gradeRepository.getGrades();
      setState(() {
        _crops = crops;
        _grades = grades;
      });
    } catch (e) {
      // Silent fail - non-critical
    }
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
        allReceipts.add(ReceiptItem(
          id: 'p-${p.id}',
          type: 'buying',
          receiptNumber: p.receiptNumber,
          date: p.purchaseDate,
          amount: p.totalAmount,
          farmerName: p.farmer?.fullName,
          data: p,
          purchaseId: p.id!,
        ));
      }

      // Load rebales - grouped by receipt number
      final rebales = await _rebaleRepository.getRebales();
      final rebaleGroups = <String, List<Rebale>>{};
      for (final r in rebales) {
        rebaleGroups.putIfAbsent(r.receiptNumber, () => []).add(r);
      }
      for (final entry in rebaleGroups.entries) {
        final groupRebales = entry.value;
        final totalAmount = groupRebales.fold(0.0, (sum, r) => sum + r.totalAmount);
        allReceipts.add(ReceiptItem(
          id: 'r-${groupRebales.first.id}',
          type: 'rebale',
          receiptNumber: entry.key,
          date: groupRebales.first.rebaleDate,
          amount: totalAmount,
          data: groupRebales,
          itemCount: groupRebales.length,
        ));
      }

      // Load transports
      final transports = await _transportRepository.getTransports();
      for (final t in transports) {
        allReceipts.add(ReceiptItem(
          id: 't-${t.id}',
          type: 'transport',
          receiptNumber: t.receiptNumber,
          date: t.transportDate,
          amount: t.totalAmount,
          data: t,
        ));
      }

      // Sort by date (newest first)
      allReceipts.sort((a, b) => b.date.compareTo(a.date));

      setState(() => _allReceipts = allReceipts);
      _filterReceipts();
    } catch (e) {
      _showSnackBar('Failed to load receipts: $e', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _filterReceipts() {
    var filtered = _allReceipts;

    // Filter by type
    if (_currentFilter != ReceiptFilter.all) {
      filtered = filtered.where((r) => r.type == _currentFilter.name).toList();
    }

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered.where((r) {
        return r.receiptNumber.toLowerCase().contains(query) ||
            (r.farmerName?.toLowerCase().contains(query) ?? false);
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
      builder: (context) => ReceiptDetailsSheet(
        receipt: receipt,
        crops: _crops,
        grades: _grades,
      ),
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
          IconButton(icon: const Icon(Icons.calendar_today), onPressed: _selectDate),
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadReceipts),
        ],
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
          // Date & Total Header
          Container(
            padding: const EdgeInsets.all(16),
            color: theme.colorScheme.primaryContainer.withOpacity(0.3),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatDate(_selectedDate),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: theme.cardColor,
              ),
              onChanged: (value) {
                setState(() => _searchQuery = value);
                _filterReceipts();
              },
            ),
          ),

          // Receipt Stats
          if (!_isLoading)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _buildStatChip('Buying', _allReceipts.where((r) => r.type == 'buying').length, Colors.green),
                  const SizedBox(width: 8),
                  _buildStatChip('Rebale', _allReceipts.where((r) => r.type == 'rebale').length, Colors.purple),
                  const SizedBox(width: 8),
                  _buildStatChip('Transport', _allReceipts.where((r) => r.type == 'transport').length, Colors.indigo),
                ],
              ),
            ),

          const SizedBox(height: 8),

          // Receipts List
          Expanded(
            child: _isLoading
                ? const Center(child: LoadingIndicator())
                : _filteredReceipts.isEmpty
                ? EmptyState(
              icon: Icons.receipt_long,
              title: 'No receipts found',
              subtitle: _searchQuery.isNotEmpty ? 'Try a different search term' : 'Receipts will appear here',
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
                  itemCount: receipt.itemCount,
                  onTap: () => _showReceiptDetails(receipt),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        '$label: $count',
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: color),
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

// 🔥 UPDATED RECEIPT ITEM WITH ITEM COUNT
class ReceiptItem {
  final String id;
  final String type;
  final String receiptNumber;
  final DateTime date;
  final double amount;
  final String? farmerName;
  final dynamic data;
  final int purchaseId;
  final int itemCount;

  ReceiptItem({
    required this.id,
    required this.type,
    required this.receiptNumber,
    required this.date,
    required this.amount,
    this.farmerName,
    this.data,
    this.purchaseId = 0,
    this.itemCount = 0,
  });
}

// 🔥 ENHANCED RECEIPT DETAILS SHEET WITH FULL ITEMS AND PRINTING
class ReceiptDetailsSheet extends StatefulWidget {
  final ReceiptItem receipt;
  final List<Crop> crops;
  final List<Grade> grades;

  const ReceiptDetailsSheet({
    super.key,
    required this.receipt,
    required this.crops,
    required this.grades,
  });

  @override
  State<ReceiptDetailsSheet> createState() => _ReceiptDetailsSheetState();
}

class _ReceiptDetailsSheetState extends State<ReceiptDetailsSheet> {
  final BaleRepository _baleRepository = BaleRepository();
  final RebaleRepository _rebaleRepository = RebaleRepository();
  final TransportRepository _transportRepository = TransportRepository();

  List<Bale> _bales = [];
  List<Rebale> _relatedRebales = [];
  bool _isLoadingItems = true;

  @override
  void initState() {
    super.initState();
    _loadRelatedItems();
  }

  Future<void> _loadRelatedItems() async {
    setState(() => _isLoadingItems = true);
    try {
      switch (widget.receipt.type) {
        case 'buying':
          if (widget.receipt.purchaseId > 0) {
            _bales = await _baleRepository.getBalesByPurchaseId(widget.receipt.purchaseId);
          }
          break;
        case 'rebale':
        // Data is already in receipt.data as List<Rebale>
          _relatedRebales = widget.receipt.data is List ? List<Rebale>.from(widget.receipt.data) : [];
          break;
        case 'transport':
          if (widget.receipt.data is Transport) {
            final transport = widget.receipt.data as Transport;
            try {
              _relatedRebales = await _transportRepository.getTransportRebales(transport.id!);
            } catch (e) {
              // Silent fail
            }
          }
          break;
      }
    } finally {
      setState(() => _isLoadingItems = false);
    }
  }

  Future<void> _printReceipt() async {
    final printingService = PrintingService();
    final r = widget.receipt;

    switch (r.type) {
      case 'buying':
        await _printBuyingReceipt(printingService);
        break;
      case 'rebale':
        await _printRebaleReceipt(printingService);
        break;
      case 'transport':
        await _printTransportReceipt(printingService);
        break;
    }
  }

  Future<void> _printBuyingReceipt(PrintingService ps) async {
    final purchase = widget.receipt.data as Purchase;
    final authProvider = context.read<AuthProvider>();
    final user = authProvider.currentUser;

    final headerInfo = {
      'Farmer': purchase.farmer?.fullName ?? 'N/A',
      'Farmer Code': purchase.farmer?.code ?? 'N/A',
      'Buyer': '${user?.firstName} ${user?.lastName}',
      'Date': _formatDateTime(widget.receipt.date),
    };

    final tableHeaders = ['SN', 'Bale Tag', 'Crop', 'Grade', 'Mass (kg)', 'Price', 'Total'];
    final tableRows = <List<String>>[];

    for (var i = 0; i < _bales.length; i++) {
      final b = _bales[i];
      final crop = widget.crops.firstWhere((c) => c.id == b.cropId, orElse: () => Crop(id: 0, name: 'N/A', code: ''));
      final grade = widget.grades.firstWhere((g) => g.id == b.gradeId, orElse: () => Grade(id: 0, name: 'N/A', code: ''));
      tableRows.add([
        '${i + 1}', b.baleTag, crop.name, grade.name,
        b.mass.toStringAsFixed(2), 'TZS ${b.price}',
        'TZS ${b.totalAmount.toStringAsFixed(0)}',
      ]);
    }

    final totalsLabels = [
      'Total Bales: ${_bales.length}',
      'Total Mass: ${purchase.totalMass.toStringAsFixed(2)} kg',
    ];
    final totalsValues = ['', 'TZS ${purchase.totalAmount.toStringAsFixed(0)}'];

    if (purchase.loanDeducted > 0) {
      totalsLabels.addAll(['Loan Deducted', 'Amount Paid']);
      totalsValues.addAll([
        'TZS ${purchase.loanDeducted.toStringAsFixed(0)}',
        'TZS ${purchase.amountPaid.toStringAsFixed(0)}',
      ]);
    }

    await ps.printA4Receipt(
      title: 'PURCHASE RECEIPT',
      receiptNumber: widget.receipt.receiptNumber,
      date: widget.receipt.date,
      headerInfo: [headerInfo],
      tableHeaders: tableHeaders,
      tableRows: tableRows,
      totalsLabels: totalsLabels,
      totalsValues: totalsValues,
      totalsRow:['','','','','']
    );
  }

  Future<void> _printRebaleReceipt(PrintingService ps) async {
    final rebales = widget.receipt.data is List ? List<Rebale>.from(widget.receipt.data) : <Rebale>[];
    final totalMass = rebales.fold(0.0, (sum, r) => sum + r.totalMass);
    final totalAmount = rebales.fold(0.0, (sum, r) => sum + r.totalAmount);

    final headerInfo = {
      'Receipt No': widget.receipt.receiptNumber,
      'Date': _formatDateTime(widget.receipt.date),
      'Processed by': '${context.read<AuthProvider>().currentUser?.firstName} ${context.read<AuthProvider>().currentUser?.lastName}',
    };

    final tableHeaders = ['SN', 'Rebale Tag', 'Crop', 'Grade', 'Mass (kg)', 'Price/kg', 'Total'];
    final tableRows = <List<String>>[];

    for (var i = 0; i < rebales.length; i++) {
      final r = rebales[i];
      final crop = widget.crops.firstWhere((c) => c.id == r.cropId, orElse: () => Crop(id: 0, name: 'N/A', code: ''));
      final grade = widget.grades.firstWhere((g) => g.id == r.gradeId, orElse: () => Grade(id: 0, name: 'N/A', code: ''));
      tableRows.add([
        '${i + 1}', r.rebaleTag, crop.name, grade.name,
        r.totalMass.toStringAsFixed(2), 'TZS ${r.price}',
        'TZS ${r.totalAmount.toStringAsFixed(0)}',
      ]);
    }

    await ps.printA4Receipt(
      title: 'REBALE RECEIPT',
      receiptNumber: widget.receipt.receiptNumber,
      date: widget.receipt.date,
      headerInfo: [headerInfo],
      tableHeaders: tableHeaders,
      tableRows: tableRows,
      totalsLabels: ['Total Rebales: ${rebales.length}', 'Total Mass: ${totalMass.toStringAsFixed(2)} kg'],
      totalsValues: ['', 'TZS ${totalAmount.toStringAsFixed(0)}'],
        totalsRow:['','','','','']
    );
  }

  Future<void> _printTransportReceipt(PrintingService ps) async {
    final transport = widget.receipt.data as Transport;

    final headerInfo = {
      'Driver': transport.driverName,
      'Phone': transport.driverPhone,
      'Truck Plate 1': transport.truckPlate1,
      'Truck Plate 2': transport.truckPlate2 ?? 'N/A',
      'Date': _formatDateTime(widget.receipt.date),
    };

    final tableHeaders = ['SN', 'Rebale Tag', 'Mass (kg)', 'Amount'];
    final tableRows = <List<String>>[];

    for (var i = 0; i < _relatedRebales.length; i++) {
      final r = _relatedRebales[i];
      tableRows.add([
        '${i + 1}', r.rebaleTag,
        r.totalMass.toStringAsFixed(2),
        'TZS ${r.totalAmount.toStringAsFixed(0)}',
      ]);
    }

    await ps.printA4Receipt(
      title: 'TRANSPORT RECEIPT',
      receiptNumber: widget.receipt.receiptNumber,
      date: widget.receipt.date,
      headerInfo: [headerInfo],
      tableHeaders: tableHeaders,
      tableRows: tableRows,
      totalsLabels: ['Total Rebales: ${_relatedRebales.length}', 'Total Mass: ${transport.totalMass.toStringAsFixed(2)} kg'],
      totalsValues: ['', 'TZS ${transport.totalAmount.toStringAsFixed(0)}'],
        totalsRow:['','','','','']
    );
  }

  String _formatDateTime(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final r = widget.receipt;

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getTypeColor(r.type).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    r.type.toUpperCase(),
                    style: TextStyle(
                      color: _getTypeColor(r.type),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  r.receiptNumber,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                Text(
                  _formatDateTime(r.date),
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                if (r.farmerName != null)
                  Text(
                    r.farmerName!,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                  ),
                if (r.itemCount > 0)
                  Text(
                    '${r.itemCount} items',
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                  ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: _isLoadingItems
                ? const Center(child: LoadingIndicator())
                : _buildReceiptContent(context, theme),
          ),

          // Bottom Actions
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
                    onPressed: _printReceipt,
                    icon: const Icon(Icons.print),
                    label: const Text('Print'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptContent(BuildContext context, ThemeData theme) {
    final r = widget.receipt;

    switch (r.type) {
      case 'buying':
        return _buildBuyingContent(theme);
      case 'rebale':
        return _buildRebaleContent(theme);
      case 'transport':
        return _buildTransportContent(theme);
      default:
        return const Center(child: Text('Receipt details not available'));
    }
  }

  // 🔥 BUYING RECEIPT - Shows all bales
  Widget _buildBuyingContent(ThemeData theme) {
    final purchase = widget.receipt.data as Purchase;
    final totalMass = _bales.fold(0.0, (sum, b) => sum + b.mass);

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        _buildInfoRow('Farmer', purchase.farmer?.fullName ?? 'N/A'),
        _buildInfoRow('Farmer Code', purchase.farmer?.code ?? 'N/A'),
        const Divider(height: 24),
        Text(
          'Bales (${_bales.length})',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),
        if (_bales.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(child: Text('No bales found for this purchase')),
          )
        else
          ..._bales.asMap().entries.map((entry) {
            final i = entry.key;
            final b = entry.value;
            final crop = widget.crops.firstWhere(
                  (c) => c.id == b.cropId,
              orElse: () => Crop(id: 0, name: 'N/A', code: ''),
            );
            final grade = widget.grades.firstWhere(
                  (g) => g.id == b.gradeId,
              orElse: () => Grade(id: 0, name: 'N/A', code: ''),
            );
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Text('${i + 1}'),
                ),
                title: Text(b.baleTag),
                subtitle: Text(
                  '${crop.name} - ${grade.name} | ${b.mass.toStringAsFixed(2)} kg @ TZS ${b.price}/kg',
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: Text(
                  'TZS ${b.totalAmount.toStringAsFixed(0)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            );
          }),
        const Divider(height: 24),
        _buildInfoRow('Total Mass', '${totalMass.toStringAsFixed(2)} kg'),
        _buildInfoRow('Total Amount', 'TZS ${purchase.totalAmount.toStringAsFixed(0)}'),
        if (purchase.loanDeducted > 0) ...[
          _buildInfoRow('Loan Deducted', 'TZS ${purchase.loanDeducted.toStringAsFixed(0)}'),
          _buildInfoRow('Amount Paid', 'TZS ${purchase.amountPaid.toStringAsFixed(0)}', isHighlighted: true),
        ],
      ],
    );
  }

  // 🔥 REBALE RECEIPT - Shows all rebales in the group
  Widget _buildRebaleContent(ThemeData theme) {
    final rebales = widget.receipt.data is List ? List<Rebale>.from(widget.receipt.data) : <Rebale>[];
    final totalMass = rebales.fold(0.0, (sum, r) => sum + r.totalMass);
    final totalAmount = rebales.fold(0.0, (sum, r) => sum + r.totalAmount);

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        if (rebales.isNotEmpty)
          _buildInfoRow('Processed by', 'User'),
        _buildInfoRow('Receipt No', widget.receipt.receiptNumber),
        const Divider(height: 24),
        Text(
          'Rebales (${rebales.length})',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),
        ...rebales.asMap().entries.map((entry) {
          final i = entry.key;
          final r = entry.value;
          final crop = widget.crops.firstWhere(
                (c) => c.id == r.cropId,
            orElse: () => Crop(id: 0, name: 'N/A', code: ''),
          );
          final grade = widget.grades.firstWhere(
                (g) => g.id == r.gradeId,
            orElse: () => Grade(id: 0, name: 'N/A', code: ''),
          );
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Text('${i + 1}'),
              ),
              title: Text(r.rebaleTag),
              subtitle: Text(
                '${crop.name} - ${grade.name} | ${r.totalMass.toStringAsFixed(2)} kg @ TZS ${r.price}/kg',
                style: const TextStyle(fontSize: 12),
              ),
              trailing: Text(
                'TZS ${r.totalAmount.toStringAsFixed(0)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          );
        }),
        const Divider(height: 24),
        _buildInfoRow('Total Rebales', rebales.length.toString()),
        _buildInfoRow('Total Mass', '${totalMass.toStringAsFixed(2)} kg'),
        _buildInfoRow('Total Amount', 'TZS ${totalAmount.toStringAsFixed(0)}', isHighlighted: true),
      ],
    );
  }

  // 🔥 TRANSPORT RECEIPT - Shows all loaded rebales
  Widget _buildTransportContent(ThemeData theme) {
    final transport = widget.receipt.data as Transport;

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        _buildInfoRow('Driver', transport.driverName),
        _buildInfoRow('Phone', transport.driverPhone),
        _buildInfoRow('Truck Plate', transport.truckPlate1),
        if (transport.truckPlate2 != null)
          _buildInfoRow('Trailer Plate', transport.truckPlate2!),
        _buildInfoRow('Status', transport.status.toUpperCase()),
        const Divider(height: 24),
        Text(
          'Loaded Rebales (${_relatedRebales.length})',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),
        if (_relatedRebales.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(child: Text('Loading rebales...')),
          )
        else
          ..._relatedRebales.asMap().entries.map((entry) {
            final i = entry.key;
            final r = entry.value;
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Text('${i + 1}'),
                ),
                title: Text(r.rebaleTag),
                subtitle: Text('${r.totalMass.toStringAsFixed(2)} kg'),
                trailing: Text(
                  'TZS ${r.totalAmount.toStringAsFixed(0)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            );
          }),
        const Divider(height: 24),
        _buildInfoRow('Total Mass', '${transport.totalMass.toStringAsFixed(2)} kg'),
        _buildInfoRow('Total Amount', 'TZS ${transport.totalAmount.toStringAsFixed(0)}', isHighlighted: true),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isHighlighted = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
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
}