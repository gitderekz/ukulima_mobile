// // // lib/screens/master_data/farmer_loans_screen.dart
// // import 'package:flutter/material.dart';
// // import 'package:provider/provider.dart';
// // import '../../l10n/app_localizations.dart';
// // import '../../providers/auth_provider.dart';
// // import '../../models/loan.dart';
// // import '../../models/farmer.dart';
// // import '../../repositories/loan_repository.dart';
// // import '../../repositories/farmer_repository.dart';
// // import '../../widgets/common/animated_app_bar.dart';
// // import '../../widgets/common/loading_indicator.dart';
// // import '../../widgets/common/empty_state.dart';
// //
// // class FarmerLoansScreen extends StatefulWidget {
// //   const FarmerLoansScreen({super.key});
// //
// //   @override
// //   State<FarmerLoansScreen> createState() => _FarmerLoansScreenState();
// // }
// //
// // class _FarmerLoansScreenState extends State<FarmerLoansScreen>
// //     with SingleTickerProviderStateMixin {
// //   final LoanRepository _loanRepository = LoanRepository();
// //   final FarmerRepository _farmerRepository = FarmerRepository();
// //
// //   late AnimationController _animationController;
// //
// //   List<FarmerLoan> _loans = [];
// //   Map<int, Farmer> _farmerCache = {};
// //   Map<int?, Loan> _loanTypeCache = {};
// //   bool _isLoading = true;
// //   String _filterStatus = 'all';
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     _animationController = AnimationController(
// //       vsync: this,
// //       duration: const Duration(milliseconds: 600),
// //     )..forward();
// //     _loadData();
// //   }
// //
// //   @override
// //   void dispose() {
// //     _animationController.dispose();
// //     super.dispose();
// //   }
// //
// //   Future<void> _loadData() async {
// //     setState(() => _isLoading = true);
// //
// //     try {
// //       // Load loan types
// //       final loanTypes = await _loanRepository.getLoanTypes();
// //       for (final lt in loanTypes) {
// //         _loanTypeCache[lt.id] = lt;
// //       }
// //
// //       // Load all farmer loans
// //       // This would need a getAllFarmerLoans method in repository
// //       _loans = [];
// //
// //       // Load farmer details for each loan
// //       for (final loan in _loans) {
// //         if (!_farmerCache.containsKey(loan.farmerId)) {
// //           final farmer = await _farmerRepository.getFarmerById(loan.farmerId);
// //           if (farmer != null) {
// //             _farmerCache[loan.farmerId] = farmer;
// //           }
// //         }
// //       }
// //     } catch (e) {
// //       _showSnackBar('Failed to load loans: $e', isError: true);
// //     } finally {
// //       setState(() => _isLoading = false);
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
// //   List<FarmerLoan> get _filteredLoans {
// //     if (_filterStatus == 'all') return _loans;
// //     return _loans.where((loan) => loan.status == _filterStatus).toList();
// //   }
// //
// //   double get _totalActiveDebt {
// //     return _loans
// //         .where((l) => l.status == 'active')
// //         .fold(0.0, (sum, l) => sum + l.remainingDebt);
// //   }
// //
// //   int get _activeLoansCount {
// //     return _loans.where((l) => l.status == 'active').length;
// //   }
// //
// //   int get _completedLoansCount {
// //     return _loans.where((l) => l.status == 'completed').length;
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     final theme = Theme.of(context);
// //     final l10n = AppLocalizations.of(context)!;
// //
// //     return Scaffold(
// //       appBar: AnimatedAppBar(
// //         title: 'Farmer Loans',
// //         actions: [
// //           IconButton(
// //             icon: const Icon(Icons.refresh),
// //             onPressed: _loadData,
// //           ),
// //         ],
// //       ),
// //       body: Column(
// //         children: [
// //           // Summary Cards
// //           Container(
// //             padding: const EdgeInsets.all(16),
// //             child: Row(
// //               children: [
// //                 Expanded(
// //                   child: _buildSummaryCard(
// //                     theme,
// //                     title: 'Active Loans',
// //                     value: _activeLoansCount.toString(),
// //                     color: Colors.orange,
// //                     icon: Icons.account_balance,
// //                   ),
// //                 ),
// //                 const SizedBox(width: 12),
// //                 Expanded(
// //                   child: _buildSummaryCard(
// //                     theme,
// //                     title: 'Total Debt',
// //                     value: 'TZS ${_totalActiveDebt.toStringAsFixed(0)}',
// //                     color: Colors.red,
// //                     icon: Icons.payments,
// //                   ),
// //                 ),
// //                 const SizedBox(width: 12),
// //                 Expanded(
// //                   child: _buildSummaryCard(
// //                     theme,
// //                     title: 'Completed',
// //                     value: _completedLoansCount.toString(),
// //                     color: Colors.green,
// //                     icon: Icons.check_circle,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //
// //           // Filter Chips
// //           Padding(
// //             padding: const EdgeInsets.symmetric(horizontal: 16),
// //             child: Row(
// //               children: [
// //                 _buildFilterChip('All', 'all'),
// //                 const SizedBox(width: 8),
// //                 _buildFilterChip('Active', 'active'),
// //                 const SizedBox(width: 8),
// //                 _buildFilterChip('Completed', 'completed'),
// //                 const SizedBox(width: 8),
// //                 _buildFilterChip('Defaulted', 'defaulted'),
// //               ],
// //             ),
// //           ),
// //
// //           const SizedBox(height: 16),
// //
// //           // Loans List
// //           Expanded(
// //             child: _isLoading
// //                 ? const Center(child: LoadingIndicator())
// //                 : _filteredLoans.isEmpty
// //                 ? EmptyState(
// //               icon: Icons.account_balance_outlined,
// //               title: 'No loans found',
// //               subtitle: _filterStatus != 'all'
// //                   ? 'No $_filterStatus loans'
// //                   : 'Loans will appear here once assigned',
// //             )
// //                 : ListView.builder(
// //               padding: const EdgeInsets.symmetric(horizontal: 16),
// //               itemCount: _filteredLoans.length,
// //               itemBuilder: (context, index) {
// //                 final loan = _filteredLoans[index];
// //                 return _buildLoanCard(loan, theme);
// //               },
// //             ),
// //           ),
// //         ],
// //       ),
// //       floatingActionButton: FloatingActionButton.extended(
// //         onPressed: () => Navigator.pushNamed(context, '/loan-assignment'),
// //         icon: const Icon(Icons.add),
// //         label: const Text('Assign Loan'),
// //       ),
// //     );
// //   }
// //
// //   Widget _buildSummaryCard(
// //       ThemeData theme, {
// //         required String title,
// //         required String value,
// //         required Color color,
// //         required IconData icon,
// //       }) {
// //     return Container(
// //       padding: const EdgeInsets.all(12),
// //       decoration: BoxDecoration(
// //         color: color.withOpacity(0.1),
// //         borderRadius: BorderRadius.circular(12),
// //         border: Border.all(color: color.withOpacity(0.3)),
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Icon(icon, color: color, size: 20),
// //           const SizedBox(height: 8),
// //           Text(
// //             value,
// //             style: TextStyle(
// //               fontSize: 16,
// //               fontWeight: FontWeight.bold,
// //               color: color,
// //             ),
// //           ),
// //           Text(
// //             title,
// //             style: TextStyle(
// //               fontSize: 11,
// //               color: color.withOpacity(0.8),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Widget _buildFilterChip(String label, String status) {
// //     final isSelected = _filterStatus == status;
// //
// //     return FilterChip(
// //       label: Text(label),
// //       selected: isSelected,
// //       onSelected: (_) {
// //         setState(() => _filterStatus = status);
// //       },
// //       backgroundColor: Colors.grey.shade100,
// //       selectedColor: Theme.of(context).colorScheme.primaryContainer,
// //       checkmarkColor: Theme.of(context).colorScheme.primary,
// //     );
// //   }
// //
// //   Widget _buildLoanCard(FarmerLoan loan, ThemeData theme) {
// //     final farmer = _farmerCache[loan.farmerId];
// //     final loanType = _loanTypeCache[loan.loanId];
// //     final progress = loan.totalAmount > 0
// //         ? (loan.totalAmount - loan.remainingDebt) / loan.totalAmount
// //         : 0.0;
// //
// //     return Card(
// //       margin: const EdgeInsets.only(bottom: 12),
// //       elevation: 0,
// //       shape: RoundedRectangleBorder(
// //         borderRadius: BorderRadius.circular(16),
// //         side: BorderSide(color: Colors.grey.shade200),
// //       ),
// //       child: Padding(
// //         padding: const EdgeInsets.all(16),
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             // Farmer Info
// //             Row(
// //               children: [
// //                 CircleAvatar(
// //                   radius: 20,
// //                   backgroundColor: theme.colorScheme.primary,
// //                   child: Text(
// //                     farmer?.firstName[0] ?? 'F',
// //                     style: const TextStyle(color: Colors.white),
// //                   ),
// //                 ),
// //                 const SizedBox(width: 12),
// //                 Expanded(
// //                   child: Column(
// //                     crossAxisAlignment: CrossAxisAlignment.start,
// //                     children: [
// //                       Text(
// //                         '${farmer?.firstName} ${farmer?.lastName}',
// //                         style: const TextStyle(
// //                           fontWeight: FontWeight.bold,
// //                           fontSize: 16,
// //                         ),
// //                       ),
// //                       Text(
// //                         farmer?.code ?? '',
// //                         style: TextStyle(
// //                           color: Colors.grey.shade600,
// //                           fontSize: 12,
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //                 Container(
// //                   padding: const EdgeInsets.symmetric(
// //                     horizontal: 10,
// //                     vertical: 4,
// //                   ),
// //                   decoration: BoxDecoration(
// //                     color: _getStatusColor(loan.status).withOpacity(0.1),
// //                     borderRadius: BorderRadius.circular(20),
// //                   ),
// //                   child: Text(
// //                     loan.status.toUpperCase(),
// //                     style: TextStyle(
// //                       fontSize: 11,
// //                       fontWeight: FontWeight.w600,
// //                       color: _getStatusColor(loan.status),
// //                     ),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //
// //             const SizedBox(height: 12),
// //
// //             // Loan Type
// //             Container(
// //               padding: const EdgeInsets.all(12),
// //               decoration: BoxDecoration(
// //                 color: Colors.grey.shade50,
// //                 borderRadius: BorderRadius.circular(12),
// //               ),
// //               child: Row(
// //                 children: [
// //                   Icon(
// //                     Icons.inventory,
// //                     size: 20,
// //                     color: Colors.grey.shade600,
// //                   ),
// //                   const SizedBox(width: 8),
// //                   Text(
// //                     loanType?.name ?? 'Loan',
// //                     style: const TextStyle(fontWeight: FontWeight.w500),
// //                   ),
// //                   const Spacer(),
// //                   Text(
// //                     '${loan.quantity} ${loanType?.unit ?? ''}',
// //                     style: TextStyle(color: Colors.grey.shade600),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //
// //             const SizedBox(height: 12),
// //
// //             // Progress Bar
// //             Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Row(
// //                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                   children: [
// //                     Text(
// //                       'Repayment Progress',
// //                       style: TextStyle(
// //                         fontSize: 12,
// //                         color: Colors.grey.shade600,
// //                       ),
// //                     ),
// //                     Text(
// //                       '${(progress * 100).toStringAsFixed(0)}%',
// //                       style: const TextStyle(
// //                         fontSize: 12,
// //                         fontWeight: FontWeight.bold,
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //                 const SizedBox(height: 6),
// //                 LinearProgressIndicator(
// //                   value: progress,
// //                   backgroundColor: Colors.grey.shade200,
// //                   valueColor: AlwaysStoppedAnimation(
// //                     progress >= 1 ? Colors.green : theme.colorScheme.primary,
// //                   ),
// //                   borderRadius: BorderRadius.circular(4),
// //                   minHeight: 8,
// //                 ),
// //               ],
// //             ),
// //
// //             const SizedBox(height: 12),
// //
// //             // Amount Details
// //             Row(
// //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //               children: [
// //                 Column(
// //                   crossAxisAlignment: CrossAxisAlignment.start,
// //                   children: [
// //                     Text(
// //                       'Total Amount',
// //                       style: TextStyle(
// //                         fontSize: 12,
// //                         color: Colors.grey.shade600,
// //                       ),
// //                     ),
// //                     Text(
// //                       'TZS ${loan.totalAmount.toStringAsFixed(0)}',
// //                       style: const TextStyle(
// //                         fontWeight: FontWeight.bold,
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //                 Column(
// //                   crossAxisAlignment: CrossAxisAlignment.end,
// //                   children: [
// //                     Text(
// //                       'Remaining',
// //                       style: TextStyle(
// //                         fontSize: 12,
// //                         color: Colors.grey.shade600,
// //                       ),
// //                     ),
// //                     Text(
// //                       'TZS ${loan.remainingDebt.toStringAsFixed(0)}',
// //                       style: TextStyle(
// //                         fontWeight: FontWeight.bold,
// //                         color: loan.remainingDebt > 0
// //                             ? Colors.orange.shade700
// //                             : Colors.green.shade700,
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ],
// //             ),
// //
// //             const SizedBox(height: 8),
// //
// //             // Date
// //             Row(
// //               children: [
// //                 Icon(Icons.calendar_today, size: 14, color: Colors.grey.shade500),
// //                 const SizedBox(width: 4),
// //                 Text(
// //                   'Issued: ${_formatDate(loan.issuedDate)}',
// //                   style: TextStyle(
// //                     fontSize: 12,
// //                     color: Colors.grey.shade500,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// //
// //   Color _getStatusColor(String status) {
// //     switch (status) {
// //       case 'active':
// //         return Colors.orange;
// //       case 'completed':
// //         return Colors.green;
// //       case 'defaulted':
// //         return Colors.red;
// //       default:
// //         return Colors.grey;
// //     }
// //   }
// //
// //   String _formatDate(DateTime date) {
// //     return '${date.day}/${date.month}/${date.year}';
// //   }
// // }
// // lib/screens/master_data/farmer_loans_screen.dart
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../../l10n/app_localizations.dart';
// import '../../providers/auth_provider.dart';
// import '../../models/loan.dart';
// import '../../models/farmer.dart';
// import '../../repositories/loan_repository.dart';
// import '../../repositories/farmer_repository.dart';
// import '../../widgets/common/animated_app_bar.dart';
// import '../../widgets/common/loading_indicator.dart';
// import '../../widgets/common/empty_state.dart';
//
// class FarmerLoansScreen extends StatefulWidget {
//   const FarmerLoansScreen({super.key});
//
//   @override
//   State<FarmerLoansScreen> createState() => _FarmerLoansScreenState();
// }
//
// class _FarmerLoansScreenState extends State<FarmerLoansScreen>
//     with SingleTickerProviderStateMixin {
//   final LoanRepository _loanRepository = LoanRepository();
//   final FarmerRepository _farmerRepository = FarmerRepository();
//
//   late AnimationController _animationController;
//
//   List<FarmerLoan> _loans = [];
//   Map<int, Farmer> _farmerCache = {};
//   Map<int?, Loan> _loanTypeCache = {};
//   bool _isLoading = true;
//   String _filterStatus = 'all';
//
//   @override
//   void initState() {
//     super.initState();
//     _animationController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 600),
//     )..forward();
//     _loadData();
//   }
//
//   @override
//   void dispose() {
//     _animationController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _loadData() async {
//     setState(() => _isLoading = true);
//
//     try {
//       // 🔥 Load loan types first
//       final loanTypes = await _loanRepository.getLoanTypes();
//       _loanTypeCache.clear();
//       for (final lt in loanTypes) {
//         _loanTypeCache[lt.id] = lt;
//       }
//
//       // 🔥 Load ALL farmer loans from database
//       _loans = await _loanRepository.getAllFarmerLoans();
//
//       // 🔥 Load farmer details for each unique farmer
//       final uniqueFarmerIds = _loans.map((l) => l.farmerId).toSet();
//       for (final farmerId in uniqueFarmerIds) {
//         if (!_farmerCache.containsKey(farmerId)) {
//           final farmer = await _farmerRepository.getFarmerById(farmerId);
//           if (farmer != null) {
//             _farmerCache[farmerId] = farmer;
//           }
//         }
//       }
//
//       print('📊 Loaded ${_loans.length} farmer loans across ${_farmerCache.length} farmers');
//     } catch (e) {
//       _showSnackBar('Failed to load loans: $e', isError: true);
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
//   List<FarmerLoan> get _filteredLoans {
//     if (_filterStatus == 'all') return _loans;
//     return _loans.where((loan) => loan.status == _filterStatus).toList();
//   }
//
//   double get _totalActiveDebt {
//     return _loans
//         .where((l) => l.status == 'active')
//         .fold(0.0, (sum, l) => sum + l.remainingDebt);
//   }
//
//   int get _activeLoansCount => _loans.where((l) => l.status == 'active').length;
//   int get _completedLoansCount => _loans.where((l) => l.status == 'completed').length;
//   int get _defaultedLoansCount => _loans.where((l) => l.status == 'defaulted').length;
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final l10n = AppLocalizations.of(context)!;
//
//     return Scaffold(
//       appBar: AnimatedAppBar(
//         title: 'Farmer Loans',
//         actions: [
//           IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData),
//         ],
//       ),
//       body: Column(
//         children: [
//           // Summary Cards
//           Container(
//             padding: const EdgeInsets.all(16),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: _buildSummaryCard(theme, title: 'Active', value: _activeLoansCount.toString(),
//                       color: Colors.orange, icon: Icons.account_balance),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: _buildSummaryCard(theme, title: 'Total Debt',
//                       value: 'TZS ${_totalActiveDebt.toStringAsFixed(0)}', color: Colors.red, icon: Icons.payments),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: _buildSummaryCard(theme, title: 'Completed',
//                       value: _completedLoansCount.toString(), color: Colors.green, icon: Icons.check_circle),
//                 ),
//               ],
//             ),
//           ),
//
//           // Filter Chips
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 16),
//             child: Row(
//               children: [
//                 _buildFilterChip('All (${_loans.length})', 'all'),
//                 const SizedBox(width: 8),
//                 _buildFilterChip('Active ($_activeLoansCount)', 'active'),
//                 const SizedBox(width: 8),
//                 _buildFilterChip('Completed ($_completedLoansCount)', 'completed'),
//                 const SizedBox(width: 8),
//                 _buildFilterChip('Defaulted ($_defaultedLoansCount)', 'defaulted'),
//               ],
//             ),
//           ),
//
//           const SizedBox(height: 16),
//
//           // Loans List
//           Expanded(
//             child: _isLoading
//                 ? const Center(child: LoadingIndicator())
//                 : _filteredLoans.isEmpty
//                 ? EmptyState(
//               icon: Icons.account_balance_outlined,
//               title: 'No loans found',
//               subtitle: _filterStatus != 'all'
//                   ? 'No $_filterStatus loans'
//                   : 'Loans will appear here once assigned',
//             )
//                 : ListView.builder(
//               padding: const EdgeInsets.symmetric(horizontal: 16),
//               itemCount: _filteredLoans.length,
//               itemBuilder: (context, index) {
//                 final loan = _filteredLoans[index];
//                 return _buildLoanCard(loan, theme);
//               },
//             ),
//           ),
//         ],
//       ),
//       floatingActionButton: FloatingActionButton.extended(
//         onPressed: () => Navigator.pushNamed(context, '/loan-assignment'),
//         icon: const Icon(Icons.add),
//         label: const Text('Assign Loan'),
//       ),
//     );
//   }
//
//   Widget _buildSummaryCard(ThemeData theme, {
//     required String title, required String value,
//     required Color color, required IconData icon,
//   }) {
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: color.withOpacity(0.3)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Icon(icon, color: color, size: 20),
//           const SizedBox(height: 8),
//           Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
//           Text(title, style: TextStyle(fontSize: 11, color: color.withOpacity(0.8))),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildFilterChip(String label, String status) {
//     final isSelected = _filterStatus == status;
//     return FilterChip(
//       label: Text(label, style: const TextStyle(fontSize: 12)),
//       selected: isSelected,
//       onSelected: (_) => setState(() => _filterStatus = status),
//       backgroundColor: Colors.grey.shade100,
//       selectedColor: Theme.of(context).colorScheme.primaryContainer,
//       checkmarkColor: Theme.of(context).colorScheme.primary,
//     );
//   }
//
//   Widget _buildLoanCard(FarmerLoan loan, ThemeData theme) {
//     final farmer = _farmerCache[loan.farmerId];
//     final loanType = _loanTypeCache[loan.loanId];
//     final progress = loan.totalAmount > 0
//         ? ((loan.totalAmount - loan.remainingDebt) / loan.totalAmount).clamp(0.0, 1.0)
//         : 0.0;
//
//     return Card(
//       margin: const EdgeInsets.only(bottom: 12),
//       elevation: 0,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(16),
//         side: BorderSide(color: Colors.grey.shade200),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Farmer Info Row
//             Row(
//               children: [
//                 CircleAvatar(
//                   radius: 20,
//                   backgroundColor: theme.colorScheme.primary,
//                   child: Text(
//                     farmer?.firstName.isNotEmpty == true ? farmer!.firstName[0] : 'F',
//                     style: const TextStyle(color: Colors.white),
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         '${farmer?.firstName ?? 'Unknown'} ${farmer?.lastName ?? ''}',
//                         style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//                       ),
//                       Text(farmer?.code ?? '', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
//                     ],
//                   ),
//                 ),
//                 Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//                   decoration: BoxDecoration(
//                     color: _getStatusColor(loan.status).withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: Text(
//                     loan.status.toUpperCase(),
//                     style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _getStatusColor(loan.status)),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 12),
//
//             // Loan Type & Quantity
//             Container(
//               padding: const EdgeInsets.all(12),
//               decoration: BoxDecoration(
//                 color: theme.colorScheme.surfaceVariant,
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: Row(
//                 children: [
//                   Icon(Icons.inventory, size: 20, color: Colors.grey.shade600),
//                   const SizedBox(width: 8),
//                   Expanded(
//                     child: Text(
//                       loanType?.name ?? 'Loan #${loan.loanId}',
//                       style: const TextStyle(fontWeight: FontWeight.w500),
//                     ),
//                   ),
//                   Text(
//                     '${loan.quantity.toStringAsFixed(0)} ${loanType?.unit ?? 'units'}',
//                     style: TextStyle(color: Colors.grey.shade600),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 12),
//
//             // Progress Bar
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text('Repayment Progress', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
//                     Text('${(progress * 100).toStringAsFixed(0)}%',
//                         style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
//                   ],
//                 ),
//                 const SizedBox(height: 6),
//                 ClipRRect(
//                   borderRadius: BorderRadius.circular(4),
//                   child: LinearProgressIndicator(
//                     value: progress,
//                     backgroundColor: Colors.grey.shade200,
//                     valueColor: AlwaysStoppedAnimation(
//                       progress >= 1 ? Colors.green : theme.colorScheme.primary,
//                     ),
//                     minHeight: 8,
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 12),
//
//             // Amount Details
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//                   Text('Total Amount', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
//                   Text('TZS ${loan.totalAmount.toStringAsFixed(0)}',
//                       style: const TextStyle(fontWeight: FontWeight.bold)),
//                 ]),
//                 Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
//                   Text('Remaining', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
//                   Text('TZS ${loan.remainingDebt.toStringAsFixed(0)}',
//                       style: TextStyle(
//                           fontWeight: FontWeight.bold,
//                           color: loan.remainingDebt > 0 ? Colors.orange.shade700 : Colors.green.shade700)),
//                 ]),
//               ],
//             ),
//             const SizedBox(height: 8),
//
//             // Date & Loan ID
//             Row(
//               children: [
//                 Icon(Icons.calendar_today, size: 14, color: Colors.grey.shade500),
//                 const SizedBox(width: 4),
//                 Text('Issued: ${_formatDate(loan.issuedDate)}',
//                     style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
//                 const Spacer(),
//                 Text('ID: ${loan.id}',
//                     style: TextStyle(fontSize: 11, color: Colors.grey.shade400)),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Color _getStatusColor(String status) {
//     switch (status) {
//       case 'active': return Colors.orange;
//       case 'completed': return Colors.green;
//       case 'defaulted': return Colors.red;
//       default: return Colors.grey;
//     }
//   }
//
//   String _formatDate(DateTime date) {
//     return '${date.day}/${date.month}/${date.year}';
//   }
// }
// lib/screens/master_data/farmer_loans_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../models/loan.dart';
import '../../models/farmer.dart';
import '../../repositories/loan_repository.dart';
import '../../repositories/farmer_repository.dart';
import '../../widgets/common/animated_app_bar.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/empty_state.dart';

class FarmerLoansScreen extends StatefulWidget {
  const FarmerLoansScreen({super.key});

  @override
  State<FarmerLoansScreen> createState() => _FarmerLoansScreenState();
}

class _FarmerLoansScreenState extends State<FarmerLoansScreen>
    with SingleTickerProviderStateMixin {
  final LoanRepository _loanRepository = LoanRepository();
  final FarmerRepository _farmerRepository = FarmerRepository();

  late AnimationController _animationController;
  final TextEditingController _searchController = TextEditingController();

  List<FarmerLoan> _loans = [];
  List<FarmerLoan> _filteredLoans = [];  // 🔥 For search results
  Map<int, Farmer> _farmerCache = {};
  Map<int?, Loan> _loanTypeCache = {};
  bool _isLoading = true;
  String _filterStatus = 'all';
  String _searchQuery = '';
  bool _showSearch = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _loadData();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      // Load loan types
      final loanTypes = await _loanRepository.getLoanTypes();
      _loanTypeCache.clear();
      for (final lt in loanTypes) {
        _loanTypeCache[lt.id] = lt;
      }

      // Load ALL farmer loans
      _loans = await _loanRepository.getAllFarmerLoans();

      // Load farmer details for each unique farmer
      final uniqueFarmerIds = _loans.map((l) => l.farmerId).toSet();
      for (final farmerId in uniqueFarmerIds) {
        if (!_farmerCache.containsKey(farmerId)) {
          final farmer = await _farmerRepository.getFarmerById(farmerId);
          if (farmer != null) {
            _farmerCache[farmerId] = farmer;
          }
        }
      }

      // Apply current filters
      _applyFiltersAndSearch();

      print('📊 Loaded ${_loans.length} farmer loans across ${_farmerCache.length} farmers');
    } catch (e) {
      _showSnackBar('Failed to load loans: $e', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // 🔥 Apply both status filter and search query
  void _applyFiltersAndSearch() {
    var results = _loans;

    // Filter by status
    if (_filterStatus != 'all') {
      results = results.where((loan) => loan.status == _filterStatus).toList();
    }

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      results = results.where((loan) {
        final farmer = _farmerCache[loan.farmerId];
        final loanType = _loanTypeCache[loan.loanId];
        final farmerName = '${farmer?.firstName ?? ''} ${farmer?.lastName ?? ''}'.toLowerCase();
        final farmerCode = (farmer?.code ?? '').toLowerCase();
        final loanName = (loanType?.name ?? '').toLowerCase();
        final loanIdStr = loan.id.toString();
        final amountStr = loan.totalAmount.toString();

        return farmerName.contains(query) ||
            farmerCode.contains(query) ||
            loanName.contains(query) ||
            loanIdStr.contains(query) ||
            amountStr.contains(query);
      }).toList();
    }

    _filteredLoans = results;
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

  double get _totalActiveDebt {
    return _loans
        .where((l) => l.status == 'active')
        .fold(0.0, (sum, l) => sum + l.remainingDebt);
  }

  int get _activeLoansCount => _loans.where((l) => l.status == 'active').length;
  int get _completedLoansCount => _loans.where((l) => l.status == 'completed').length;
  int get _defaultedLoansCount => _loans.where((l) => l.status == 'defaulted').length;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AnimatedAppBar(
        title: _showSearch ? 'null' : 'Farmer Loans',
        actions: [
          // 🔥 Search toggle button
          IconButton(
            icon: Icon(_showSearch ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _showSearch = !_showSearch;
                if (!_showSearch) {
                  _searchController.clear();
                  _searchQuery = '';
                  _applyFiltersAndSearch();
                }
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: Column(
        children: [
          // Summary Cards
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(theme, title: 'Active', value: _activeLoansCount.toString(),
                      color: Colors.orange, icon: Icons.account_balance),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSummaryCard(theme, title: 'Total Debt',
                      value: 'TZS ${_totalActiveDebt.toStringAsFixed(0)}', color: Colors.red, icon: Icons.payments),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSummaryCard(theme, title: 'Completed',
                      value: _completedLoansCount.toString(), color: Colors.green, icon: Icons.check_circle),
                ),
              ],
            ),
          ),

          // Filter Chips
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _buildFilterChip('All (${_loans.length})', 'all'),
                const SizedBox(width: 8),
                _buildFilterChip('Active ($_activeLoansCount)', 'active'),
                const SizedBox(width: 8),
                _buildFilterChip('Completed ($_completedLoansCount)', 'completed'),
                const SizedBox(width: 8),
                _buildFilterChip('Defaulted ($_defaultedLoansCount)', 'defaulted'),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // 🔥 Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by farmer name, code, loan type, ID, amount...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                      _applyFiltersAndSearch();
                    });
                  },
                )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: theme.cardColor,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                  _applyFiltersAndSearch();
                });
              },
            ),
          ),

          // 🔥 Search Results Count
          if (_searchQuery.isNotEmpty || _filterStatus != 'all')
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Text(
                    '${_filteredLoans.length} result${_filteredLoans.length == 1 ? '' : 's'}',
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                  ),
                  if (_searchQuery.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Text(
                      'for "$_searchQuery"',
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade500, fontStyle: FontStyle.italic),
                    ),
                  ],
                  const Spacer(),
                  if (_filterStatus != 'all')
                    Text(
                      'Filtered by $_filterStatus',
                      style: TextStyle(fontSize: 12, color: theme.colorScheme.primary),
                    ),
                ],
              ),
            ),

          const SizedBox(height: 4),

          // Loans List
          Expanded(
            child: _isLoading
                ? const Center(child: LoadingIndicator())
                : _filteredLoans.isEmpty
                ? EmptyState(
              icon: _searchQuery.isNotEmpty
                  ? Icons.search_off
                  : Icons.account_balance_outlined,
              title: _searchQuery.isNotEmpty
                  ? 'No matching loans'
                  : 'No loans found',
              subtitle: _searchQuery.isNotEmpty
                  ? 'Try a different search term'
                  : _filterStatus != 'all'
                  ? 'No $_filterStatus loans'
                  : 'Loans will appear here once assigned',
            )
                : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filteredLoans.length,
              itemBuilder: (context, index) {
                final loan = _filteredLoans[index];
                return _buildLoanCard(loan, theme);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/loan-assignment'),
        icon: const Icon(Icons.add),
        label: const Text('Assign Loan'),
      ),
    );
  }

  Widget _buildSummaryCard(ThemeData theme, {
    required String title, required String value,
    required Color color, required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
          Text(title, style: TextStyle(fontSize: 11, color: color.withOpacity(0.8))),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String status) {
    final isSelected = _filterStatus == status;
    return FilterChip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      selected: isSelected,
      onSelected: (_) {
        setState(() {
          _filterStatus = isSelected ? 'all' : status;
          _applyFiltersAndSearch();
        });
      },
      backgroundColor: Colors.grey.shade100,
      selectedColor: Theme.of(context).colorScheme.primaryContainer,
      checkmarkColor: Theme.of(context).colorScheme.primary,
    );
  }

  Widget _buildLoanCard(FarmerLoan loan, ThemeData theme) {
    final farmer = _farmerCache[loan.farmerId];
    final loanType = _loanTypeCache[loan.loanId];
    final progress = loan.totalAmount > 0
        ? ((loan.totalAmount - loan.remainingDebt) / loan.totalAmount).clamp(0.0, 1.0)
        : 0.0;

    // 🔥 Highlight matching text if searching
    final farmerName = '${farmer?.firstName ?? 'Unknown'} ${farmer?.lastName ?? ''}';
    final farmerCode = farmer?.code ?? '';
    final loanName = loanType?.name ?? 'Loan #${loan.loanId}';
    final showHighlight = _searchQuery.isNotEmpty;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: showHighlight ? theme.colorScheme.primary.withOpacity(0.3) : Colors.grey.shade200,
          width: showHighlight ? 1.5 : 0.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Farmer Info Row
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: theme.colorScheme.primary,
                  child: Text(
                    farmer?.firstName.isNotEmpty == true ? farmer!.firstName[0] : 'F',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        farmerName,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text(farmerCode, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(loan.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    loan.status.toUpperCase(),
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _getStatusColor(loan.status)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Loan Type & Quantity
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.inventory, size: 20, color: Colors.grey.shade600),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(loanName, style: const TextStyle(fontWeight: FontWeight.w500)),
                  ),
                  Text(
                    '${loan.quantity.toStringAsFixed(0)} ${loanType?.unit ?? 'units'}',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Progress Bar
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Repayment', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                    Text('${(progress * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation(
                      progress >= 1 ? Colors.green : theme.colorScheme.primary,
                    ),
                    minHeight: 8,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Amount Details
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Amount', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                  Text('TZS ${loan.totalAmount.toStringAsFixed(0)}',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ]),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text('Remaining', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                  Text('TZS ${loan.remainingDebt.toStringAsFixed(0)}',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: loan.remainingDebt > 0 ? Colors.orange.shade700 : Colors.green.shade700)),
                ]),
              ],
            ),
            const SizedBox(height: 8),

            // Date & ID
            Row(
              children: [
                Icon(Icons.calendar_today, size: 14, color: Colors.grey.shade500),
                const SizedBox(width: 4),
                Text('Issued: ${_formatDate(loan.issuedDate)}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text('ID: ${loan.id}',
                      style: TextStyle(fontSize: 10, color: Colors.grey.shade500)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'active': return Colors.orange;
      case 'completed': return Colors.green;
      case 'defaulted': return Colors.red;
      default: return Colors.grey;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}