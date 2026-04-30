// // lib/screens/operations/loan_assignment_screen.dart
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:ukulima_mobile_v1/config/app_config.dart';
// import 'package:ukulima_mobile_v1/core/services/printing_service.dart';
// import 'package:ukulima_mobile_v1/models/user.dart';
// import '../../l10n/app_localizations.dart';
// import '../../providers/auth_provider.dart';
// import '../../providers/sync_provider.dart';
// import '../../models/farmer.dart';
// import '../../models/loan.dart';
// import '../../repositories/loan_repository.dart';
// import '../../repositories/farmer_repository.dart';
// import '../../widgets/common/animated_app_bar.dart';
// import '../../widgets/common/loading_indicator.dart';
// import '../../widgets/forms/searchable_dropdown.dart';
// import '../../widgets/forms/numeric_input.dart';
//
// class LoanAssignmentScreen extends StatefulWidget {
//   const LoanAssignmentScreen({super.key});
//
//   @override
//   State<LoanAssignmentScreen> createState() => _LoanAssignmentScreenState();
// }
//
// class _LoanAssignmentScreenState extends State<LoanAssignmentScreen>
//     with SingleTickerProviderStateMixin {
//   final LoanRepository _loanRepository = LoanRepository();
//   final FarmerRepository _farmerRepository = FarmerRepository();
//
//   late AnimationController _animationController;
//
//   Farmer? _selectedFarmer;
//   List<Loan> _loanTypes = [];
//   final Map<int, double> _loanQuantities = {};
//
//   bool _isLoading = true;
//   bool _isSubmitting = false;
//   double _totalAmount = 0;
//
//   @override
//   void initState() {
//     super.initState();
//     _animationController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 600),
//     )..forward();
//     _loadLoanTypes();
//   }
//
//   @override
//   void dispose() {
//     _animationController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _loadLoanTypes() async {
//     setState(() => _isLoading = true);
//
//     try {
//       final loanTypes = await _loanRepository.getLoanTypes();
//       setState(() {
//         _loanTypes = loanTypes;
//         for (final loan in loanTypes) {
//           _loanQuantities[loan.id!] = 0;
//         }
//       });
//     } catch (e) {
//       _showSnackBar('Failed to load loan types: $e', isError: true);
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }
//
//   Future<List<Farmer>> _searchFarmers(String query) async {
//     final authProvider = context.read<AuthProvider>();
//     final locationId = authProvider.currentUser?.locationId;
//
//     return await _farmerRepository.searchFarmers(query, locationId: locationId);
//   }
//
//   void _updateQuantity(int loanId, double quantity) {
//     setState(() {
//       _loanQuantities[loanId] = quantity;
//       _calculateTotal();
//     });
//   }
//
//   void _calculateTotal() {
//     double total = 0;
//     for (final loan in _loanTypes) {
//       total += (_loanQuantities[loan.id] ?? 0) * loan.price;
//     }
//     setState(() => _totalAmount = total);
//   }
//
//   Future<void> _assignLoans() async {
//     if (_selectedFarmer == null) {
//       _showSnackBar('Please select a farmer');
//       return;
//     }
//
//     final hasQuantity = _loanQuantities.values.any((q) => q > 0);
//     if (!hasQuantity) {
//       _showSnackBar('Please enter at least one loan quantity');
//       return;
//     }
//
//     setState(() => _isSubmitting = true);
//
//     try {
//       for (final entry in _loanQuantities.entries) {
//         if (entry.value > 0) {
//           final farmerLoan = FarmerLoan(
//             id: 0,
//             farmerId: _selectedFarmer!.id!,
//             loanId: entry.key,
//             quantity: entry.value,
//             totalAmount: entry.value * _loanTypes.firstWhere((l) => l.id == entry.key).price,
//             remainingDebt: entry.value * _loanTypes.firstWhere((l) => l.id == entry.key).price,
//             issuedDate: DateTime.now(),
//             status: 'active',
//             createdAt: DateTime.now(),
//             updatedAt: DateTime.now(),
//             deviceId: AppConfig.deviceId,
//           );
//
//           await _loanRepository.assignLoan(farmerLoan);
//         }
//       }
//
//       // Trigger sync
//       context.read<SyncProvider>().markPendingSync();
//
//       _showReceipt();
//
//       // Reset form
//       setState(() {
//         _selectedFarmer = null;
//         for (final loan in _loanTypes) {
//           _loanQuantities[loan.id!] = 0;
//         }
//         _totalAmount = 0;
//       });
//
//       _showSnackBar('Loans assigned successfully');
//     } catch (e) {
//       _showSnackBar('Failed to assign loans: $e', isError: true);
//     } finally {
//       setState(() => _isSubmitting = false);
//     }
//   }
//
//   void _showReceipt() {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (context) => LoanReceiptSheet(
//         farmer: _selectedFarmer!,
//         loans: _loanTypes
//             .where((l) => (_loanQuantities[l.id] ?? 0) > 0)
//             .map((l) => {
//           'loan': l,
//           'quantity': _loanQuantities[l.id]!,
//           'amount': _loanQuantities[l.id]! * l.price,
//         })
//             .toList(),
//         totalAmount: _totalAmount,
//       ),
//     );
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
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final l10n = AppLocalizations.of(context)!;
//     final authProvider = context.watch<AuthProvider>();
//
//     return Scaffold(
//       appBar: AnimatedAppBar(
//         title: l10n.loanAssignment,
//       ),
//       body: _isLoading
//           ? const Center(child: LoadingIndicator())
//           : SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Officer Info
//             _buildOfficerCard(theme, authProvider.currentUser),
//             const SizedBox(height: 20),
//
//             // Farmer Selection
//             Text(
//               'Select Farmer',
//               style: theme.textTheme.titleMedium?.copyWith(
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             const SizedBox(height: 12),
//             SearchableDropdown<Farmer>(
//               hintText: 'Search farmer by name or code',
//               onSearch: _searchFarmers,
//               onSelected: (farmer) {
//                 setState(() => _selectedFarmer = farmer);
//               },
//               itemBuilder: (farmer) => ListTile(
//                 leading: CircleAvatar(
//                   backgroundColor: theme.colorScheme.primaryContainer,
//                   child: Text(farmer.firstName[0]),
//                 ),
//                 title: Text('${farmer.firstName} ${farmer.lastName}'),
//                 subtitle: Text('${farmer.code} • Debt: TZS ${farmer.totalDebt.toStringAsFixed(0)}'),
//               ),
//               displayValue: (farmer) => '${farmer.firstName} ${farmer.lastName} (${farmer.code})',
//             ),
//
//             if (_selectedFarmer != null) ...[
//               const SizedBox(height: 12),
//               _buildSelectedFarmerCard(theme),
//             ],
//
//             const SizedBox(height: 24),
//
//             // Loan Types
//             if (_selectedFarmer != null) ...[
//               Text(
//                 'Select Loans',
//                 style: theme.textTheme.titleMedium?.copyWith(
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               const SizedBox(height: 12),
//               ..._loanTypes.map((loan) => _buildLoanInput(loan, theme)),
//
//               const SizedBox(height: 20),
//
//               // Total Amount
//               Container(
//                 padding: const EdgeInsets.all(20),
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     colors: [
//                       theme.colorScheme.primaryContainer.withOpacity(0.5),
//                       theme.colorScheme.secondaryContainer.withOpacity(0.3),
//                     ],
//                   ),
//                   borderRadius: BorderRadius.circular(16),
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       'Total Loan Amount',
//                       style: TextStyle(
//                         fontSize: 16,
//                         color: theme.colorScheme.onPrimaryContainer,
//                       ),
//                     ),
//                     Text(
//                       'TZS ${_totalAmount.toStringAsFixed(0)}',
//                       style: TextStyle(
//                         fontSize: 24,
//                         fontWeight: FontWeight.bold,
//                         color: theme.colorScheme.onPrimaryContainer,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//
//               const SizedBox(height: 24),
//
//               // Submit Button
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: _isSubmitting ? null : _assignLoans,
//                   style: ElevatedButton.styleFrom(
//                     padding: const EdgeInsets.symmetric(vertical: 16),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                   ),
//                   child: _isSubmitting
//                       ? const LoadingIndicator()
//                       : Text(
//                     'Assign Loans',
//                     style: const TextStyle(fontSize: 16),
//                   ),
//                 ),
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildOfficerCard(ThemeData theme, User? user) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: theme.colorScheme.primaryContainer.withOpacity(0.3),
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(
//           color: theme.colorScheme.primary.withOpacity(0.2),
//         ),
//       ),
//       child: Row(
//         children: [
//           CircleAvatar(
//             radius: 24,
//             backgroundColor: theme.colorScheme.primary,
//             child: Text(
//               user?.firstName[0] ?? 'O',
//               style: const TextStyle(
//                 fontSize: 20,
//                 color: Colors.white,
//               ),
//             ),
//           ),
//           const SizedBox(width: 16),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   '${user?.firstName} ${user?.lastName}',
//                   style: const TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 16,
//                   ),
//                 ),
//                 Text(
//                   'Extension Officer • ${user?.code}',
//                   style: TextStyle(
//                     color: Colors.grey.shade600,
//                     fontSize: 13,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//             decoration: BoxDecoration(
//               color: theme.colorScheme.primary,
//               borderRadius: BorderRadius.circular(20),
//             ),
//             child: const Text(
//               'Active',
//               style: TextStyle(
//                 color: Colors.white,
//                 fontSize: 12,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildSelectedFarmerCard(ThemeData theme) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.green.shade50,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.green.shade200),
//       ),
//       child: Row(
//         children: [
//           Icon(Icons.check_circle, color: Colors.green.shade600),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   '${_selectedFarmer!.firstName} ${_selectedFarmer!.lastName}',
//                   style: const TextStyle(fontWeight: FontWeight.bold),
//                 ),
//                 Text(
//                   'Current Debt: TZS ${_selectedFarmer!.totalDebt.toStringAsFixed(0)}',
//                   style: TextStyle(
//                     color: _selectedFarmer!.totalDebt > 0
//                         ? Colors.orange.shade700
//                         : Colors.green.shade700,
//                     fontSize: 13,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           TextButton(
//             onPressed: () => setState(() => _selectedFarmer = null),
//             child: const Text('Change'),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildLoanInput(Loan loan, ThemeData theme) {
//     final quantity = _loanQuantities[loan.id] ?? 0;
//     final amount = quantity * loan.price;
//
//     return Container(
//       margin: const EdgeInsets.only(bottom: 12),
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: theme.cardColor,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.grey.shade200),
//       ),
//       child: Column(
//         children: [
//           Row(
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(10),
//                 decoration: BoxDecoration(
//                   color: theme.colorScheme.primary.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: Icon(
//                   Icons.inventory,
//                   color: theme.colorScheme.primary,
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       loan.name,
//                       style: const TextStyle(
//                         fontWeight: FontWeight.bold,
//                         fontSize: 16,
//                       ),
//                     ),
//                     Text(
//                       'TZS ${loan.price.toStringAsFixed(0)} / ${loan.unit}',
//                       style: TextStyle(
//                         color: Colors.grey.shade600,
//                         fontSize: 13,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           Row(
//             children: [
//               Expanded(
//                 child: NumericInput(
//                   label: 'Quantity (${loan.unit})',
//                   initialValue: quantity,
//                   min: 0,
//                   max: 10000,
//                   onChanged: (value) => _updateQuantity(loan.id!, value),
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//                 decoration: BoxDecoration(
//                   color: theme.colorScheme.surfaceVariant,
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.end,
//                   children: [
//                     Text(
//                       'Amount',
//                       style: TextStyle(
//                         fontSize: 11,
//                         color: Colors.grey.shade600,
//                       ),
//                     ),
//                     Text(
//                       'TZS ${amount.toStringAsFixed(0)}',
//                       style: const TextStyle(
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class LoanReceiptSheet extends StatelessWidget {
//   final Farmer farmer;
//   final List<Map<String, dynamic>> loans;
//   final double totalAmount;
//
//   const LoanReceiptSheet({
//     super.key,
//     required this.farmer,
//     required this.loans,
//     required this.totalAmount,
//   });
//
//   Future<void> _printReceipt(BuildContext context) async {
//     final printingService = PrintingService();
//
//     final items = loans.map((item) {
//       final loan = item['loan'] as Loan;
//       return {
//         'name': loan.name,
//         'quantity': '${item['quantity']} ${loan.unit}',
//         'amount': item['amount'],
//       };
//     }).toList();
//
//     await printingService.printReceipt(
//       context: context,
//       title: 'LOAN ASSIGNMENT RECEIPT',
//       data: {
//         'Farmer': '${farmer.firstName} ${farmer.lastName}',
//         'Farmer Code': farmer.code ?? 'N/A',
//         'Phone': farmer.phone ?? 'N/A',
//       },
//       items: items,
//       totalAmount: totalAmount,
//       receiptNumber: 'LOAN-${DateTime.now().millisecondsSinceEpoch}',
//     );
//   }
//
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
//           Padding(
//             padding: const EdgeInsets.all(20),
//             child: Column(
//               children: [
//                 const Icon(
//                   Icons.check_circle,
//                   size: 60,
//                   color: Colors.green,
//                 ),
//                 const SizedBox(height: 12),
//                 const Text(
//                   'Loans Assigned Successfully!',
//                   style: TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 Text(
//                   '${farmer.firstName} ${farmer.lastName}',
//                   style: TextStyle(
//                     color: Colors.grey.shade600,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Expanded(
//             child: ListView.builder(
//               padding: const EdgeInsets.symmetric(horizontal: 20),
//               itemCount: loans.length,
//               itemBuilder: (context, index) {
//                 final item = loans[index];
//                 final loan = item['loan'] as Loan;
//                 final quantity = item['quantity'] as double;
//                 final amount = item['amount'] as double;
//
//                 return Card(
//                   margin: const EdgeInsets.only(bottom: 8),
//                   child: ListTile(
//                     leading: CircleAvatar(
//                       backgroundColor: theme.colorScheme.primaryContainer,
//                       child: Text('${index + 1}'),
//                     ),
//                     title: Text(loan.name),
//                     subtitle: Text('$quantity ${loan.unit}'),
//                     trailing: Text(
//                       'TZS ${amount.toStringAsFixed(0)}',
//                       style: const TextStyle(fontWeight: FontWeight.bold),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),
//           Container(
//             padding: const EdgeInsets.all(20),
//             decoration: BoxDecoration(
//               color: theme.cardColor,
//               border: Border(
//                 top: BorderSide(color: Colors.grey.shade200),
//               ),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text(
//                   'Total Amount:',
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 Text(
//                   'TZS ${totalAmount.toStringAsFixed(0)}',
//                   style: TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                     color: theme.colorScheme.primary,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.all(20),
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
//                     onPressed: () => _printReceipt(context),
//                     icon: const Icon(Icons.print),
//                     label: const Text('Print'),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
// lib/screens/operations/loan_assignment_screen.dart
// Fixed version with proper null safety

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ukulima_mobile_v1/config/app_config.dart';
import 'package:ukulima_mobile_v1/core/services/printing_service.dart';
import 'package:ukulima_mobile_v1/core/utils/currency.dart';
import 'package:ukulima_mobile_v1/models/user.dart';
import 'package:ukulima_mobile_v1/repositories/location_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../providers/sync_provider.dart';
import '../../models/farmer.dart';
import '../../models/loan.dart';
import '../../repositories/loan_repository.dart';
import '../../repositories/farmer_repository.dart';
import '../../widgets/common/animated_app_bar.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/forms/searchable_dropdown.dart';
import '../../widgets/forms/numeric_input.dart';
import 'package:ukulima_mobile_v1/models/farmer.dart' show Farmer;

class LoanAssignmentScreen extends StatefulWidget {
  const LoanAssignmentScreen({super.key});

  @override
  State<LoanAssignmentScreen> createState() => _LoanAssignmentScreenState();
}

class _LoanAssignmentScreenState extends State<LoanAssignmentScreen>
    with SingleTickerProviderStateMixin {
  final LoanRepository _loanRepository = LoanRepository();
  final FarmerRepository _farmerRepository = FarmerRepository();

  late AnimationController _animationController;

  Farmer? _selectedFarmer;
  List<Loan> _loanTypes = [];
  final Map<int, double> _loanQuantities = {};
  Map<String, String> _farmerLocationInfo = {};

  bool _isLoading = true;
  bool _isSubmitting = false;
  double _totalAmount = 0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _loadLoanTypes();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadLoanTypes() async {
    setState(() => _isLoading = true);

    try {
      final loanTypes = await _loanRepository.getLoanTypes();
      setState(() {
        _loanTypes = loanTypes;
        for (final loan in loanTypes) {
          _loanQuantities[loan.id!] = 0;
        }
      });
    } catch (e) {
      _showSnackBar('Failed to load loan types: $e', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<List<Farmer>> _searchFarmers(String query) async {
    final authProvider = context.read<AuthProvider>();
    final locationId = authProvider.currentUser?.locationId;

    return await _farmerRepository.searchFarmers(query, locationId: locationId);
  }

  setSelectedFarmerLocation(Farmer farmer) async {
    // 🔥 Load location info immediately when farmer is selected
    _farmerLocationInfo = await _getFarmerLocationInfo(farmer.locationId);
  }

  void _updateQuantity(int loanId, double quantity) {
    setState(() {
      _loanQuantities[loanId] = quantity;
      _calculateTotal();
    });
  }

  void _calculateTotal() {
    double total = 0;
    for (final loan in _loanTypes) {
      total += (_loanQuantities[loan.id] ?? 0) * loan.price;
    }
    setState(() => _totalAmount = total);
  }

  Future<void> _assignLoans() async {
    if (_selectedFarmer == null) {
      _showSnackBar('Please select a farmer');
      return;
    }

    final hasQuantity = _loanQuantities.values.any((q) => q > 0);
    if (!hasQuantity) {
      _showSnackBar('Please enter at least one loan quantity');
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      for (final entry in _loanQuantities.entries) {
        if (entry.value > 0) {
          final authProvider = context.read<AuthProvider>();
          final user = authProvider.currentUser;
          final loanType = _loanTypes.firstWhere((l) => l.id == entry.key);
          final farmerLoan = FarmerLoan(
            id: 0,
            farmerId: _selectedFarmer!.id!,
            officerId: user?.id??1,
            loanId: entry.key,
            quantity: entry.value,
            totalAmount: entry.value * loanType.price,
            remainingDebt: entry.value * loanType.price,
            issuedDate: DateTime.now(),
            status: 'active',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
            deviceId: AppConfig.deviceId,
          );

          await _loanRepository.assignLoan(farmerLoan);
        }
      }

      // Trigger sync
      context.read<SyncProvider>().markPendingSync();

      // Store data for receipt before resetting
      final selectedFarmer = _selectedFarmer;
      final selectedLoans = _loanTypes
          .where((l) => (_loanQuantities[l.id] ?? 0) > 0)
          .map((l) => {
        'loan': l,
        'quantity': _loanQuantities[l.id]!,
        'amount': _loanQuantities[l.id]! * l.price,
      })
          .toList();
      final totalAmount = _totalAmount;

      _showReceipt(selectedFarmer!, selectedLoans, totalAmount);

      // Reset form
      setState(() {
        _selectedFarmer = null;
        for (final loan in _loanTypes) {
          _loanQuantities[loan.id!] = 0;
        }
        _totalAmount = 0;
      });

      _showSnackBar('Loans assigned successfully');
    } catch (e) {
      _showSnackBar('Failed to assign loans: $e', isError: true);
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

// 🔥 New method to get farmer's location hierarchy
  Future<Map<String, String>> _getFarmerLocationInfo(int? locationId) async {
    if (locationId == null) return {};
    try {
      final locationRepo = LocationRepository();
      return await locationRepo.getLocationHierarchy(locationId);
    } catch (e) {
      return {};
    }
  }

  void _showReceipt1(Farmer farmer, List<Map<String, dynamic>> loans, double totalAmount) {
    // // 🔥 Store values before they get reset
    // final activeLoans = List<FarmerLoan>.from(_activeLoans);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FutureBuilder<Map<String, String>>(
        // 🔥 Call the async function here
        future: _getFarmerLocationInfo(farmer?.locationId),
        builder: (context, snapshot) {
          // Wait for location data or use empty map while loading
          final locationInfo = snapshot.data ?? {};
          print('locationInfo: ${locationInfo}');

          return LoanReceiptSheet(
            farmer: farmer,
            loans: loans,
            totalAmount: totalAmount,
            farmerLocationInfo: locationInfo,
          );
        },
      ),
    );
  }

  void _showReceipt(Farmer farmer, List<Map<String, dynamic>> loans, double totalAmount) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => LoanReceiptSheet(
        farmer: farmer,
        loans: loans,
        totalAmount: totalAmount,
        farmerLocationInfo: _farmerLocationInfo,
      ),
    );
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AnimatedAppBar(
        title: l10n.loanAssignment,
      ),
      body: _isLoading
          ? const Center(child: LoadingIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Officer Info
            _buildOfficerCard(theme, authProvider.currentUser),
            const SizedBox(height: 20),

            // Farmer Selection
            Text(
              'Select Farmer',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            SearchableDropdown<Farmer>(
              hintText: 'Search farmer by name or code',
              onSearch: _searchFarmers,
              onSelected: (farmer) {
                setSelectedFarmerLocation(farmer);
                setState(() => _selectedFarmer = farmer);
              },
              itemBuilder: (farmer) => ListTile(
                leading: CircleAvatar(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Text(farmer.firstName.isNotEmpty ? farmer.firstName[0] : 'F'),
                ),
                title: Text('${farmer.firstName} ${farmer.lastName}'),
                subtitle: Text('${farmer.code} • Debt: TZS ${farmer.totalDebt.toStringAsFixed(0)}'),
              ),
              displayValue: (farmer) => '${farmer.firstName} ${farmer.lastName} (${farmer.code})',
            ),

            if (_selectedFarmer != null) ...[
              const SizedBox(height: 12),
              _buildSelectedFarmerCard(theme),
            ],

            const SizedBox(height: 24),

            // Loan Types
            if (_selectedFarmer != null) ...[
              Text(
                'Select Loans',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ..._loanTypes.map((loan) => _buildLoanInput(loan, theme)),

              const SizedBox(height: 20),

              // Total Amount
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      theme.colorScheme.primaryContainer.withOpacity(0.5),
                      theme.colorScheme.secondaryContainer.withOpacity(0.3),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Loan Amount',
                      style: TextStyle(
                        fontSize: 16,
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                    Text(
                      'TZS ${_totalAmount.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _assignLoans,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSubmitting
                      ? const LoadingIndicator()
                      : const Text(
                    'Assign Loans',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildOfficerCard(ThemeData theme, User? user) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.primary.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: theme.colorScheme.primary,
            child: Text(
              user?.firstName.isNotEmpty == true ? user!.firstName[0] : 'O',
              style: const TextStyle(
                fontSize: 20,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${user?.firstName ?? ''} ${user?.lastName ?? ''}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  'Extension Officer • ${user?.code ?? ''}',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Active',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedFarmerCard(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: Colors.green.shade600),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_selectedFarmer!.firstName} ${_selectedFarmer!.lastName}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  'Current Debt: TZS ${_selectedFarmer!.totalDebt.toStringAsFixed(0)}',
                  style: TextStyle(
                    color: _selectedFarmer!.totalDebt > 0
                        ? Colors.orange.shade700
                        : Colors.green.shade700,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => setState(() => _selectedFarmer = null),
            child: const Text('Change'),
          ),
        ],
      ),
    );
  }

  Widget _buildLoanInput(Loan loan, ThemeData theme) {
    final quantity = _loanQuantities[loan.id] ?? 0;
    final amount = quantity * loan.price;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.inventory,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loan.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      'TZS ${loan.price.toStringAsFixed(0)} / ${loan.unit}',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: NumericInput(
                  label: 'Quantity (${loan.unit})',
                  initialValue: quantity,
                  min: 0,
                  max: 10000,
                  onChanged: (value) => _updateQuantity(loan.id!, value),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Amount',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    Text(
                      'TZS ${amount.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// // 🔥 FIXED: LoanReceiptSheet with proper null safety
// class LoanReceiptSheet extends StatelessWidget {
//   final Farmer farmer;
//   final List<Map<String, dynamic>> loans;
//   final double totalAmount;
//
//   const LoanReceiptSheet({
//     super.key,
//     required this.farmer,
//     required this.loans,
//     required this.totalAmount,
//   });
//
//   Future<void> _printReceipt(BuildContext context) async {
//     final printingService = PrintingService();
//
//     final items = loans.map((item) {
//       final loan = item['loan'] as Loan;
//       return {
//         'name': loan.name,
//         'quantity': '${item['quantity']} ${loan.unit}',
//         'amount': item['amount'],
//       };
//     }).toList();
//
//     await printingService.printReceipt(
//       context: context,
//       title: 'LOAN ASSIGNMENT RECEIPT',
//       data: {
//         'Farmer': '${farmer.firstName} ${farmer.lastName}',
//         'Farmer Code': farmer.code.isNotEmpty ? farmer.code : 'N/A',
//         'Phone': farmer.phone.isNotEmpty ? farmer.phone : 'N/A',
//       },
//       items: items,
//       totalAmount: totalAmount,
//       receiptNumber: 'LOAN-${DateTime.now().millisecondsSinceEpoch}',
//     );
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
//           Padding(
//             padding: const EdgeInsets.all(20),
//             child: Column(
//               children: [
//                 const Icon(
//                   Icons.check_circle,
//                   size: 60,
//                   color: Colors.green,
//                 ),
//                 const SizedBox(height: 12),
//                 const Text(
//                   'Loans Assigned Successfully!',
//                   style: TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 Text(
//                   '${farmer.firstName} ${farmer.lastName}',
//                   style: TextStyle(
//                     color: Colors.grey.shade600,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Expanded(
//             child: ListView.builder(
//               padding: const EdgeInsets.symmetric(horizontal: 20),
//               itemCount: loans.length,
//               itemBuilder: (context, index) {
//                 final item = loans[index];
//                 final loan = item['loan'] as Loan;
//                 final quantity = item['quantity'] as double;
//                 final amount = item['amount'] as double;
//
//                 return Card(
//                   margin: const EdgeInsets.only(bottom: 8),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: ListTile(
//                     leading: CircleAvatar(
//                       backgroundColor: theme.colorScheme.primaryContainer,
//                       child: Text('${index + 1}'),
//                     ),
//                     title: Text(loan.name),
//                     subtitle: Text('$quantity ${loan.unit}'),
//                     trailing: Text(
//                       'TZS ${amount.toStringAsFixed(0)}',
//                       style: const TextStyle(fontWeight: FontWeight.bold),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),
//           Container(
//             padding: const EdgeInsets.all(20),
//             decoration: BoxDecoration(
//               color: theme.cardColor,
//               border: Border(
//                 top: BorderSide(color: Colors.grey.shade200),
//               ),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text(
//                   'Total Amount:',
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 Text(
//                   'TZS ${totalAmount.toStringAsFixed(0)}',
//                   style: TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                     color: theme.colorScheme.primary,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.all(20),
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
//                     onPressed: () => _printReceipt(context),
//                     icon: const Icon(Icons.print),
//                     label: const Text('Print'),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
// lib/screens/operations/loan_assignment_screen.dart
// Replace the LoanReceiptSheet class with this updated version

class LoanReceiptSheet extends StatelessWidget {
  final Farmer farmer;
  final List<Map<String, dynamic>> loans;
  final double totalAmount;
  final Map<String, String> farmerLocationInfo;

  const LoanReceiptSheet({
    super.key,
    required this.farmer,
    required this.loans,
    required this.totalAmount,
    this.farmerLocationInfo = const {},
  });

  // 🔥 FIXED: Use printA4Receipt instead of printReceipt
  Future<void> _printA4Receipt(BuildContext context) async {
    final printingService = PrintingService();
    final authProvider = context.read<AuthProvider>();
    final user = authProvider.currentUser;
    final now = DateTime.now();

    // Prepare header info
    final headerInfo = [
      {'label':'Farmer', 'value':'${farmer.firstName} ${farmer.lastName}'},
      {'label':'Farmer Code', 'value':farmer.code.isNotEmpty ? farmer.code : 'N/A'},
      {'label':'Phone', 'value':farmer.phone.isNotEmpty ? farmer.phone : 'N/A'},
      {'label':'Officer', 'value':'${user?.firstName ?? ''} ${user?.lastName ?? ''}'},
      {'label':'Officer Code', 'value':user?.code ?? 'N/A'},
    ];

    if (farmerLocationInfo.containsKey('cpp')) {
      headerInfo.add({
        'label': 'CPP',
        'value': farmerLocationInfo['cpp']!,
      });
    }

    if (farmerLocationInfo.containsKey('zone')) {
      headerInfo.add({
        'label': 'Zone',
        'value': farmerLocationInfo['zone']!,
      });
    }

    if (farmerLocationInfo.containsKey('name')) {
      headerInfo.add({
        'label': 'Location',
        'value': farmerLocationInfo['name']!,
      });
    }
    headerInfo.add({'label':'Date', 'value':'${now.day}/${now.month}/${now.year} ${now.hour}:${now.minute.toString().padLeft(2, '0')}'});

    // Prepare table headers
    final tableHeaders = ['SN', 'Loan Item', 'Unit', 'Quantity', 'Unit Price', 'Total'];

    // Prepare table rows
    final tableRows = <List<String>>[];
    for (var i = 0; i < loans.length; i++) {
      final item = loans[i];
      final loan = item['loan'] as Loan;
      final quantity = item['quantity'] as double;
      final amount = item['amount'] as double;

      tableRows.add([
        '${i + 1}',
        loan.name,
        loan.unit,
        quantity.toStringAsFixed(0),
        'TZS ${loan.price.toStringAsFixed(0)}',
        'TZS ${amount.toStringAsFixed(0)}',
      ]);
    }

    // Prepare totals
    final quantityColumnTotal = loans.fold(0.0, (sum, item) => sum + (item['quantity'] as double)).toStringAsFixed(0);
    final totalColumnTotal = formatTsh(totalAmount);
    final totalsLabels = [
      'Total Loans: ${loans.length}',
      'Total Items: ${loans.fold(0.0, (sum, item) => sum + (item['quantity'] as double)).toStringAsFixed(0)} ${loans.isNotEmpty ? (loans.first['loan'] as Loan).unit : ''}',
    ];
    final totalsValues = [
      '',
      ' ${formatTsh(totalAmount)}',
    ];

    // Print using the correct A4 method
    await printingService.printA4Receipt(
      title: 'LOAN ASSIGNMENT RECEIPT',
      receiptNumber: 'LOAN-${now.millisecondsSinceEpoch}',
      date: now,
      headerInfo: headerInfo,
      tableHeaders: tableHeaders,
      tableRows: tableRows,
      totalsLabels: totalsLabels,
      totalsValues: totalsValues,
      totalsRow:[quantityColumnTotal,totalColumnTotal]
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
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
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.orange.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle,
                    size: 40,
                    color: Colors.orange.shade700,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Loans Assigned Successfully!',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${farmer.firstName} ${farmer.lastName}',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),
          ),

          // Farmer Info Summary
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceVariant,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildInfoChip('Farmer Code', farmer.code.isNotEmpty ? farmer.code : 'N/A', theme),
                _buildInfoChip('Phone', farmer.phone.isNotEmpty ? farmer.phone : 'N/A', theme),
                _buildInfoChip('Loans', '${loans.length}', theme),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Loan Items List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: loans.length,
              itemBuilder: (context, index) {
                final item = loans[index];
                final loan = item['loan'] as Loan;
                final quantity = item['quantity'] as double;
                final amount = item['amount'] as double;

                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    leading: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                    title: Text(
                      loan.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Row(
                      children: [
                        Text(
                          '${quantity.toStringAsFixed(0)} ${loan.unit}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '@ TZS ${loan.price.toStringAsFixed(0)}/${loan.unit}',
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                    trailing: Text(
                      'TZS ${amount.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Totals Section
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.cardColor,
              border: Border(top: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Quantity:',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    Text(
                      '${loans.fold(0.0, (sum, item) => sum + (item['quantity'] as double)).toStringAsFixed(0)} items',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total Loan Amount:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'TZS ${totalAmount.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                        label: const Text('Close'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _printA4Receipt(context),
                        icon: const Icon(Icons.print),
                        label: const Text('Print Receipt'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          backgroundColor: theme.colorScheme.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(String label, String value, ThemeData theme) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}