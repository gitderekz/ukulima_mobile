// // // // lib/screens/operations/buying_screen.dart
// // // import 'package:flutter/material.dart';
// // // import 'package:provider/provider.dart';
// // // import 'package:ukulima_mobile_v1/config/app_config.dart';
// // // import 'package:ukulima_mobile_v1/models/bale.dart';
// // // import 'package:ukulima_mobile_v1/models/crop.dart';
// // // import 'package:ukulima_mobile_v1/models/grade.dart';
// // // import 'package:ukulima_mobile_v1/models/purchase.dart';
// // // import 'package:ukulima_mobile_v1/models/user.dart';
// // // import 'package:ukulima_mobile_v1/repositories/crop_repository.dart';
// // // import 'package:ukulima_mobile_v1/repositories/grade_repository.dart';
// // // import 'package:ukulima_mobile_v1/repositories/price_repository.dart';
// // // import '../../providers/auth_provider.dart';
// // // import '../../providers/sync_provider.dart';
// // // import '../../repositories/purchase_repository.dart';
// // // import '../../models/farmer.dart';
// // // // import '../../models/crop.dart';
// // // // import '../../models/grade.dart';
// // // import '../../models/bale.dart';
// // // import '../../widgets/common/animated_app_bar.dart';
// // // import '../../widgets/forms/searchable_dropdown.dart';
// // // import '../../repositories/farmer_repository.dart';
// // //
// // //
// // // class BuyingScreen extends StatefulWidget {
// // //   const BuyingScreen({super.key});
// // //
// // //   @override
// // //   State<BuyingScreen> createState() => _BuyingScreenState();
// // // }
// // //
// // // class _BuyingScreenState extends State<BuyingScreen>
// // //     with SingleTickerProviderStateMixin {
// // //   late AnimationController _animationController;
// // //   late Animation<double> _fadeAnimation;
// // //
// // //   final PurchaseRepository _purchaseRepository = PurchaseRepository();
// // //   final FarmerRepository _farmerRepository = FarmerRepository();
// // //   final CropRepository _cropRepository = CropRepository();
// // //   final GradeRepository _gradeRepository = GradeRepository();
// // //   final PriceRepository _priceRepository = PriceRepository();
// // //
// // //   Farmer? _selectedFarmer;
// // //   final List<BaleFormData> _accumulatedBales = [];
// // //   final _formKey = GlobalKey<FormState>();
// // //
// // //   // Form controllers
// // //   final _baleTagController = TextEditingController();
// // //   final _massController = TextEditingController();
// // //
// // //   Crop? _selectedCrop;
// // //   Grade? _selectedGrade;
// // //   double? _currentPrice;
// // //
// // //   bool _isLoading = false;
// // //   double _totalAmount = 0;
// // //   double _totalMass = 0;
// // //
// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     _animationController = AnimationController(
// // //       vsync: this,
// // //       duration: const Duration(milliseconds: 600),
// // //     );
// // //     _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
// // //       CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
// // //     );
// // //     _animationController.forward();
// // //
// // //     _massController.addListener(() {
// // //       setState(() {}); // triggers recalculation UI
// // //     });
// // //   }
// // //
// // //   double get _calculatedAmount {
// // //     final mass = double.tryParse(_massController.text);
// // //     if (mass == null || _currentPrice == null) return 0;
// // //     return mass * _currentPrice!;
// // //   }
// // //
// // //   @override
// // //   void dispose() {
// // //     _animationController.dispose();
// // //     _baleTagController.dispose();
// // //     _massController.dispose();
// // //     super.dispose();
// // //   }
// // //
// // // // Update the _searchFarmer method in BuyingScreen
// // //   Future<List<Farmer>> _searchFarmer(String query) async {
// // //     if (query.length < 2) return [];
// // //
// // //     try {
// // //       final authProvider = context.read<AuthProvider>();
// // //       final locationId = authProvider.currentUser?.locationId;
// // //       print('locationId: ${locationId}');
// // //
// // //       return await _farmerRepository.searchFarmers(query, locationId: locationId);
// // //     } catch (e) {
// // //       _showSnackBar('Search failed: $e', isError: true);
// // //       return [];
// // //     }
// // //   }
// // //
// // //   Future<void> _addBale() async {
// // //     if (!_formKey.currentState!.validate()) return;
// // //     if (_currentPrice == null) {
// // //       _showSnackBar('Price not set for selected crop & grade', isError: true);
// // //       return;
// // //     }
// // //     setState(() {
// // //       _accumulatedBales.add(BaleFormData(
// // //         baleTag: _baleTagController.text,
// // //         mass: double.parse(_massController.text),
// // //         cropId: _selectedCrop!.id,
// // //         gradeId: _selectedGrade!.id,
// // //         price: _currentPrice!,
// // //       ));
// // //
// // //       _calculateTotals();
// // //       _clearForm();
// // //     });
// // //   }
// // //
// // //   void _calculateTotals() {
// // //     _totalMass = _accumulatedBales.fold(0, (sum, b) => sum + b.mass);
// // //     _totalAmount = _accumulatedBales.fold(0, (sum, b) => sum + b.totalAmount);
// // //   }
// // //
// // //   void _clearForm() {
// // //     _baleTagController.clear();
// // //     _massController.clear();
// // //     _selectedCrop = null;
// // //     _selectedGrade = null;
// // //     _currentPrice = null;
// // //   }
// // //
// // //   // Future<void> _completePurchase() async {
// // //   //   if (_selectedFarmer == null || _accumulatedBales.isEmpty) {
// // //   //     _showSnackBar('Please select a farmer and add at least one bale');
// // //   //     return;
// // //   //   }
// // //   //
// // //   //   setState(() => _isLoading = true);
// // //   //
// // //   //   try {
// // //   //     final purchase = Purchase(
// // //   //       farmerId: _selectedFarmer!.id,
// // //   //       totalMass: _totalMass,
// // //   //       totalAmount: _totalAmount,
// // //   //       bales: _accumulatedBales,
// // //   //       purchaseDate: DateTime.now(),
// // //   //     );
// // //   //
// // //   //     await _purchaseRepository.createPurchase(purchase);
// // //   //
// // //   //     // Trigger sync
// // //   //     if (mounted) {
// // //   //       context.read<SyncProvider>().markPendingSync();
// // //   //     }
// // //   //
// // //   //     _showReceipt(purchase);
// // //   //
// // //   //     setState(() {
// // //   //       _selectedFarmer = null;
// // //   //       _accumulatedBales.clear();
// // //   //       _totalAmount = 0;
// // //   //       _totalMass = 0;
// // //   //     });
// // //   //   } catch (e) {
// // //   //     _showSnackBar('Error: ${e.toString()}', isError: true);
// // //   //   } finally {
// // //   //     setState(() => _isLoading = false);
// // //   //   }
// // //   // }
// // //   // Update the _completePurchase method in BuyingScreen
// // //
// // //   Future<void> _completePurchase() async {
// // //     if (_selectedFarmer == null || _accumulatedBales.isEmpty) {
// // //       _showSnackBar('Please select a farmer and add at least one bale');
// // //       return;
// // //     }
// // //
// // //     setState(() => _isLoading = true);
// // //
// // //     try {
// // //       final authProvider = context.read<AuthProvider>();
// // //       final user = authProvider.currentUser;
// // //       final now = DateTime.now();
// // //       // final receiptNumber = 'PUR-${now.microsecondsSinceEpoch}';
// // //       // final receiptNumber = 'PUR-${now.millisecondsSinceEpoch}';
// // //       final receiptNumber =
// // //           'PUR-${AppConfig.deviceId}-${now.microsecondsSinceEpoch}';
// // //
// // //       // Convert BaleFormData to Bale objects
// // //       final bales = _accumulatedBales.map((baleForm) => Bale(
// // //         // id: 0,
// // //         baleTag: baleForm.baleTag,
// // //         purchaseId: 0, // Will be set after purchase creation
// // //         cropId: baleForm.cropId,
// // //         gradeId: baleForm.gradeId,
// // //         mass: baleForm.mass,
// // //         price: baleForm.price,
// // //         totalAmount: baleForm.totalAmount,
// // //         warehouseId: user?.warehouseId ?? 1,
// // //         status: 'purchased',
// // //         createdAt: now,
// // //         updatedAt: now,
// // //         deviceId: AppConfig.deviceId,
// // //       )).toList();
// // //
// // //       final purchase = Purchase(
// // //         // id: 0,
// // //         receiptNumber: receiptNumber,
// // //         farmerId: _selectedFarmer!.id!,
// // //         buyerId: user?.id ?? 1,
// // //         clerkId: user?.id ?? 1,
// // //         warehouseId: user?.warehouseId ?? 1,
// // //         totalMass: _totalMass,
// // //         totalAmount: _totalAmount,
// // //         loanDeducted: 0,
// // //         amountPaid: _totalAmount,
// // //         purchaseDate: now,
// // //         createdAt: now,
// // //         updatedAt: now,
// // //         deviceId: AppConfig.deviceId,
// // //         bales: bales,
// // //         farmer: _selectedFarmer,
// // //       );
// // //
// // //       await _purchaseRepository.createPurchase(purchase, bales);
// // //
// // //       // Trigger sync
// // //       if (mounted) {
// // //         context.read<SyncProvider>().markPendingSync();
// // //       }
// // //
// // //       _showReceipt(purchase);
// // //
// // //       setState(() {
// // //         _selectedFarmer = null;
// // //         _accumulatedBales.clear();
// // //         _totalAmount = 0;
// // //         _totalMass = 0;
// // //       });
// // //
// // //       _clearForm();
// // //     } catch (e) {
// // //       _showSnackBar('Error: ${e.toString()}', isError: true);
// // //     } finally {
// // //       setState(() => _isLoading = false);
// // //     }
// // //   }
// // //
// // //   void _showReceipt(Purchase purchase) {
// // //     showModalBottomSheet(
// // //       context: context,
// // //       isScrollControlled: true,
// // //       backgroundColor: Colors.transparent,
// // //       builder: (context) => ReceiptBottomSheet(purchase: purchase),
// // //     );
// // //   }
// // //
// // //   void _showSnackBar(String message, {bool isError = false}) {
// // //     ScaffoldMessenger.of(context).showSnackBar(
// // //       SnackBar(
// // //         content: Text(message),
// // //         backgroundColor: isError ? Colors.red : Colors.green,
// // //         behavior: SnackBarBehavior.floating,
// // //         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
// // //       ),
// // //     );
// // //   }
// // //
// // //   @override
// // //   Widget build(BuildContext context) {
// // //     final theme = Theme.of(context);
// // //     final authProvider = context.watch<AuthProvider>();
// // //
// // //     return FadeTransition(
// // //       opacity: _fadeAnimation,
// // //       child: Scaffold(
// // //         appBar: AnimatedAppBar(
// // //           title: 'Buying Form',
// // //           actions: [
// // //             IconButton(
// // //               icon: const Icon(Icons.receipt_outlined),
// // //               onPressed: () => Navigator.pushNamed(context, '/receipts'),
// // //             ),
// // //           ],
// // //         ),
// // //         body: Form(
// // //           key: _formKey,
// // //           child: Column(
// // //             children: [
// // //               // Buyer Info Card
// // //               _buildBuyerInfoCard(authProvider.currentUser),
// // //
// // //               Expanded(
// // //                 child: SingleChildScrollView(
// // //                   padding: const EdgeInsets.all(16),
// // //                   child: Column(
// // //                     crossAxisAlignment: CrossAxisAlignment.start,
// // //                     children: [
// // //                       // Farmer Selection
// // //                       _buildFarmerSection(),
// // //                       const SizedBox(height: 24),
// // //
// // //                       // Bale Entry Form
// // //                       _buildBaleEntryForm(theme),
// // //                       const SizedBox(height: 24),
// // //
// // //                       // Accumulated Bales List
// // //                       if (_accumulatedBales.isNotEmpty)
// // //                         _buildAccumulatedBalesList(theme),
// // //                     ],
// // //                   ),
// // //                 ),
// // //               ),
// // //
// // //               // Bottom Action Bar
// // //               _buildBottomBar(theme),
// // //             ],
// // //           ),
// // //         ),
// // //       ),
// // //     );
// // //   }
// // //
// // //   Widget _buildBuyerInfoCard(User? user) {
// // //     return Container(
// // //       margin: const EdgeInsets.all(16),
// // //       padding: const EdgeInsets.all(16),
// // //       decoration: BoxDecoration(
// // //         gradient: LinearGradient(
// // //           colors: [
// // //             Theme.of(context).colorScheme.primary.withOpacity(0.1),
// // //             Theme.of(context).colorScheme.secondary.withOpacity(0.05),
// // //           ],
// // //         ),
// // //         borderRadius: BorderRadius.circular(16),
// // //         border: Border.all(
// // //           color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
// // //         ),
// // //       ),
// // //       child: Row(
// // //         children: [
// // //           CircleAvatar(
// // //             radius: 24,
// // //             backgroundColor: Theme.of(context).colorScheme.primary,
// // //             child: Text(
// // //               user?.firstName[0] ?? 'U',
// // //               style: const TextStyle(
// // //                 fontSize: 20,
// // //                 fontWeight: FontWeight.bold,
// // //                 color: Colors.white,
// // //               ),
// // //             ),
// // //           ),
// // //           const SizedBox(width: 16),
// // //           Expanded(
// // //             child: Column(
// // //               crossAxisAlignment: CrossAxisAlignment.start,
// // //               children: [
// // //                 Text(
// // //                   '${user?.firstName} ${user?.lastName}',
// // //                   style: const TextStyle(
// // //                     fontSize: 16,
// // //                     fontWeight: FontWeight.bold,
// // //                   ),
// // //                 ),
// // //                 Text(
// // //                   user?.code ?? '',
// // //                   style: TextStyle(
// // //                     color: Colors.grey.shade600,
// // //                     fontSize: 14,
// // //                   ),
// // //                 ),
// // //               ],
// // //             ),
// // //           ),
// // //           Container(
// // //             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
// // //             decoration: BoxDecoration(
// // //               color: Theme.of(context).colorScheme.primary,
// // //               borderRadius: BorderRadius.circular(20),
// // //             ),
// // //             child: Text(
// // //               user?.role ?? '',
// // //               style: const TextStyle(
// // //                 color: Colors.white,
// // //                 fontSize: 12,
// // //                 fontWeight: FontWeight.w500,
// // //               ),
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }
// // //
// // //   Widget _buildFarmerSection() {
// // //     return Column(
// // //       crossAxisAlignment: CrossAxisAlignment.start,
// // //       children: [
// // //         Text(
// // //           'Select Farmer',
// // //           style: TextStyle(
// // //             fontSize: 16,
// // //             fontWeight: FontWeight.w600,
// // //             color: Colors.grey.shade700,
// // //           ),
// // //         ),
// // //         const SizedBox(height: 12),
// // //         SearchableDropdown<Farmer>(
// // //           hintText: 'Search farmer by name or code',
// // //           onSearch: _searchFarmer,
// // //           onSelected: (farmer) {
// // //             setState(() => _selectedFarmer = farmer);
// // //           },
// // //           itemBuilder: (farmer) => ListTile(
// // //             leading: CircleAvatar(
// // //               backgroundColor: Theme.of(context).colorScheme.primaryContainer,
// // //               child: Text(farmer.firstName[0]),
// // //             ),
// // //             title: Text('${farmer.firstName} ${farmer.lastName}'),
// // //             subtitle: Text('${farmer.code} • Debt: TZS ${farmer.totalDebt}'),
// // //           ),
// // //         ),
// // //         if (_selectedFarmer != null) ...[
// // //           const SizedBox(height: 12),
// // //           _buildSelectedFarmerCard(),
// // //         ],
// // //       ],
// // //     );
// // //   }
// // //
// // //   Widget _buildSelectedFarmerCard() {
// // //     return AnimatedContainer(
// // //       duration: const Duration(milliseconds: 300),
// // //       padding: const EdgeInsets.all(16),
// // //       decoration: BoxDecoration(
// // //         color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
// // //         borderRadius: BorderRadius.circular(12),
// // //         border: Border.all(
// // //           color: Theme.of(context).colorScheme.primary,
// // //         ),
// // //       ),
// // //       child: Row(
// // //         children: [
// // //           Icon(
// // //             Icons.check_circle,
// // //             color: Theme.of(context).colorScheme.primary,
// // //           ),
// // //           const SizedBox(width: 12),
// // //           Expanded(
// // //             child: Column(
// // //               crossAxisAlignment: CrossAxisAlignment.start,
// // //               children: [
// // //                 Text(
// // //                   '${_selectedFarmer!.firstName} ${_selectedFarmer!.lastName}',
// // //                   style: const TextStyle(fontWeight: FontWeight.bold),
// // //                 ),
// // //                 Text(
// // //                   'Total Debt: TZS ${_selectedFarmer!.totalDebt}',
// // //                   style: TextStyle(
// // //                     color: _selectedFarmer!.totalDebt > 0
// // //                         ? Colors.orange.shade700
// // //                         : Colors.green.shade700,
// // //                   ),
// // //                 ),
// // //               ],
// // //             ),
// // //           ),
// // //           TextButton(
// // //             onPressed: () => setState(() => _selectedFarmer = null),
// // //             child: const Text('Change'),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }
// // //
// // //   Widget _buildBaleEntryForm(ThemeData theme) {
// // //     return Column(
// // //       crossAxisAlignment: CrossAxisAlignment.start,
// // //       children: [
// // //         Text(
// // //           'Bale Details',
// // //           style: TextStyle(
// // //             fontSize: 16,
// // //             fontWeight: FontWeight.w600,
// // //             color: Colors.grey.shade700,
// // //           ),
// // //         ),
// // //         const SizedBox(height: 12),
// // //         Container(
// // //           padding: const EdgeInsets.all(16),
// // //           decoration: BoxDecoration(
// // //             color: theme.cardColor,
// // //             borderRadius: BorderRadius.circular(16),
// // //             boxShadow: [
// // //               BoxShadow(
// // //                 color: Colors.black.withOpacity(0.05),
// // //                 blurRadius: 10,
// // //                 offset: const Offset(0, 4),
// // //               ),
// // //             ],
// // //           ),
// // //           child: Column(
// // //             children: [
// // //               TextFormField(
// // //                 controller: _baleTagController,
// // //                 decoration: const InputDecoration(
// // //                   labelText: 'Bale Tag',
// // //                   hintText: 'BL-2026-0001',
// // //                   prefixIcon: Icon(Icons.qr_code_scanner),
// // //                 ),
// // //                 validator: (value) {
// // //                   if (value == null || value.isEmpty) {
// // //                     return 'Bale tag is required';
// // //                   }
// // //                   return null;
// // //                 },
// // //               ),
// // //               const SizedBox(height: 16),
// // //               Row(
// // //                 children: [
// // //                   Expanded(
// // //                     child: SearchableDropdown<Crop>(
// // //                       hintText: 'Select Crop',
// // //                       displayValue: (crop) => crop.name, // 🔥 THIS FIXES IT
// // //                       onSearch: (query) async {
// // //                         // Search crops
// // //                         return await _cropRepository.searchCrops(query);
// // //                       },
// // //                       onSelected: (crop) {
// // //                         setState(() {
// // //                           _selectedCrop = crop;
// // //                           _selectedGrade = null;   // 🔥 reset
// // //                           _currentPrice = null;    // 🔥 reset
// // //                         });
// // //                       },
// // //                       itemBuilder: (crop) => ListTile(
// // //                         title: Text(crop.name),
// // //                         subtitle: Text(crop.code),
// // //                       ),
// // //                     ),
// // //                   ),
// // //                   const SizedBox(width: 12),
// // //                   Expanded(
// // //                     child: SearchableDropdown<Grade>(
// // //                       hintText: 'Select Grade',
// // //                       displayValue: (grade) => grade.name, // 🔥 ADD THIS
// // //                       onSearch: (query) async {
// // //                         // Search grades
// // //                         if (_selectedCrop == null) return [];
// // //                         return await _gradeRepository.searchGrades(
// // //                           query,
// // //                           cropId: _selectedCrop!.id,
// // //                         );
// // //                       },
// // //                       onSelected: (grade) async {
// // //                         setState(() => _selectedGrade = grade);
// // //
// // //                         if (_selectedCrop != null) {
// // //                           final price = await _priceRepository.getCurrentPrice(
// // //                             _selectedCrop!.id,
// // //                             grade.id,
// // //                           );
// // //
// // //                           setState(() => _currentPrice = price);
// // //                         }
// // //                       },
// // //                       itemBuilder: (grade) => ListTile(
// // //                         title: Text(grade.name),
// // //                         subtitle: Text(grade.code),
// // //                       ),
// // //                     ),
// // //                   ),
// // //                 ],
// // //               ),
// // //               const SizedBox(height: 16),
// // //               Row(
// // //                 children: [
// // //                   Expanded(
// // //                     child: TextFormField(
// // //                       controller: _massController,
// // //                       decoration: const InputDecoration(
// // //                         labelText: 'Mass (kg)',
// // //                         hintText: '50.00',
// // //                         prefixIcon: Icon(Icons.scale),
// // //                       ),
// // //                       keyboardType: TextInputType.number,
// // //                       validator: (value) {
// // //                         if (value == null || value.isEmpty) {
// // //                           return 'Mass is required';
// // //                         }
// // //                         final mass = double.tryParse(value);
// // //                         if (mass == null || mass <= 0) {
// // //                           return 'Invalid mass';
// // //                         }
// // //                         return null;
// // //                       },
// // //                     ),
// // //                   ),
// // //                   const SizedBox(width: 12),
// // //                   Expanded(
// // //                     child: Container(
// // //                       padding: const EdgeInsets.all(12),
// // //                       decoration: BoxDecoration(
// // //                         color: theme.colorScheme.primaryContainer.withOpacity(0.3),
// // //                         borderRadius: BorderRadius.circular(12),
// // //                       ),
// // //                       child: Column(
// // //                         crossAxisAlignment: CrossAxisAlignment.start,
// // //                         children: [
// // //                           Text(
// // //                             'Price',
// // //                             style: TextStyle(
// // //                               fontSize: 12,
// // //                               color: Colors.grey.shade600,
// // //                             ),
// // //                           ),
// // //                           Text(
// // //                             _currentPrice != null && _massController.text.isNotEmpty
// // //                                 ? 'Total: TZS ${_calculatedAmount.toStringAsFixed(0)}'
// // //                                 : 'Total: -',
// // //                             // _currentPrice != null
// // //                             //     ? 'TZS ${_currentPrice}/kg'
// // //                             //     : 'Not set',
// // //                             style: const TextStyle(
// // //                               fontSize: 16,
// // //                               fontWeight: FontWeight.bold,
// // //                             ),
// // //                           ),
// // //                         ],
// // //                       ),
// // //                     ),
// // //                   ),
// // //                 ],
// // //               ),
// // //               const SizedBox(height: 20),
// // //               SizedBox(
// // //                 width: double.infinity,
// // //                 child: ElevatedButton.icon(
// // //                   onPressed: _addBale,
// // //                   icon: const Icon(Icons.add),
// // //                   label: const Text('Add Bale'),
// // //                 ),
// // //               ),
// // //             ],
// // //           ),
// // //         ),
// // //       ],
// // //     );
// // //   }
// // //
// // //   Widget _buildAccumulatedBalesList(ThemeData theme) {
// // //     return Column(
// // //       crossAxisAlignment: CrossAxisAlignment.start,
// // //       children: [
// // //         Row(
// // //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // //           children: [
// // //             Text(
// // //               'Accumulated Bales (${_accumulatedBales.length})',
// // //               style: TextStyle(
// // //                 fontSize: 16,
// // //                 fontWeight: FontWeight.w600,
// // //                 color: Colors.grey.shade700,
// // //               ),
// // //             ),
// // //             TextButton.icon(
// // //               onPressed: () {
// // //                 setState(() => _accumulatedBales.clear());
// // //                 _calculateTotals();
// // //               },
// // //               icon: const Icon(Icons.delete_outline, size: 18),
// // //               label: const Text('Clear All'),
// // //             ),
// // //           ],
// // //         ),
// // //         const SizedBox(height: 12),
// // //         ListView.separated(
// // //           shrinkWrap: true,
// // //           physics: const NeverScrollableScrollPhysics(),
// // //           itemCount: _accumulatedBales.length,
// // //           separatorBuilder: (_, __) => const SizedBox(height: 8),
// // //           itemBuilder: (context, index) {
// // //             final bale = _accumulatedBales[index];
// // //             return Dismissible(
// // //               key: Key(bale.baleTag),
// // //               direction: DismissDirection.endToStart,
// // //               background: Container(
// // //                 alignment: Alignment.centerRight,
// // //                 padding: const EdgeInsets.only(right: 20),
// // //                 decoration: BoxDecoration(
// // //                   color: Colors.red,
// // //                   borderRadius: BorderRadius.circular(12),
// // //                 ),
// // //                 child: const Icon(Icons.delete, color: Colors.white),
// // //               ),
// // //               onDismissed: (_) {
// // //                 setState(() {
// // //                   _accumulatedBales.removeAt(index);
// // //                   _calculateTotals();
// // //                 });
// // //               },
// // //               child: Container(
// // //                 padding: const EdgeInsets.all(12),
// // //                 decoration: BoxDecoration(
// // //                   color: theme.cardColor,
// // //                   borderRadius: BorderRadius.circular(12),
// // //                   border: Border.all(color: Colors.grey.shade200),
// // //                 ),
// // //                 child: Row(
// // //                   children: [
// // //                     Container(
// // //                       width: 40,
// // //                       height: 40,
// // //                       decoration: BoxDecoration(
// // //                         color: theme.colorScheme.primary.withOpacity(0.1),
// // //                         borderRadius: BorderRadius.circular(8),
// // //                       ),
// // //                       child: Icon(
// // //                         Icons.inventory_2_outlined,
// // //                         color: theme.colorScheme.primary,
// // //                       ),
// // //                     ),
// // //                     const SizedBox(width: 12),
// // //                     Expanded(
// // //                       child: Column(
// // //                         crossAxisAlignment: CrossAxisAlignment.start,
// // //                         children: [
// // //                           Text(
// // //                             bale.baleTag,
// // //                             style: const TextStyle(fontWeight: FontWeight.bold),
// // //                           ),
// // //                           Text(
// // //                             '${bale.mass} kg • TZS ${bale.totalAmount}',
// // //                             style: TextStyle(color: Colors.grey.shade600),
// // //                           ),
// // //                         ],
// // //                       ),
// // //                     ),
// // //                     Column(
// // //                       crossAxisAlignment: CrossAxisAlignment.end,
// // //                       children: [
// // //                         Text(
// // //                           'TZS ${bale.totalAmount}',
// // //                           style: TextStyle(
// // //                             fontWeight: FontWeight.bold,
// // //                             color: theme.colorScheme.primary,
// // //                           ),
// // //                         ),
// // //                       ],
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),
// // //             );
// // //           },
// // //         ),
// // //       ],
// // //     );
// // //   }
// // //
// // //   Widget _buildBottomBar(ThemeData theme) {
// // //     return Container(
// // //       padding: const EdgeInsets.all(16),
// // //       decoration: BoxDecoration(
// // //         color: theme.scaffoldBackgroundColor,
// // //         boxShadow: [
// // //           BoxShadow(
// // //             color: Colors.black.withOpacity(0.05),
// // //             blurRadius: 10,
// // //             offset: const Offset(0, -4),
// // //           ),
// // //         ],
// // //       ),
// // //       child: SafeArea(
// // //         child: Column(
// // //           mainAxisSize: MainAxisSize.min,
// // //           children: [
// // //             Row(
// // //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // //               children: [
// // //                 Column(
// // //                   crossAxisAlignment: CrossAxisAlignment.start,
// // //                   children: [
// // //                     Text(
// // //                       'Total Mass',
// // //                       style: TextStyle(
// // //                         fontSize: 14,
// // //                         color: Colors.grey.shade600,
// // //                       ),
// // //                     ),
// // //                     Text(
// // //                       '${_totalMass.toStringAsFixed(2)} kg',
// // //                       style: const TextStyle(
// // //                         fontSize: 18,
// // //                         fontWeight: FontWeight.bold,
// // //                       ),
// // //                     ),
// // //                   ],
// // //                 ),
// // //                 Column(
// // //                   crossAxisAlignment: CrossAxisAlignment.end,
// // //                   children: [
// // //                     Text(
// // //                       'Total Amount',
// // //                       style: TextStyle(
// // //                         fontSize: 14,
// // //                         color: Colors.grey.shade600,
// // //                       ),
// // //                     ),
// // //                     Text(
// // //                       'TZS ${_totalAmount.toStringAsFixed(0)}',
// // //                       style: TextStyle(
// // //                         fontSize: 20,
// // //                         fontWeight: FontWeight.bold,
// // //                         color: theme.colorScheme.primary,
// // //                       ),
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ],
// // //             ),
// // //             const SizedBox(height: 16),
// // //             SizedBox(
// // //               width: double.infinity,
// // //               child: ElevatedButton(
// // //                 onPressed: _isLoading ? null : _completePurchase,
// // //                 style: ElevatedButton.styleFrom(
// // //                   padding: const EdgeInsets.symmetric(vertical: 16),
// // //                   backgroundColor: theme.colorScheme.primary,
// // //                   foregroundColor: Colors.white,
// // //                 ),
// // //                 child: _isLoading
// // //                     ? const SizedBox(
// // //                   height: 20,
// // //                   width: 20,
// // //                   child: CircularProgressIndicator(
// // //                     strokeWidth: 2,
// // //                     color: Colors.white,
// // //                   ),
// // //                 )
// // //                     : const Text(
// // //                   'Complete Purchase',
// // //                   style: TextStyle(fontSize: 16),
// // //                 ),
// // //               ),
// // //             ),
// // //           ],
// // //         ),
// // //       ),
// // //     );
// // //   }
// // // }
// // //
// // // // Add conversion method to BaleFormData class
// // //
// // // class BaleFormData {
// // //   final String baleTag;
// // //   final double mass;
// // //   final int cropId;
// // //   final int gradeId;
// // //   final double price;
// // //
// // //   BaleFormData({
// // //     required this.baleTag,
// // //     required this.mass,
// // //     required this.cropId,
// // //     required this.gradeId,
// // //     required this.price,
// // //   });
// // //
// // //   double get totalAmount => mass * price;
// // //
// // //   // Convert to Bale model
// // //   Bale toBale({
// // //     required int purchaseId,
// // //     required int warehouseId,
// // //     required String deviceId,
// // //   }) {
// // //     final now = DateTime.now();
// // //     return Bale(
// // //       id: 0,
// // //       baleTag: baleTag,
// // //       purchaseId: purchaseId,
// // //       cropId: cropId,
// // //       gradeId: gradeId,
// // //       mass: mass,
// // //       price: price,
// // //       totalAmount: totalAmount,
// // //       warehouseId: warehouseId,
// // //       status: 'purchased',
// // //       createdAt: now,
// // //       updatedAt: now,
// // //       deviceId: deviceId,
// // //     );
// // //   }
// // // }
// // //
// // // // Add this class at the end of lib/screens/operations/buying_screen.dart
// // //
// // // class ReceiptBottomSheet extends StatelessWidget {
// // //   final Purchase purchase;
// // //
// // //   const ReceiptBottomSheet({super.key, required this.purchase});
// // //
// // //   @override
// // //   Widget build(BuildContext context) {
// // //     final theme = Theme.of(context);
// // //
// // //     return Container(
// // //       height: MediaQuery.of(context).size.height * 0.7,
// // //       decoration: BoxDecoration(
// // //         color: theme.scaffoldBackgroundColor,
// // //         borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
// // //       ),
// // //       child: Column(
// // //         children: [
// // //           Container(
// // //             margin: const EdgeInsets.only(top: 12),
// // //             width: 40,
// // //             height: 4,
// // //             decoration: BoxDecoration(
// // //               color: Colors.grey.shade300,
// // //               borderRadius: BorderRadius.circular(2),
// // //             ),
// // //           ),
// // //
// // //           Padding(
// // //             padding: const EdgeInsets.all(20),
// // //             child: Column(
// // //               children: [
// // //                 Container(
// // //                   width: 60,
// // //                   height: 60,
// // //                   decoration: BoxDecoration(
// // //                     color: Colors.green.shade100,
// // //                     shape: BoxShape.circle,
// // //                   ),
// // //                   child: Icon(
// // //                     Icons.check_circle,
// // //                     size: 40,
// // //                     color: Colors.green.shade700,
// // //                   ),
// // //                 ),
// // //                 const SizedBox(height: 12),
// // //                 const Text(
// // //                   'Purchase Completed!',
// // //                   style: TextStyle(
// // //                     fontSize: 20,
// // //                     fontWeight: FontWeight.bold,
// // //                   ),
// // //                 ),
// // //                 Text(
// // //                   purchase.receiptNumber,
// // //                   style: TextStyle(color: Colors.grey.shade600),
// // //                 ),
// // //               ],
// // //             ),
// // //           ),
// // //
// // //           Padding(
// // //             padding: const EdgeInsets.symmetric(horizontal: 20),
// // //             child: Column(
// // //               children: [
// // //                 _buildInfoRow('Farmer', purchase.farmer?.fullName ?? 'N/A'),
// // //                 _buildInfoRow('Date', _formatDate(purchase.purchaseDate)),
// // //                 _buildInfoRow('Total Mass', '${purchase.totalMass.toStringAsFixed(2)} kg'),
// // //               ],
// // //             ),
// // //           ),
// // //
// // //           const Divider(height: 24),
// // //
// // //           Expanded(
// // //             child: ListView.builder(
// // //               padding: const EdgeInsets.symmetric(horizontal: 20),
// // //               itemCount: purchase.bales?.length ?? 0,
// // //               itemBuilder: (context, index) {
// // //                 final bale = purchase.bales![index];
// // //                 return Card(
// // //                   margin: const EdgeInsets.only(bottom: 8),
// // //                   shape: RoundedRectangleBorder(
// // //                     borderRadius: BorderRadius.circular(12),
// // //                   ),
// // //                   child: ListTile(
// // //                     leading: CircleAvatar(
// // //                       backgroundColor: theme.colorScheme.primaryContainer,
// // //                       child: Text('${index + 1}'),
// // //                     ),
// // //                     title: Text(bale.baleTag),
// // //                     subtitle: Text(
// // //                         '${bale.mass.toStringAsFixed(2)} kg @ TZS ${bale.price}/kg'
// // //                     ),
// // //                     trailing: Text(
// // //                       'TZS ${bale.totalAmount.toStringAsFixed(0)}',
// // //                       style: const TextStyle(fontWeight: FontWeight.bold),
// // //                     ),
// // //                   ),
// // //                 );
// // //               },
// // //             ),
// // //           ),
// // //
// // //           Container(
// // //             padding: const EdgeInsets.all(20),
// // //             decoration: BoxDecoration(
// // //               color: theme.cardColor,
// // //               border: Border(top: BorderSide(color: Colors.grey.shade200)),
// // //             ),
// // //             child: Column(
// // //               children: [
// // //                 Row(
// // //                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // //                   children: [
// // //                     const Text('Total Amount:', style: TextStyle(fontSize: 16)),
// // //                     Text(
// // //                       'TZS ${purchase.totalAmount.toStringAsFixed(0)}',
// // //                       style: TextStyle(
// // //                         fontSize: 20,
// // //                         fontWeight: FontWeight.bold,
// // //                         color: theme.colorScheme.primary,
// // //                       ),
// // //                     ),
// // //                   ],
// // //                 ),
// // //                 if (purchase.loanDeducted > 0) ...[
// // //                   const SizedBox(height: 4),
// // //                   Row(
// // //                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // //                     children: [
// // //                       Text('Loan Deducted:', style: TextStyle(color: Colors.grey.shade600)),
// // //                       Text('TZS ${purchase.loanDeducted.toStringAsFixed(0)}'),
// // //                     ],
// // //                   ),
// // //                   const SizedBox(height: 4),
// // //                   Row(
// // //                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // //                     children: [
// // //                       const Text('Amount Paid:', style: TextStyle(fontWeight: FontWeight.w500)),
// // //                       Text(
// // //                         'TZS ${purchase.amountPaid.toStringAsFixed(0)}',
// // //                         style: const TextStyle(fontWeight: FontWeight.bold),
// // //                       ),
// // //                     ],
// // //                   ),
// // //                 ],
// // //                 const SizedBox(height: 16),
// // //                 Row(
// // //                   children: [
// // //                     Expanded(
// // //                       child: OutlinedButton.icon(
// // //                         onPressed: () => Navigator.pop(context),
// // //                         icon: const Icon(Icons.close),
// // //                         label: const Text('Close'),
// // //                       ),
// // //                     ),
// // //                     const SizedBox(width: 12),
// // //                     Expanded(
// // //                       child: ElevatedButton.icon(
// // //                         onPressed: () {
// // //                           Navigator.pop(context);
// // //                         },
// // //                         icon: const Icon(Icons.print),
// // //                         label: const Text('Print'),
// // //                       ),
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ],
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }
// // //
// // //   Widget _buildInfoRow(String label, String value) {
// // //     return Padding(
// // //       padding: const EdgeInsets.symmetric(vertical: 4),
// // //       child: Row(
// // //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // //         children: [
// // //           Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
// // //           Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
// // //         ],
// // //       ),
// // //     );
// // //   }
// // //
// // //   String _formatDate(DateTime date) {
// // //     return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
// // //   }
// // // }
// // // lib/screens/operations/buying_screen.dart
// // // COMPLETE FIXED VERSION
// //
// // import 'package:flutter/material.dart';
// // import 'package:provider/provider.dart';
// // import 'package:shared_preferences/shared_preferences.dart';
// // import 'package:ukulima_mobile_v1/config/app_config.dart';
// // import 'package:ukulima_mobile_v1/models/bale.dart';
// // import 'package:ukulima_mobile_v1/models/crop.dart';
// // import 'package:ukulima_mobile_v1/models/grade.dart';
// // import 'package:ukulima_mobile_v1/models/purchase.dart';
// // import 'package:ukulima_mobile_v1/models/user.dart';
// // import 'package:ukulima_mobile_v1/repositories/crop_repository.dart';
// // import 'package:ukulima_mobile_v1/repositories/grade_repository.dart';
// // import 'package:ukulima_mobile_v1/repositories/price_repository.dart';
// // import 'package:ukulima_mobile_v1/repositories/loan_repository.dart';
// // import '../../providers/auth_provider.dart';
// // import '../../providers/sync_provider.dart';
// // import '../../repositories/purchase_repository.dart';
// // import '../../models/farmer.dart';
// // import '../../models/loan.dart';
// // import '../../widgets/common/animated_app_bar.dart';
// // import '../../widgets/forms/searchable_dropdown.dart';
// // import '../../repositories/farmer_repository.dart';
// // import '../../config/constants.dart';
// // import '../../core/utils/error_handler.dart';
// //
// // class BuyingScreen extends StatefulWidget {
// //   const BuyingScreen({super.key});
// //
// //   @override
// //   State<BuyingScreen> createState() => _BuyingScreenState();
// // }
// //
// // class _BuyingScreenState extends State<BuyingScreen>
// //     with SingleTickerProviderStateMixin {
// //   late AnimationController _animationController;
// //   late Animation<double> _fadeAnimation;
// //
// //   final PurchaseRepository _purchaseRepository = PurchaseRepository();
// //   final FarmerRepository _farmerRepository = FarmerRepository();
// //   final CropRepository _cropRepository = CropRepository();
// //   final GradeRepository _gradeRepository = GradeRepository();
// //   final PriceRepository _priceRepository = PriceRepository();
// //   final LoanRepository _loanRepository = LoanRepository();
// //
// //   Farmer? _selectedFarmer;
// //   FarmerLoan? _activeLoan;
// //   final List<BaleFormData> _accumulatedBales = [];
// //   final _formKey = GlobalKey<FormState>();
// //
// //   // Form controllers
// //   final _baleTagController = TextEditingController();
// //   final _massController = TextEditingController();
// //
// //   Crop? _selectedCrop;
// //   Grade? _selectedGrade;
// //   double? _currentPrice;
// //
// //   bool _isLoading = false;
// //   double _totalAmount = 0;
// //   double _totalMass = 0;
// //
// //   // Loan deduction settings
// //   double _deductionPercentage = 30.0; // Default 30%
// //   double _loanDeducted = 0;
// //   double _amountPaid = 0;
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     _animationController = AnimationController(
// //       vsync: this,
// //       duration: const Duration(milliseconds: 600),
// //     );
// //     _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
// //       CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
// //     );
// //     _animationController.forward();
// //
// //     _massController.addListener(() {
// //       setState(() {});
// //     });
// //
// //     _loadDeductionSettings();
// //   }
// //
// //   Future<void> _loadDeductionSettings() async {
// //     try {
// //       final prefs = await SharedPreferences.getInstance();
// //       final settings = prefs.getString(AppConstants.keySettings);
// //       if (settings != null) {
// //         // Parse settings and get deduction percentage
// //         // For now, use default 30%
// //         setState(() {
// //           _deductionPercentage = 30.0;
// //         });
// //       }
// //     } catch (e) {
// //       ErrorHandler.logError(e, null, screen: 'BuyingScreen', action: 'loadDeductionSettings');
// //     }
// //   }
// //
// //   @override
// //   void dispose() {
// //     _animationController.dispose();
// //     _baleTagController.dispose();
// //     _massController.dispose();
// //     super.dispose();
// //   }
// //
// //   double get _calculatedAmount {
// //     final mass = double.tryParse(_massController.text);
// //     if (mass == null || _currentPrice == null) return 0;
// //     return mass * _currentPrice!;
// //   }
// //
// //   Future<List<Farmer>> _searchFarmer(String query) async {
// //     if (query.length < 2) return [];
// //
// //     try {
// //       final authProvider = context.read<AuthProvider>();
// //       final locationId = authProvider.currentUser?.locationId;
// //       return await _farmerRepository.searchFarmers(query, locationId: locationId);
// //     } catch (e) {
// //       ErrorHandler.logError(e, null, screen: 'BuyingScreen', action: 'searchFarmer');
// //       return [];
// //     }
// //   }
// //
// //   Future<void> _selectFarmer(Farmer farmer) async {
// //     setState(() {
// //       _selectedFarmer = farmer;
// //     });
// //
// //     // Check for active loan
// //     try {
// //       final activeLoan = await _loanRepository.getActiveLoan(farmer.id!);
// //       setState(() {
// //         _activeLoan = activeLoan;
// //       });
// //     } catch (e) {
// //       ErrorHandler.logError(e, null, screen: 'BuyingScreen', action: 'getActiveLoan');
// //     }
// //   }
// //
// //   Future<void> _addBale() async {
// //     if (!_formKey.currentState!.validate()) return;
// //     if (_currentPrice == null) {
// //       _showSnackBar('Price not set for selected crop & grade', isError: true);
// //       return;
// //     }
// //
// //     // Check for duplicate bale tag
// //     final existingTag = _accumulatedBales.any((b) => b.baleTag == _baleTagController.text);
// //     if (existingTag) {
// //       _showSnackBar('Bale tag must be unique', isError: true);
// //       return;
// //     }
// //
// //     setState(() {
// //       _accumulatedBales.add(BaleFormData(
// //         baleTag: _baleTagController.text,
// //         mass: double.parse(_massController.text),
// //         cropId: _selectedCrop!.id!,
// //         gradeId: _selectedGrade!.id!,
// //         price: _currentPrice!,
// //       ));
// //
// //       _calculateTotals();
// //       _clearForm(coverage: 'partial');
// //     });
// //   }
// //
// //   void _calculateTotals() {
// //     _totalMass = _accumulatedBales.fold(0, (sum, b) => sum + b.mass);
// //     _totalAmount = _accumulatedBales.fold(0, (sum, b) => sum + b.totalAmount);
// //
// //     // Calculate loan deduction
// //     _calculateLoanDeduction();
// //   }
// //
// //   void _calculateLoanDeduction() {
// //     if (_activeLoan == null || _activeLoan!.remainingDebt <= 0) {
// //       _loanDeducted = 0;
// //       _amountPaid = _totalAmount;
// //       return;
// //     }
// //
// //     // Calculate deduction based on percentage
// //     final maxDeduction = (_totalAmount * _deductionPercentage) / 100;
// //
// //     // Cannot deduct more than remaining debt
// //     _loanDeducted = maxDeduction > _activeLoan!.remainingDebt
// //         ? _activeLoan!.remainingDebt
// //         : maxDeduction;
// //
// //     _amountPaid = _totalAmount - _loanDeducted;
// //   }
// //
// //   void _clearForm({String? coverage}) {
// //     print('coverage: $coverage');
// //     _baleTagController.clear();
// //     _massController.clear();
// //     if (coverage!='partial') {
// //       _selectedCrop = null;
// //     }
// //     _selectedGrade = null;
// //     _currentPrice = null;
// //   }
// //
// //   Future<void> _completePurchase() async {
// //     if (_selectedFarmer == null || _accumulatedBales.isEmpty) {
// //       _showSnackBar('Please select a farmer and add at least one bale');
// //       return;
// //     }
// //
// //     setState(() => _isLoading = true);
// //
// //     try {
// //       final authProvider = context.read<AuthProvider>();
// //       final user = authProvider.currentUser;
// //       final now = DateTime.now();
// //       final receiptNumber = 'PUR-${AppConfig.deviceId}-${now.millisecondsSinceEpoch}';
// //
// //       // Convert BaleFormData to Bale objects
// //       final bales = _accumulatedBales.map((baleForm) => Bale(
// //         baleTag: baleForm.baleTag,
// //         purchaseId: 0,
// //         cropId: baleForm.cropId,
// //         gradeId: baleForm.gradeId,
// //         mass: baleForm.mass,
// //         price: baleForm.price,
// //         totalAmount: baleForm.totalAmount,
// //         warehouseId: user?.warehouseId ?? 1,
// //         status: 'purchased',
// //         createdAt: now,
// //         updatedAt: now,
// //         deviceId: AppConfig.deviceId,
// //       )).toList();
// //
// //       final purchase = Purchase(
// //         receiptNumber: receiptNumber,
// //         farmerId: _selectedFarmer!.id!,
// //         buyerId: user?.id ?? 1,
// //         clerkId: user?.id ?? 1,
// //         warehouseId: user?.warehouseId ?? 1,
// //         totalMass: _totalMass,
// //         totalAmount: _totalAmount,
// //         loanDeducted: _loanDeducted,
// //         amountPaid: _amountPaid,
// //         purchaseDate: now,
// //         createdAt: now,
// //         updatedAt: now,
// //         deviceId: AppConfig.deviceId,
// //         bales: bales,
// //         farmer: _selectedFarmer,
// //       );
// //
// //       // Create purchase with loan deduction if applicable
// //       await _purchaseRepository.createPurchaseWithLoanDeduction(
// //         purchase,
// //         bales,
// //         farmerLoanId: _activeLoan?.id,
// //         loanDeducted: _loanDeducted,
// //       );
// //
// //       // Trigger sync
// //       if (mounted) {
// //         context.read<SyncProvider>().markPendingSync();
// //       }
// //
// //       _showReceipt(purchase);
// //
// //       setState(() {
// //         _selectedFarmer = null;
// //         _activeLoan = null;
// //         _accumulatedBales.clear();
// //         _totalAmount = 0;
// //         _totalMass = 0;
// //         _loanDeducted = 0;
// //         _amountPaid = 0;
// //       });
// //
// //       _clearForm();
// //     } catch (e) {
// //       ErrorHandler.logError(e, null, screen: 'BuyingScreen', action: 'completePurchase');
// //       _showSnackBar('Error: ${e.toString()}', isError: true);
// //     } finally {
// //       setState(() => _isLoading = false);
// //     }
// //   }
// //
// //   void _showReceipt(Purchase purchase) {
// //     showModalBottomSheet(
// //       context: context,
// //       isScrollControlled: true,
// //       backgroundColor: Colors.transparent,
// //       builder: (context) => ReceiptBottomSheet(
// //         purchase: purchase,
// //         activeLoan: _activeLoan,
// //         deductionPercentage: _deductionPercentage,
// //       ),
// //     );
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
// //   @override
// //   Widget build(BuildContext context) {
// //     final theme = Theme.of(context);
// //     final authProvider = context.watch<AuthProvider>();
// //
// //     return FadeTransition(
// //       opacity: _fadeAnimation,
// //       child: Scaffold(
// //         appBar: AnimatedAppBar(
// //           title: 'Buying Form',
// //           actions: [
// //             IconButton(
// //               icon: const Icon(Icons.receipt_outlined),
// //               onPressed: () => Navigator.pushNamed(context, '/receipts'),
// //             ),
// //           ],
// //         ),
// //         body: Form(
// //           key: _formKey,
// //           child: Column(
// //             children: [
// //               _buildBuyerInfoCard(authProvider.currentUser),
// //               Expanded(
// //                 child: SingleChildScrollView(
// //                   padding: const EdgeInsets.all(16),
// //                   child: Column(
// //                     crossAxisAlignment: CrossAxisAlignment.start,
// //                     children: [
// //                       _buildFarmerSection(),
// //                       const SizedBox(height: 24),
// //                       _buildBaleEntryForm(theme),
// //                       const SizedBox(height: 24),
// //                       if (_activeLoan != null) _buildLoanInfoCard(theme),
// //                       const SizedBox(height: 16),
// //                       if (_accumulatedBales.isNotEmpty)
// //                         _buildAccumulatedBalesList(theme),
// //                     ],
// //                   ),
// //                 ),
// //               ),
// //               _buildBottomBar(theme),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// //
// //   Widget _buildBuyerInfoCard(User? user) {
// //     return Container(
// //       margin: const EdgeInsets.all(16),
// //       padding: const EdgeInsets.all(16),
// //       decoration: BoxDecoration(
// //         gradient: LinearGradient(
// //           colors: [
// //             Theme.of(context).colorScheme.primary.withOpacity(0.1),
// //             Theme.of(context).colorScheme.secondary.withOpacity(0.05),
// //           ],
// //         ),
// //         borderRadius: BorderRadius.circular(16),
// //         border: Border.all(
// //           color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
// //         ),
// //       ),
// //       child: Row(
// //         children: [
// //           CircleAvatar(
// //             radius: 24,
// //             backgroundColor: Theme.of(context).colorScheme.primary,
// //             child: Text(
// //               user?.firstName[0] ?? 'U',
// //               style: const TextStyle(
// //                 fontSize: 20,
// //                 fontWeight: FontWeight.bold,
// //                 color: Colors.white,
// //               ),
// //             ),
// //           ),
// //           const SizedBox(width: 16),
// //           Expanded(
// //             child: Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Text(
// //                   '${user?.firstName} ${user?.lastName}',
// //                   style: const TextStyle(
// //                     fontSize: 16,
// //                     fontWeight: FontWeight.bold,
// //                   ),
// //                 ),
// //                 Text(
// //                   user?.code ?? '',
// //                   style: TextStyle(
// //                     color: Colors.grey.shade600,
// //                     fontSize: 14,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           Container(
// //             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
// //             decoration: BoxDecoration(
// //               color: Theme.of(context).colorScheme.primary,
// //               borderRadius: BorderRadius.circular(20),
// //             ),
// //             child: Text(
// //               user?.role ?? '',
// //               style: const TextStyle(
// //                 color: Colors.white,
// //                 fontSize: 12,
// //                 fontWeight: FontWeight.w500,
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Widget _buildFarmerSection() {
// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         Text(
// //           'Select Farmer',
// //           style: TextStyle(
// //             fontSize: 16,
// //             fontWeight: FontWeight.w600,
// //             color: Colors.grey.shade700,
// //           ),
// //         ),
// //         const SizedBox(height: 12),
// //         SearchableDropdown<Farmer>(
// //           hintText: 'Search farmer by name or code',
// //           onSearch: _searchFarmer,
// //           onSelected: _selectFarmer,
// //           itemBuilder: (farmer) => ListTile(
// //             leading: CircleAvatar(
// //               backgroundColor: Theme.of(context).colorScheme.primaryContainer,
// //               child: Text(farmer.firstName[0]),
// //             ),
// //             title: Text('${farmer.firstName} ${farmer.lastName}'),
// //             subtitle: Text('${farmer.code} • Debt: TZS ${farmer.totalDebt?.toStringAsFixed(0) ?? '0'}'),
// //           ),
// //           displayValue: (farmer) => '${farmer.firstName} ${farmer.lastName} (${farmer.code})',
// //         ),
// //         if (_selectedFarmer != null) ...[
// //           const SizedBox(height: 12),
// //           _buildSelectedFarmerCard(),
// //         ],
// //       ],
// //     );
// //   }
// //
// //   Widget _buildSelectedFarmerCard() {
// //     return AnimatedContainer(
// //       duration: const Duration(milliseconds: 300),
// //       padding: const EdgeInsets.all(16),
// //       decoration: BoxDecoration(
// //         color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
// //         borderRadius: BorderRadius.circular(12),
// //         border: Border.all(
// //           color: Theme.of(context).colorScheme.primary,
// //         ),
// //       ),
// //       child: Row(
// //         children: [
// //           Icon(
// //             Icons.check_circle,
// //             color: Theme.of(context).colorScheme.primary,
// //           ),
// //           const SizedBox(width: 12),
// //           Expanded(
// //             child: Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Text(
// //                   '${_selectedFarmer!.firstName} ${_selectedFarmer!.lastName}',
// //                   style: const TextStyle(fontWeight: FontWeight.bold),
// //                 ),
// //                 Text(
// //                   'Total Debt: TZS ${_selectedFarmer!.totalDebt?.toStringAsFixed(0) ?? '0'}',
// //                   style: TextStyle(
// //                     color: (_selectedFarmer!.totalDebt ?? 0) > 0
// //                         ? Colors.orange.shade700
// //                         : Colors.green.shade700,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           TextButton(
// //             onPressed: () => setState(() {
// //               _selectedFarmer = null;
// //               _activeLoan = null;
// //             }),
// //             child: const Text('Change'),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Widget _buildLoanInfoCard(ThemeData theme) {
// //     return Container(
// //       padding: const EdgeInsets.all(16),
// //       decoration: BoxDecoration(
// //         color: Colors.orange.shade50,
// //         borderRadius: BorderRadius.circular(12),
// //         border: Border.all(color: Colors.orange.shade200),
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Row(
// //             children: [
// //               Icon(Icons.account_balance, color: Colors.orange.shade700),
// //               const SizedBox(width: 8),
// //               Text(
// //                 'Active Loan',
// //                 style: TextStyle(
// //                   fontWeight: FontWeight.bold,
// //                   color: Colors.orange.shade700,
// //                 ),
// //               ),
// //             ],
// //           ),
// //           const SizedBox(height: 12),
// //           Row(
// //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //             children: [
// //               Text('Total Debt:', style: TextStyle(color: Colors.grey.shade600)),
// //               Text(
// //                 'TZS ${_activeLoan!.totalAmount.toStringAsFixed(0)}',
// //                 style: const TextStyle(fontWeight: FontWeight.bold),
// //               ),
// //             ],
// //           ),
// //           const SizedBox(height: 4),
// //           Row(
// //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //             children: [
// //               Text('Remaining:', style: TextStyle(color: Colors.grey.shade600)),
// //               Text(
// //                 'TZS ${_activeLoan!.remainingDebt.toStringAsFixed(0)}',
// //                 style: TextStyle(
// //                   fontWeight: FontWeight.bold,
// //                   color: Colors.orange.shade700,
// //                 ),
// //               ),
// //             ],
// //           ),
// //           const SizedBox(height: 8),
// //           Row(
// //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //             children: [
// //               Text('Deduction (${_deductionPercentage.toStringAsFixed(0)}%):',
// //                   style: TextStyle(color: Colors.grey.shade600)),
// //               Text(
// //                 'TZS ${_loanDeducted.toStringAsFixed(0)}',
// //                 style: const TextStyle(fontWeight: FontWeight.w500),
// //               ),
// //             ],
// //           ),
// //           const SizedBox(height: 4),
// //           Row(
// //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //             children: [
// //               Text('Amount to Pay:', style: TextStyle(color: Colors.grey.shade600)),
// //               Text(
// //                 'TZS ${_amountPaid.toStringAsFixed(0)}',
// //                 style: TextStyle(
// //                   fontWeight: FontWeight.bold,
// //                   color: Colors.green.shade700,
// //                 ),
// //               ),
// //             ],
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Widget _buildBaleEntryForm(ThemeData theme) {
// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         Text(
// //           'Bale Details',
// //           style: TextStyle(
// //             fontSize: 16,
// //             fontWeight: FontWeight.w600,
// //             color: Colors.grey.shade700,
// //           ),
// //         ),
// //         const SizedBox(height: 12),
// //         Container(
// //           padding: const EdgeInsets.all(16),
// //           decoration: BoxDecoration(
// //             color: theme.cardColor,
// //             borderRadius: BorderRadius.circular(16),
// //             boxShadow: [
// //               BoxShadow(
// //                 color: Colors.black.withOpacity(0.05),
// //                 blurRadius: 10,
// //                 offset: const Offset(0, 4),
// //               ),
// //             ],
// //           ),
// //           child: Column(
// //             children: [
// //               TextFormField(
// //                 controller: _baleTagController,
// //                 decoration: const InputDecoration(
// //                   labelText: 'Bale Tag',
// //                   hintText: 'BL-2026-0001',
// //                   prefixIcon: Icon(Icons.qr_code_scanner),
// //                 ),
// //                 validator: (value) {
// //                   if (value == null || value.isEmpty) {
// //                     return 'Bale tag is required';
// //                   }
// //                   return null;
// //                 },
// //               ),
// //               const SizedBox(height: 16),
// //               Row(
// //                 children: [
// //                   Expanded(
// //                     child: SearchableDropdown<Crop>(
// //                       hintText: 'Select Crop',
// //                       displayValue: (crop) => crop.name,
// //                       onSearch: (query) async {
// //                         return await _cropRepository.searchCrops(query);
// //                       },
// //                       onSelected: (crop) {
// //                         setState(() {
// //                           _selectedCrop = crop;
// //                           _selectedGrade = null;
// //                           _currentPrice = null;
// //                         });
// //                       },
// //                       itemBuilder: (crop) => ListTile(
// //                         title: Text(crop.name),
// //                         subtitle: Text(crop.code),
// //                       ),
// //                     ),
// //                   ),
// //                   const SizedBox(width: 12),
// //                   Expanded(
// //                     child: SearchableDropdown<Grade>(
// //                       hintText: 'Select Grade',
// //                       displayValue: (grade) => grade.name,
// //                       onSearch: (query) async {
// //                         if (_selectedCrop == null) return [];
// //                         return await _gradeRepository.searchGrades(
// //                           query,
// //                           cropId: _selectedCrop!.id,
// //                         );
// //                       },
// //                       onSelected: (grade) async {
// //                         setState(() => _selectedGrade = grade);
// //
// //                         if (_selectedCrop != null) {
// //                           final price = await _priceRepository.getCurrentPrice(
// //                             _selectedCrop!.id!,
// //                             grade.id!,
// //                           );
// //                           setState(() => _currentPrice = price);
// //                         }
// //                       },
// //                       itemBuilder: (grade) => ListTile(
// //                         title: Text(grade.name),
// //                         subtitle: Text(grade.code),
// //                       ),
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //               const SizedBox(height: 16),
// //               Row(
// //                 children: [
// //                   Expanded(
// //                     child: TextFormField(
// //                       controller: _massController,
// //                       decoration: const InputDecoration(
// //                         labelText: 'Mass (kg)',
// //                         hintText: '50.00',
// //                         prefixIcon: Icon(Icons.scale),
// //                       ),
// //                       keyboardType: TextInputType.number,
// //                       validator: (value) {
// //                         if (value == null || value.isEmpty) {
// //                           return 'Mass is required';
// //                         }
// //                         final mass = double.tryParse(value);
// //                         if (mass == null || mass <= 0) {
// //                           return 'Invalid mass';
// //                         }
// //                         return null;
// //                       },
// //                     ),
// //                   ),
// //                   const SizedBox(width: 12),
// //                   Expanded(
// //                     child: Container(
// //                       padding: const EdgeInsets.all(12),
// //                       decoration: BoxDecoration(
// //                         color: theme.colorScheme.primaryContainer.withOpacity(0.3),
// //                         borderRadius: BorderRadius.circular(12),
// //                       ),
// //                       child: Column(
// //                         crossAxisAlignment: CrossAxisAlignment.start,
// //                         children: [
// //                           Text(
// //                             'Amount',
// //                             style: TextStyle(
// //                               fontSize: 12,
// //                               color: Colors.grey.shade600,
// //                             ),
// //                           ),
// //                           Text(
// //                             _currentPrice != null && _massController.text.isNotEmpty
// //                                 ? 'TZS ${_calculatedAmount.toStringAsFixed(0)}'
// //                                 : _currentPrice != null
// //                                 ? 'TZS ${_currentPrice}/kg'
// //                                 : 'Select crop & grade',
// //                             style: const TextStyle(
// //                               fontSize: 16,
// //                               fontWeight: FontWeight.bold,
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //               const SizedBox(height: 20),
// //               SizedBox(
// //                 width: double.infinity,
// //                 child: ElevatedButton.icon(
// //                   onPressed: _selectedFarmer == null ? null : _addBale,
// //                   icon: const Icon(Icons.add),
// //                   label: const Text('Add Bale'),
// //                 ),
// //               ),
// //             ],
// //           ),
// //         ),
// //       ],
// //     );
// //   }
// //
// //   Widget _buildAccumulatedBalesList(ThemeData theme) {
// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         Row(
// //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //           children: [
// //             Text(
// //               'Accumulated Bales (${_accumulatedBales.length})',
// //               style: TextStyle(
// //                 fontSize: 16,
// //                 fontWeight: FontWeight.w600,
// //                 color: Colors.grey.shade700,
// //               ),
// //             ),
// //             TextButton.icon(
// //               onPressed: () {
// //                 setState(() {
// //                   _accumulatedBales.clear();
// //                   _calculateTotals();
// //                 });
// //               },
// //               icon: const Icon(Icons.delete_outline, size: 18),
// //               label: const Text('Clear All'),
// //             ),
// //           ],
// //         ),
// //         const SizedBox(height: 12),
// //         ListView.separated(
// //           shrinkWrap: true,
// //           physics: const NeverScrollableScrollPhysics(),
// //           itemCount: _accumulatedBales.length,
// //           separatorBuilder: (_, __) => const SizedBox(height: 8),
// //           itemBuilder: (context, index) {
// //             final bale = _accumulatedBales[index];
// //             return Dismissible(
// //               key: Key(bale.baleTag),
// //               direction: DismissDirection.endToStart,
// //               background: Container(
// //                 alignment: Alignment.centerRight,
// //                 padding: const EdgeInsets.only(right: 20),
// //                 decoration: BoxDecoration(
// //                   color: Colors.red,
// //                   borderRadius: BorderRadius.circular(12),
// //                 ),
// //                 child: const Icon(Icons.delete, color: Colors.white),
// //               ),
// //               onDismissed: (_) {
// //                 setState(() {
// //                   _accumulatedBales.removeAt(index);
// //                   _calculateTotals();
// //                 });
// //               },
// //               child: Container(
// //                 padding: const EdgeInsets.all(12),
// //                 decoration: BoxDecoration(
// //                   color: theme.cardColor,
// //                   borderRadius: BorderRadius.circular(12),
// //                   border: Border.all(color: Colors.grey.shade200),
// //                 ),
// //                 child: Row(
// //                   children: [
// //                     Container(
// //                       width: 40,
// //                       height: 40,
// //                       decoration: BoxDecoration(
// //                         color: theme.colorScheme.primary.withOpacity(0.1),
// //                         borderRadius: BorderRadius.circular(8),
// //                       ),
// //                       child: Icon(
// //                         Icons.inventory_2_outlined,
// //                         color: theme.colorScheme.primary,
// //                       ),
// //                     ),
// //                     const SizedBox(width: 12),
// //                     Expanded(
// //                       child: Column(
// //                         crossAxisAlignment: CrossAxisAlignment.start,
// //                         children: [
// //                           Text(
// //                             bale.baleTag,
// //                             style: const TextStyle(fontWeight: FontWeight.bold),
// //                           ),
// //                           Text(
// //                             '${bale.mass} kg • TZS ${bale.totalAmount.toStringAsFixed(0)}',
// //                             style: TextStyle(color: Colors.grey.shade600),
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                     Column(
// //                       crossAxisAlignment: CrossAxisAlignment.end,
// //                       children: [
// //                         Text(
// //                           'TZS ${bale.totalAmount.toStringAsFixed(0)}',
// //                           style: TextStyle(
// //                             fontWeight: FontWeight.bold,
// //                             color: theme.colorScheme.primary,
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             );
// //           },
// //         ),
// //       ],
// //     );
// //   }
// //
// //   Widget _buildBottomBar(ThemeData theme) {
// //     return Container(
// //       padding: const EdgeInsets.all(16),
// //       decoration: BoxDecoration(
// //         color: theme.scaffoldBackgroundColor,
// //         boxShadow: [
// //           BoxShadow(
// //             color: Colors.black.withOpacity(0.05),
// //             blurRadius: 10,
// //             offset: const Offset(0, -4),
// //           ),
// //         ],
// //       ),
// //       child: SafeArea(
// //         child: Column(
// //           mainAxisSize: MainAxisSize.min,
// //           children: [
// //             Row(
// //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //               children: [
// //                 Column(
// //                   crossAxisAlignment: CrossAxisAlignment.start,
// //                   children: [
// //                     Text(
// //                       'Total Mass',
// //                       style: TextStyle(
// //                         fontSize: 14,
// //                         color: Colors.grey.shade600,
// //                       ),
// //                     ),
// //                     Text(
// //                       '${_totalMass.toStringAsFixed(2)} kg',
// //                       style: const TextStyle(
// //                         fontSize: 18,
// //                         fontWeight: FontWeight.bold,
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //                 Column(
// //                   crossAxisAlignment: CrossAxisAlignment.end,
// //                   children: [
// //                     Text(
// //                       'Total Amount',
// //                       style: TextStyle(
// //                         fontSize: 14,
// //                         color: Colors.grey.shade600,
// //                       ),
// //                     ),
// //                     Text(
// //                       'TZS ${_totalAmount.toStringAsFixed(0)}',
// //                       style: TextStyle(
// //                         fontSize: 20,
// //                         fontWeight: FontWeight.bold,
// //                         color: theme.colorScheme.primary,
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ],
// //             ),
// //             if (_activeLoan != null && _loanDeducted > 0) ...[
// //               const SizedBox(height: 8),
// //               Row(
// //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                 children: [
// //                   Text(
// //                     'Loan Deducted (${_deductionPercentage.toStringAsFixed(0)}%)',
// //                     style: TextStyle(color: Colors.orange.shade700),
// //                   ),
// //                   Text(
// //                     'TZS ${_loanDeducted.toStringAsFixed(0)}',
// //                     style: TextStyle(
// //                       fontWeight: FontWeight.bold,
// //                       color: Colors.orange.shade700,
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //               const SizedBox(height: 4),
// //               Row(
// //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                 children: [
// //                   const Text(
// //                     'Amount to Pay',
// //                     style: TextStyle(fontWeight: FontWeight.bold),
// //                   ),
// //                   Text(
// //                     'TZS ${_amountPaid.toStringAsFixed(0)}',
// //                     style: TextStyle(
// //                       fontWeight: FontWeight.bold,
// //                       color: Colors.green.shade700,
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ],
// //             const SizedBox(height: 16),
// //             SizedBox(
// //               width: double.infinity,
// //               child: ElevatedButton(
// //                 onPressed: _isLoading ? null : _completePurchase,
// //                 style: ElevatedButton.styleFrom(
// //                   padding: const EdgeInsets.symmetric(vertical: 16),
// //                   backgroundColor: theme.colorScheme.primary,
// //                   foregroundColor: Colors.white,
// //                 ),
// //                 child: _isLoading
// //                     ? const SizedBox(
// //                   height: 20,
// //                   width: 20,
// //                   child: CircularProgressIndicator(
// //                     strokeWidth: 2,
// //                     color: Colors.white,
// //                   ),
// //                 )
// //                     : const Text(
// //                   'Complete Purchase',
// //                   style: TextStyle(fontSize: 16),
// //                 ),
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }
// //
// // class BaleFormData {
// //   final String baleTag;
// //   final double mass;
// //   final int cropId;
// //   final int gradeId;
// //   final double price;
// //
// //   BaleFormData({
// //     required this.baleTag,
// //     required this.mass,
// //     required this.cropId,
// //     required this.gradeId,
// //     required this.price,
// //   });
// //
// //   double get totalAmount => mass * price;
// // }
// //
// // class ReceiptBottomSheet extends StatelessWidget {
// //   final Purchase purchase;
// //   final FarmerLoan? activeLoan;
// //   final double deductionPercentage;
// //
// //   const ReceiptBottomSheet({
// //     super.key,
// //     required this.purchase,
// //     this.activeLoan,
// //     this.deductionPercentage = 30.0,
// //   });
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     final theme = Theme.of(context);
// //
// //     return Container(
// //       height: MediaQuery.of(context).size.height * 0.8,
// //       decoration: BoxDecoration(
// //         color: theme.scaffoldBackgroundColor,
// //         borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
// //       ),
// //       child: Column(
// //         children: [
// //           Container(
// //             margin: const EdgeInsets.only(top: 12),
// //             width: 40,
// //             height: 4,
// //             decoration: BoxDecoration(
// //               color: Colors.grey.shade300,
// //               borderRadius: BorderRadius.circular(2),
// //             ),
// //           ),
// //           Padding(
// //             padding: const EdgeInsets.all(20),
// //             child: Column(
// //               children: [
// //                 Container(
// //                   width: 60,
// //                   height: 60,
// //                   decoration: BoxDecoration(
// //                     color: Colors.green.shade100,
// //                     shape: BoxShape.circle,
// //                   ),
// //                   child: Icon(
// //                     Icons.check_circle,
// //                     size: 40,
// //                     color: Colors.green.shade700,
// //                   ),
// //                 ),
// //                 const SizedBox(height: 12),
// //                 const Text(
// //                   'Purchase Completed!',
// //                   style: TextStyle(
// //                     fontSize: 20,
// //                     fontWeight: FontWeight.bold,
// //                   ),
// //                 ),
// //                 Text(
// //                   purchase.receiptNumber,
// //                   style: TextStyle(color: Colors.grey.shade600),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           Expanded(
// //             child: ListView(
// //               padding: const EdgeInsets.symmetric(horizontal: 20),
// //               children: [
// //                 _buildInfoRow('Farmer', purchase.farmer?.fullName ?? 'N/A'),
// //                 _buildInfoRow('Date', _formatDate(purchase.purchaseDate)),
// //                 _buildInfoRow('Total Mass', '${purchase.totalMass.toStringAsFixed(2)} kg'),
// //                 const Divider(height: 24),
// //                 Text(
// //                   'Bales (${purchase.bales?.length ?? 0})',
// //                   style: const TextStyle(fontWeight: FontWeight.bold),
// //                 ),
// //                 const SizedBox(height: 8),
// //                 ...?purchase.bales?.map((bale) => Card(
// //                   margin: const EdgeInsets.only(bottom: 8),
// //                   shape: RoundedRectangleBorder(
// //                     borderRadius: BorderRadius.circular(12),
// //                   ),
// //                   child: ListTile(
// //                     leading: CircleAvatar(
// //                       backgroundColor: theme.colorScheme.primaryContainer,
// //                       child: const Icon(Icons.inventory_2, size: 18),
// //                     ),
// //                     title: Text(bale.baleTag),
// //                     subtitle: Text(
// //                       '${bale.mass.toStringAsFixed(2)} kg @ TZS ${bale.price}/kg',
// //                       style: const TextStyle(fontSize: 12),
// //                     ),
// //                     trailing: Text(
// //                       'TZS ${bale.totalAmount.toStringAsFixed(0)}',
// //                       style: const TextStyle(fontWeight: FontWeight.bold),
// //                     ),
// //                   ),
// //                 )),
// //                 const Divider(height: 24),
// //                 if (activeLoan != null) ...[
// //                   _buildInfoRow('Total Debt', 'TZS ${activeLoan!.totalAmount.toStringAsFixed(0)}'),
// //                   _buildInfoRow('Loan Deducted (${deductionPercentage.toStringAsFixed(0)}%)',
// //                       'TZS ${purchase.loanDeducted.toStringAsFixed(0)}'),
// //                   _buildInfoRow('Remaining Debt',
// //                       'TZS ${(activeLoan!.remainingDebt - purchase.loanDeducted).toStringAsFixed(0)}'),
// //                 ],
// //                 _buildInfoRow('Amount Paid to Farmer', 'TZS ${purchase.amountPaid.toStringAsFixed(0)}', isHighlighted: true),
// //               ],
// //             ),
// //           ),
// //           Container(
// //             padding: const EdgeInsets.all(20),
// //             decoration: BoxDecoration(
// //               color: theme.cardColor,
// //               border: Border(top: BorderSide(color: Colors.grey.shade200)),
// //             ),
// //             child: Row(
// //               children: [
// //                 Expanded(
// //                   child: OutlinedButton.icon(
// //                     onPressed: () => Navigator.pop(context),
// //                     icon: const Icon(Icons.close),
// //                     label: const Text('Close'),
// //                   ),
// //                 ),
// //                 const SizedBox(width: 12),
// //                 Expanded(
// //                   child: ElevatedButton.icon(
// //                     onPressed: () {
// //                       Navigator.pop(context);
// //                     },
// //                     icon: const Icon(Icons.print),
// //                     label: const Text('Print'),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Widget _buildInfoRow(String label, String value, {bool isHighlighted = false}) {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 4),
// //       child: Row(
// //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //         children: [
// //           Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
// //           Text(
// //             value,
// //             style: TextStyle(
// //               fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w500,
// //               fontSize: isHighlighted ? 16 : 14,
// //               color: isHighlighted ? Colors.green.shade700 : null,
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   String _formatDate(DateTime date) {
// //     return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
// //   }
// // }
// // lib/screens/operations/buying_screen.dart
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:ukulima_mobile_v1/config/app_config.dart';
// import 'package:ukulima_mobile_v1/core/database/app_database.dart';
// import 'package:ukulima_mobile_v1/core/services/printing_service.dart';
// import 'package:ukulima_mobile_v1/models/bale.dart';
// import 'package:ukulima_mobile_v1/models/crop.dart';
// import 'package:ukulima_mobile_v1/models/grade.dart';
// import 'package:ukulima_mobile_v1/models/purchase.dart';
// import 'package:ukulima_mobile_v1/models/user.dart';
// import 'package:ukulima_mobile_v1/repositories/crop_repository.dart';
// import 'package:ukulima_mobile_v1/repositories/grade_repository.dart';
// import 'package:ukulima_mobile_v1/repositories/price_repository.dart';
// import 'package:ukulima_mobile_v1/repositories/loan_repository.dart';
// import '../../providers/auth_provider.dart';
// import '../../providers/sync_provider.dart';
// import '../../repositories/purchase_repository.dart';
// import '../../models/farmer.dart';
// import '../../models/loan.dart';
// import '../../widgets/common/animated_app_bar.dart';
// import '../../widgets/forms/searchable_dropdown.dart';
// import '../../repositories/farmer_repository.dart';
// import '../../config/constants.dart';
// import '../../core/utils/error_handler.dart';
//
// class BuyingScreen extends StatefulWidget {
//   const BuyingScreen({super.key});
//
//   @override
//   State<BuyingScreen> createState() => _BuyingScreenState();
// }
//
// class _BuyingScreenState extends State<BuyingScreen>
//     with SingleTickerProviderStateMixin {
// // Add this field to the state
//   List<Map<String, dynamic>> _loanDeductionBreakdown = [];
//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;
//
//   final PurchaseRepository _purchaseRepository = PurchaseRepository();
//   final FarmerRepository _farmerRepository = FarmerRepository();
//   final CropRepository _cropRepository = CropRepository();
//   final GradeRepository _gradeRepository = GradeRepository();
//   final PriceRepository _priceRepository = PriceRepository();
//   final LoanRepository _loanRepository = LoanRepository();
//
//   Farmer? _selectedFarmer;
//   List<FarmerLoan> _activeLoans = [];  // 🔥 Changed to list
//   final List<BaleFormData> _accumulatedBales = [];
//   final _formKey = GlobalKey<FormState>();
//
//   // Form controllers
//   final _baleTagController = TextEditingController();
//   final _massController = TextEditingController();
//
//   Crop? _selectedCrop;
//   Grade? _selectedGrade;
//   double? _currentPrice;
//
//   bool _isLoading = false;
//   double _totalAmount = 0;
//   double _totalMass = 0;
//
//   // Loan deduction settings
//   double _deductionPercentage = 30.0;
//   double _loanDeducted = 0;
//   double _amountPaid = 0;
//   // 🔥 ADD THESE FIELDS:
//   List<Crop> _crops = [];
//   List<Grade> _grades = [];
//
//   // 🔥 ADD THESE METHODS to load crops and grades:
//   Future<void> _loadCropsAndGrades() async {
//     try {
//       final crops = await _cropRepository.getCrops();
//       final grades = await _gradeRepository.getGrades();
//       setState(() {
//         _crops = crops;
//         _grades = grades;
//       });
//     } catch (e) {
//       ErrorHandler.logError(e, null, screen: 'BuyingScreen', action: 'loadCropsAndGrades');
//     }
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     _animationController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 600),
//     );
//     _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
//       CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
//     );
//     _animationController.forward();
//
//     _massController.addListener(() {
//       setState(() {});
//     });
//
//     _loadDeductionSettings();
//     _loadCropsAndGrades(); // 🔥 ADD THIS
//   }
//
//   Future<void> _loadDeductionSettings() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final settings = prefs.getString(AppConstants.keySettings);
//       if (settings != null) {
//         setState(() {
//           _deductionPercentage = 30.0;
//         });
//       }
//     } catch (e) {
//       ErrorHandler.logError(e, null, screen: 'BuyingScreen', action: 'loadDeductionSettings');
//     }
//   }
//
//
// // 🔥 DROPDOWN with initial options display
//   Future<List<Crop>> _searchCrops2(String query) async {
//     final allCrops = await _cropRepository.getCrops();
//     if (query.isEmpty) {
//       return allCrops; // Show all crops when dropdown opens
//     }
//     return allCrops.where((c) =>
//     c.name.toLowerCase().contains(query.toLowerCase()) ||
//         c.code.toLowerCase().contains(query.toLowerCase())
//     ).toList();
//   }
//
//   Future<List<Grade>> _searchGrades1(String query) async {
//     if (_selectedCrop == null) return [];
//     final allGrades = await _gradeRepository.getGrades();
//     if (query.isEmpty) {
//       return allGrades;
//     }
//     return allGrades.where((g) =>
//     g.name.toLowerCase().contains(query.toLowerCase()) ||
//         g.code.toLowerCase().contains(query.toLowerCase())
//     ).toList();
//   }
//   // 🔥 ADD/UPDATE _searchCrops method:
//   Future<List<Crop>> _searchCrops(String query) async {
//     if (_crops.isEmpty) {
//       _crops = await _cropRepository.getCrops();
//     }
//     if (query.isEmpty) {
//       return _crops; // Show all crops when dropdown opens
//     }
//     return _crops.where((c) =>
//     c.name.toLowerCase().contains(query.toLowerCase()) ||
//         (c.code ?? '').toLowerCase().contains(query.toLowerCase())
//     ).toList();
//   }
//
//   // 🔥 ADD/UPDATE _searchGrades method:
//   Future<List<Grade>> _searchGrades(String query) async {
//     if (_selectedCrop == null) return [];
//     if (_grades.isEmpty) {
//       _grades = await _gradeRepository.getGrades();
//     }
//     if (query.isEmpty) {
//       return _grades;
//     }
//     return _grades.where((g) =>
//     g.name.toLowerCase().contains(query.toLowerCase()) ||
//         (g.code ?? '').toLowerCase().contains(query.toLowerCase())
//     ).toList();
//   }
//
//
//   @override
//   void dispose() {
//     _animationController.dispose();
//     _baleTagController.dispose();
//     _massController.dispose();
//     super.dispose();
//   }
//
//   double get _calculatedAmount {
//     final mass = double.tryParse(_massController.text);
//     if (mass == null || _currentPrice == null) return 0;
//     return mass * _currentPrice!;
//   }
//
//   // 🔥 Get total remaining debt across all active loans
//   double get _totalActiveDebt {
//     double total = 0;
//     for (final loan in _activeLoans) {
//       total += loan.remainingDebt;
//     }
//     return total;
//   }
//
//   // 🔥 Get the primary active loan (highest remaining debt)
//   FarmerLoan? get _primaryActiveLoan {
//     if (_activeLoans.isEmpty) return null;
//     final sorted = List<FarmerLoan>.from(_activeLoans)
//       ..sort((a, b) => b.remainingDebt.compareTo(a.remainingDebt));
//     return sorted.first;
//   }
//
//   Future<List<Farmer>> _searchFarmer(String query) async {
//     if (query.length < 2) return [];
//
//     try {
//       final authProvider = context.read<AuthProvider>();
//       final locationId = authProvider.currentUser?.locationId;
//       return await _farmerRepository.searchFarmers(query, locationId: locationId);
//     } catch (e) {
//       ErrorHandler.logError(e, null, screen: 'BuyingScreen', action: 'searchFarmer');
//       return [];
//     }
//   }
//
//   Future<void> _selectFarmer(Farmer farmer) async {
//     setState(() {
//       _selectedFarmer = farmer;
//       _activeLoans = [];
//       _loanDeducted = 0;
//       _amountPaid = _totalAmount;
//     });
//
//     // 🔥 Check for ALL active loans
//     try {
//       final activeLoans = await _loanRepository.getActiveLoans(farmer.id!);
//       setState(() {
//         _activeLoans = activeLoans;
//       });
//       _calculateTotals();
//     } catch (e) {
//       ErrorHandler.logError(e, null, screen: 'BuyingScreen', action: 'getActiveLoans');
//     }
//   }
//
//   // Future<void> _addBale() async {
//   //   if (!_formKey.currentState!.validate()) return;
//   //   if (_currentPrice == null) {
//   //     _showSnackBar('Price not set for selected crop & grade', isError: true);
//   //     return;
//   //   }
//   //
//   //   final existingTag = _accumulatedBales.any((b) => b.baleTag == _baleTagController.text);
//   //   if (existingTag) {
//   //     _showSnackBar('Bale tag must be unique', isError: true);
//   //     return;
//   //   }
//   //
//   //   setState(() {
//   //     _accumulatedBales.add(BaleFormData(
//   //       baleTag: _baleTagController.text,
//   //       mass: double.parse(_massController.text),
//   //       cropId: _selectedCrop!.id!,
//   //       gradeId: _selectedGrade!.id!,
//   //       price: _currentPrice!,
//   //     ));
//   //
//   //     _calculateTotals();
//   //     _clearForm(coverage: 'partial');
//   //   });
//   // }
//   // 🔥 Updated _addBale with all validations
//   Future<void> _addBale() async {
//     // Validate form fields
//     if (!_formKey.currentState!.validate()) return;
//     if (_selectedFarmer == null) {
//       _showSnackBar('Please select a farmer', isError: true);
//       return;
//     }
//     if (_selectedCrop == null) {
//       _showSnackBar('Please select a crop', isError: true);
//       return;
//     }
//     if (_selectedGrade == null) {
//       _showSnackBar('Please select a grade', isError: true);
//       return;
//     }
//     if (_currentPrice == null || _currentPrice! <= 0) {
//       _showSnackBar('Invalid price for selected crop & grade', isError: true);
//       return;
//     }
//
//     // Validate mass
//     final massText = _massController.text.trim();
//     if (massText.isEmpty) {
//       _showSnackBar('Please enter mass', isError: true);
//       return;
//     }
//     final mass = double.tryParse(massText);
//     if (mass == null || mass <= 0) {
//       _showSnackBar('Mass must be greater than 0', isError: true);
//       return;
//     }
//
//     // Validate bale tag
//     final tag = _baleTagController.text.trim();
//     if (tag.isEmpty) {
//       _showSnackBar('Please enter bale tag', isError: true);
//       return;
//     }
//
//     // Check duplicate
//     final isDuplicate = await _isBaleTagDuplicate(tag);
//     if (isDuplicate) {
//       _showSnackBar('Bale tag already exists', isError: true);
//       return;
//     }
//
//     // Validate crop exists in our list
//     final validCrop = _crops.any((c) => c.id == _selectedCrop!.id);
//     if (!validCrop) {
//       _showSnackBar('Invalid crop selected', isError: true);
//       return;
//     }
//
//     // Validate grade exists in our list
//     final validGrade = _grades.any((g) => g.id == _selectedGrade!.id);
//     if (!validGrade) {
//       _showSnackBar('Invalid grade selected', isError: true);
//       return;
//     }
//
//     setState(() {
//       _accumulatedBales.add(BaleFormData(
//         baleTag: tag,
//         mass: mass,
//         cropId: _selectedCrop!.id!,
//         gradeId: _selectedGrade!.id!,
//         price: _currentPrice!,
//       ));
//       _calculateTotals();
//       _clearForm(coverage: 'partial');
//     });
//   }
//
//   // 🔥 Edit bale from queue
//   void _editBale(BaleFormData bale) {
//     setState(() {
//       _baleTagController.text = bale.baleTag;
//       _massController.text = bale.mass.toString();
//       _selectedCrop = _crops.firstWhere((c) => c.id == bale.cropId);
//       _selectedGrade = _grades.firstWhere((g) => g.id == bale.gradeId);
//       _currentPrice = bale.price;
//
//       // Remove from queue for editing
//       _accumulatedBales.remove(bale);
//       _calculateTotals();
//     });
//
//     // Scroll to form
//     _showSnackBar('Editing bale: ${bale.baleTag}');
//   }
//
//   // 🔥 Delete bale from queue
//   void _deleteBale(BaleFormData bale) {
//     setState(() {
//       _accumulatedBales.remove(bale);
//       _calculateTotals();
//     });
//     _showSnackBar('Bale removed: ${bale.baleTag}');
//   }
//
//   void _calculateTotals() {
//     _totalMass = _accumulatedBales.fold(0, (sum, b) => sum + b.mass);
//     _totalAmount = _accumulatedBales.fold(0, (sum, b) => sum + b.totalAmount);
//     _calculateLoanDeduction();
//   }
//
//   // void _calculateLoanDeduction() {
//   //   if (_activeLoans.isEmpty || _totalActiveDebt <= 0) {
//   //     _loanDeducted = 0;
//   //     _amountPaid = _totalAmount;
//   //     return;
//   //   }
//   //
//   //   final maxDeduction = (_totalAmount * _deductionPercentage) / 100;
//   //   _loanDeducted = maxDeduction > _totalActiveDebt ? _totalActiveDebt : maxDeduction;
//   //   _amountPaid = _totalAmount - _loanDeducted;
//   // }
//   // 🔥 Multi-loan deduction cascade
//   void _calculateLoanDeduction() {
//     if (_activeLoans.isEmpty || _totalActiveDebt <= 0) {
//       _loanDeducted = 0;
//       _amountPaid = _totalAmount;
//       _loanDeductionBreakdown.clear();
//       return;
//     }
//
//     final maxDeduction = (_totalAmount * _deductionPercentage) / 100;
//     var remainingDeduction = maxDeduction > _totalActiveDebt ? _totalActiveDebt : maxDeduction;
//
//     _loanDeductionBreakdown.clear();
//
//     // Sort loans by remaining debt (pay smallest first or largest first - business rule)
//     final sortedLoans = List<FarmerLoan>.from(_activeLoans)
//       ..sort((a, b) => a.remainingDebt.compareTo(b.remainingDebt));
//
//     for (final loan in sortedLoans) {
//       if (remainingDeduction <= 0) break;
//
//       final deductFromThis = remainingDeduction > loan.remainingDebt
//           ? loan.remainingDebt
//           : remainingDeduction;
//
//       _loanDeductionBreakdown.add({
//         'loanId': loan.id,
//         'deducted': deductFromThis,
//         'remaining': loan.remainingDebt - deductFromThis,
//       });
//
//       remainingDeduction -= deductFromThis;
//     }
//
//     _loanDeducted = maxDeduction - remainingDeduction;
//     _amountPaid = _totalAmount - _loanDeducted;
//   }
//
//   void _clearForm({String? coverage}) {
//     _baleTagController.clear();
//     _massController.clear();
//     if (coverage != 'partial') {
//       _selectedCrop = null;
//     }
//     _selectedGrade = null;
//     _currentPrice = null;
//   }
//
//   Future<void> _completePurchase() async {
//     if (_selectedFarmer == null || _accumulatedBales.isEmpty) {
//       _showSnackBar('Please select a farmer and add at least one bale');
//       return;
//     }
//
//     setState(() => _isLoading = true);
//
//     try {
//       final authProvider = context.read<AuthProvider>();
//       final user = authProvider.currentUser;
//       final now = DateTime.now();
//       final receiptNumber = 'PUR-${AppConfig.deviceId}-${now.millisecondsSinceEpoch}';
//
//       final bales = _accumulatedBales.map((baleForm) => Bale(
//         baleTag: baleForm.baleTag,
//         purchaseId: 0,
//         cropId: baleForm.cropId,
//         gradeId: baleForm.gradeId,
//         mass: baleForm.mass,
//         price: baleForm.price,
//         totalAmount: baleForm.totalAmount,
//         warehouseId: user?.warehouseId ?? 1,
//         status: 'purchased',
//         createdAt: now,
//         updatedAt: now,
//         deviceId: AppConfig.deviceId,
//       )).toList();
//
//       final purchase = Purchase(
//         receiptNumber: receiptNumber,
//         farmerId: _selectedFarmer!.id!,
//         buyerId: user?.id ?? 1,
//         clerkId: user?.id ?? 1,
//         warehouseId: user?.warehouseId ?? 1,
//         totalMass: _totalMass,
//         totalAmount: _totalAmount,
//         loanDeducted: _loanDeducted,
//         amountPaid: _amountPaid,
//         purchaseDate: now,
//         createdAt: now,
//         updatedAt: now,
//         deviceId: AppConfig.deviceId,
//         bales: bales,
//         farmer: _selectedFarmer,
//       );
//
//       // 🔥 Deduct from the primary active loan
//       final primaryLoanId = _primaryActiveLoan?.id;
//
//       await _purchaseRepository.createPurchaseWithLoanDeduction(
//         purchase,
//         bales,
//         farmerLoanId: primaryLoanId,
//         loanDeducted: _loanDeducted,
//       );
//
//       if (mounted) {
//         context.read<SyncProvider>().markPendingSync();
//       }
//
//       _showReceipt(purchase);
//
//       setState(() {
//         _selectedFarmer = null;
//         _activeLoans = [];
//         _accumulatedBales.clear();
//         _totalAmount = 0;
//         _totalMass = 0;
//         _loanDeducted = 0;
//         _amountPaid = 0;
//       });
//
//       _clearForm();
//     } catch (e) {
//       ErrorHandler.logError(e, null, screen: 'BuyingScreen', action: 'completePurchase');
//       _showSnackBar('Error: ${e.toString()}', isError: true);
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }
//
//   void _showReceipt(Purchase purchase) {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (context) => ReceiptBottomSheet(
//         purchase: purchase,
//         activeLoans: _activeLoans,
//         deductionPercentage: _deductionPercentage,
//         totalActiveDebt: _totalActiveDebt,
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
//
//   Future<List<Farmer>> _searchFarmerWithAll(String query) async {
//     if (query.isEmpty) {
//       // Show all farmers when dropdown first opens
//       final authProvider = context.read<AuthProvider>();
//       final locationId = authProvider.currentUser?.locationId;
//       return await _farmerRepository.getFarmers(locationId: locationId);
//     }
//     return _searchFarmer(query);
//   }
//
// // 🔥 Check for duplicate bale tag in both queue and database
//   Future<bool> _isBaleTagDuplicate(String tag) async {
//     // Check in accumulated queue
//     if (_accumulatedBales.any((b) => b.baleTag == tag)) {
//       return true;
//     }
//     // Check in local database
//     final db = await AppDatabase().database;
//     final result = await db.query('bales', where: 'baleTag = ?', whereArgs: [tag]);
//     return result.isNotEmpty;
//   }
//
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final authProvider = context.watch<AuthProvider>();
//
//     return FadeTransition(
//       opacity: _fadeAnimation,
//       child: Scaffold(
//         appBar: AnimatedAppBar(
//           title: 'Buying Form',
//           actions: [
//             IconButton(
//               icon: const Icon(Icons.receipt_outlined),
//               onPressed: () => Navigator.pushNamed(context, '/receipts'),
//             ),
//           ],
//         ),
//         body: Form(
//           key: _formKey,
//           child: Column(
//             children: [
//               _buildBuyerInfoCard(authProvider.currentUser),
//               Expanded(
//                 child: SingleChildScrollView(
//                   padding: const EdgeInsets.all(16),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       _buildFarmerSection(),
//                       const SizedBox(height: 24),
//                       _buildBaleEntryForm(theme),
//                       const SizedBox(height: 24),
//                       if (_activeLoans.isNotEmpty) _buildLoanInfoCard(theme),
//                       const SizedBox(height: 16),
//                       if (_accumulatedBales.isNotEmpty)
//                         _buildAccumulatedBalesList(theme),
//                     ],
//                   ),
//                 ),
//               ),
//               _buildBottomBar(theme),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildBuyerInfoCard(User? user) {
//     return Container(
//       margin: const EdgeInsets.all(16),
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             Theme.of(context).colorScheme.primary.withOpacity(0.1),
//             Theme.of(context).colorScheme.secondary.withOpacity(0.05),
//           ],
//         ),
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(
//           color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
//         ),
//       ),
//       child: Row(
//         children: [
//           CircleAvatar(
//             radius: 24,
//             backgroundColor: Theme.of(context).colorScheme.primary,
//             child: Text(
//               user?.firstName.isNotEmpty == true ? user!.firstName[0] : 'U',
//               style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
//             ),
//           ),
//           const SizedBox(width: 16),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text('${user?.firstName ?? ''} ${user?.lastName ?? ''}',
//                     style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
//                 Text(user?.code ?? '',
//                     style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
//               ],
//             ),
//           ),
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//             decoration: BoxDecoration(
//               color: Theme.of(context).colorScheme.primary,
//               borderRadius: BorderRadius.circular(20),
//             ),
//             child: Text(user?.role ?? '',
//                 style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500)),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildFarmerSection() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text('Select Farmer',
//             style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey.shade700)),
//         const SizedBox(height: 12),
//         SearchableDropdown<Farmer>(
//           hintText: 'Search farmer by name or code',
//           onSearch: _searchFarmer,
//           onSelected: _selectFarmer,
//           itemBuilder: (farmer) => ListTile(
//             leading: CircleAvatar(
//               backgroundColor: Theme.of(context).colorScheme.primaryContainer,
//               child: Text(farmer.firstName.isNotEmpty ? farmer.firstName[0] : 'F'),
//             ),
//             title: Text('${farmer.firstName} ${farmer.lastName}'),
//             subtitle: Text('${farmer.code} • Debt: TZS ${farmer.totalDebt?.toStringAsFixed(0) ?? '0'}'),
//           ),
//           displayValue: (farmer) => '${farmer.firstName} ${farmer.lastName} (${farmer.code})',
//         ),
//         if (_selectedFarmer != null) ...[
//           const SizedBox(height: 12),
//           _buildSelectedFarmerCard(),
//         ],
//       ],
//     );
//   }
//
//   Widget _buildSelectedFarmerCard() {
//     return AnimatedContainer(
//       duration: const Duration(milliseconds: 300),
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Theme.of(context).colorScheme.primary),
//       ),
//       child: Row(
//         children: [
//           Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text('${_selectedFarmer!.firstName} ${_selectedFarmer!.lastName}',
//                     style: const TextStyle(fontWeight: FontWeight.bold)),
//                 Text(
//                   'Total Debt: TZS ${_selectedFarmer!.totalDebt?.toStringAsFixed(0) ?? '0'}',
//                   style: TextStyle(
//                     color: (_selectedFarmer!.totalDebt ?? 0) > 0
//                         ? Colors.orange.shade700
//                         : Colors.green.shade700,
//                   ),
//                 ),
//                 // 🔥 Show active loans count
//                 if (_activeLoans.isNotEmpty)
//                   Text(
//                     '${_activeLoans.length} active loan${_activeLoans.length > 1 ? 's' : ''}',
//                     style: TextStyle(fontSize: 12, color: Colors.orange.shade600),
//                   ),
//               ],
//             ),
//           ),
//           TextButton(
//             onPressed: () => setState(() {
//               _selectedFarmer = null;
//               _activeLoans = [];
//             }),
//             child: const Text('Change'),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // 🔥 Updated to show multiple loans
//   Widget _buildLoanInfoCard(ThemeData theme) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.orange.shade50,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.orange.shade200),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(Icons.account_balance, color: Colors.orange.shade700),
//               const SizedBox(width: 8),
//               Text(
//                 'Active Loans (${_activeLoans.length})',
//                 style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange.shade700),
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           // Total summary
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text('Total Active Debt:', style: TextStyle(color: Colors.grey.shade600)),
//               Text('TZS ${_totalActiveDebt.toStringAsFixed(0)}',
//                   style: const TextStyle(fontWeight: FontWeight.bold)),
//             ],
//           ),
//           // Individual loans
//           if (_activeLoans.length > 1) ...[
//             const SizedBox(height: 8),
//             const Divider(),
//             const SizedBox(height: 8),
//             ..._activeLoans.map((loan) => Padding(
//               padding: const EdgeInsets.symmetric(vertical: 2),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text('Loan #${loan.id}', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
//                   Text('TZS ${loan.remainingDebt.toStringAsFixed(0)}',
//                       style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
//                 ],
//               ),
//             )),
//           ],
//           const SizedBox(height: 8),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text('Deduction (${_deductionPercentage.toStringAsFixed(0)}%):',
//                   style: TextStyle(color: Colors.grey.shade600)),
//               Text('TZS ${_loanDeducted.toStringAsFixed(0)}',
//                   style: const TextStyle(fontWeight: FontWeight.w500)),
//             ],
//           ),
//           const SizedBox(height: 4),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text('Amount to Pay:', style: TextStyle(color: Colors.grey.shade600)),
//               Text('TZS ${_amountPaid.toStringAsFixed(0)}',
//                   style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green.shade700)),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildBaleEntryForm(ThemeData theme) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text('Bale Details',
//             style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey.shade700)),
//         const SizedBox(height: 12),
//         Container(
//           padding: const EdgeInsets.all(16),
//           decoration: BoxDecoration(
//             color: theme.cardColor,
//             borderRadius: BorderRadius.circular(16),
//             boxShadow: [
//               BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
//             ],
//           ),
//           child: Column(
//             children: [
//               TextFormField(
//                 controller: _baleTagController,
//                 decoration: const InputDecoration(
//                   labelText: 'Bale Tag',
//                   hintText: 'BL-2026-0001',
//                   prefixIcon: Icon(Icons.qr_code_scanner),
//                 ),
//                 validator: (value) => value == null || value.isEmpty ? 'Bale tag is required' : null,
//               ),
//               const SizedBox(height: 16),
//               Row(
//                 children: [
//                   Expanded(
//                     child: SearchableDropdown<Crop>(
//                       hintText: 'Select Crop',
//                       displayValue: (crop) => crop.name,
//                       onSearch: (query) async => await _cropRepository.searchCrops(query),
//                       onSelected: (crop) {
//                         setState(() {
//                           _selectedCrop = crop;
//                           _selectedGrade = null;
//                           _currentPrice = null;
//                         });
//                       },
//                       itemBuilder: (crop) => ListTile(title: Text(crop.name), subtitle: Text(crop.code)),
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: SearchableDropdown<Grade>(
//                       hintText: 'Select Grade',
//                       displayValue: (grade) => grade.name,
//                       onSearch: (query) async {
//                         if (_selectedCrop == null) return [];
//                         return await _gradeRepository.searchGrades(query, cropId: _selectedCrop!.id);
//                       },
//                       onSelected: (grade) async {
//                         setState(() => _selectedGrade = grade);
//                         if (_selectedCrop != null) {
//                           final price = await _priceRepository.getCurrentPrice(_selectedCrop!.id!, grade.id!);
//                           setState(() => _currentPrice = price);
//                         }
//                       },
//                       itemBuilder: (grade) => ListTile(title: Text(grade.name), subtitle: Text(grade.code)),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 16),
//               Row(
//                 children: [
//                   Expanded(
//                     child: TextFormField(
//                       controller: _massController,
//                       decoration: const InputDecoration(
//                         labelText: 'Mass (kg)',
//                         hintText: '50.00',
//                         prefixIcon: Icon(Icons.scale),
//                       ),
//                       keyboardType: TextInputType.number,
//                       validator: (value) {
//                         if (value == null || value.isEmpty) return 'Mass is required';
//                         final mass = double.tryParse(value);
//                         if (mass == null || mass <= 0) return 'Invalid mass';
//                         return null;
//                       },
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: Container(
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         color: theme.colorScheme.primaryContainer.withOpacity(0.3),
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text('Amount', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
//                           Text(
//                             _currentPrice != null && _massController.text.isNotEmpty
//                                 ? 'TZS ${_calculatedAmount.toStringAsFixed(0)}'
//                                 : _currentPrice != null
//                                 ? 'TZS ${_currentPrice}/kg'
//                                 : 'Select crop & grade',
//                             style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 20),
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton.icon(
//                   onPressed: _selectedFarmer == null ? null : _addBale,
//                   icon: const Icon(Icons.add),
//                   label: const Text('Add Bale'),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildAccumulatedBalesList(ThemeData theme) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Text('Accumulated Bales (${_accumulatedBales.length})',
//                 style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey.shade700)),
//             TextButton.icon(
//               onPressed: () {
//                 setState(() {
//                   _accumulatedBales.clear();
//                   _calculateTotals();
//                 });
//               },
//               icon: const Icon(Icons.delete_outline, size: 18),
//               label: const Text('Clear All'),
//             ),
//           ],
//         ),
//         const SizedBox(height: 12),
//         ListView.separated(
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           itemCount: _accumulatedBales.length,
//           separatorBuilder: (_, __) => const SizedBox(height: 8),
//           itemBuilder: (context, index) {
//             final bale = _accumulatedBales[index];
//             return Dismissible(
//               key: Key(bale.baleTag),
//               direction: DismissDirection.endToStart,
//               background: Container(
//                 alignment: Alignment.centerRight,
//                 padding: const EdgeInsets.only(right: 20),
//                 decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(12)),
//                 child: const Icon(Icons.delete, color: Colors.white),
//               ),
//               onDismissed: (_) {
//                 setState(() {
//                   _accumulatedBales.removeAt(index);
//                   _calculateTotals();
//                 });
//               },
//               child: Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: theme.cardColor,
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(color: Colors.grey.shade200),
//                 ),
//                 child: Row(
//                   children: [
//                     Container(
//                       width: 40, height: 40,
//                       decoration: BoxDecoration(
//                         color: theme.colorScheme.primary.withOpacity(0.1),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: Icon(Icons.inventory_2_outlined, color: theme.colorScheme.primary),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(bale.baleTag, style: const TextStyle(fontWeight: FontWeight.bold)),
//                           Text('${bale.mass} kg • TZS ${bale.totalAmount.toStringAsFixed(0)}',
//                               style: TextStyle(color: Colors.grey.shade600)),
//                         ],
//                       ),
//                     ),
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.end,
//                       children: [
//                         Text('TZS ${bale.totalAmount.toStringAsFixed(0)}',
//                             style: TextStyle(fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           },
//         ),
//       ],
//     );
//   }
//
//   Widget _buildBottomBar(ThemeData theme) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: theme.scaffoldBackgroundColor,
//         boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -4))],
//       ),
//       child: SafeArea(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//                   Text('Total Mass', style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
//                   Text('${_totalMass.toStringAsFixed(2)} kg',
//                       style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//                 ]),
//                 Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
//                   Text('Total Amount', style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
//                   Text('TZS ${_totalAmount.toStringAsFixed(0)}',
//                       style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
//                 ]),
//               ],
//             ),
//             if (_activeLoans.isNotEmpty && _loanDeducted > 0) ...[
//               const SizedBox(height: 8),
//               Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
//                 Text('Loan Deducted (${_deductionPercentage.toStringAsFixed(0)}%)',
//                     style: TextStyle(color: Colors.orange.shade700)),
//                 Text('TZS ${_loanDeducted.toStringAsFixed(0)}',
//                     style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange.shade700)),
//               ]),
//               const SizedBox(height: 4),
//               Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
//                 const Text('Amount to Pay', style: TextStyle(fontWeight: FontWeight.bold)),
//                 Text('TZS ${_amountPaid.toStringAsFixed(0)}',
//                     style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green.shade700)),
//               ]),
//             ],
//             const SizedBox(height: 16),
//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton(
//                 onPressed: _isLoading ? null : _completePurchase,
//                 style: ElevatedButton.styleFrom(
//                   padding: const EdgeInsets.symmetric(vertical: 16),
//                   backgroundColor: theme.colorScheme.primary,
//                   foregroundColor: Colors.white,
//                 ),
//                 child: _isLoading
//                     ? const SizedBox(height: 20, width: 20,
//                     child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
//                     : const Text('Complete Purchase', style: TextStyle(fontSize: 16)),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class BaleFormData {
//   final String baleTag;
//   final double mass;
//   final int cropId;
//   final int gradeId;
//   final double price;
//
//   BaleFormData({required this.baleTag, required this.mass, required this.cropId, required this.gradeId, required this.price});
//
//   double get totalAmount => mass * price;
// }
//
// // class ReceiptBottomSheet extends StatelessWidget {
// //   final Purchase purchase;
// //   final List<FarmerLoan> activeLoans;
// //   final double deductionPercentage;
// //   final double totalActiveDebt;
// //
// //   const ReceiptBottomSheet({
// //     super.key,
// //     required this.purchase,
// //     required this.activeLoans,
// //     this.deductionPercentage = 30.0,
// //     this.totalActiveDebt = 0,
// //   });
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     final theme = Theme.of(context);
// //
// //     return Container(
// //       height: MediaQuery.of(context).size.height * 0.8,
// //       decoration: BoxDecoration(
// //         color: theme.scaffoldBackgroundColor,
// //         borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
// //       ),
// //       child: Column(
// //         children: [
// //           Container(margin: const EdgeInsets.only(top: 12), width: 40, height: 4,
// //               decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
// //           Padding(
// //             padding: const EdgeInsets.all(20),
// //             child: Column(children: [
// //               Container(width: 60, height: 60,
// //                   decoration: BoxDecoration(color: Colors.green.shade100, shape: BoxShape.circle),
// //                   child: Icon(Icons.check_circle, size: 40, color: Colors.green.shade700)),
// //               const SizedBox(height: 12),
// //               const Text('Purchase Completed!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
// //               Text(purchase.receiptNumber, style: TextStyle(color: Colors.grey.shade600)),
// //             ]),
// //           ),
// //           Expanded(
// //             child: ListView(
// //               padding: const EdgeInsets.symmetric(horizontal: 20),
// //               children: [
// //                 _buildInfoRow('Farmer', purchase.farmer?.fullName ?? 'N/A'),
// //                 _buildInfoRow('Date', _formatDate(purchase.purchaseDate)),
// //                 _buildInfoRow('Total Mass', '${purchase.totalMass.toStringAsFixed(2)} kg'),
// //                 const Divider(height: 24),
// //                 Text('Bales (${purchase.bales?.length ?? 0})', style: const TextStyle(fontWeight: FontWeight.bold)),
// //                 const SizedBox(height: 8),
// //                 ...?purchase.bales?.map((bale) => Card(
// //                   margin: const EdgeInsets.only(bottom: 8),
// //                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
// //                   child: ListTile(
// //                     leading: CircleAvatar(backgroundColor: theme.colorScheme.primaryContainer,
// //                         child: const Icon(Icons.inventory_2, size: 18)),
// //                     title: Text(bale.baleTag),
// //                     subtitle: Text('${bale.mass.toStringAsFixed(2)} kg @ TZS ${bale.price}/kg',
// //                         style: const TextStyle(fontSize: 12)),
// //                     trailing: Text('TZS ${bale.totalAmount.toStringAsFixed(0)}',
// //                         style: const TextStyle(fontWeight: FontWeight.bold)),
// //                   ),
// //                 )),
// //                 const Divider(height: 24),
// //                 if (activeLoans.isNotEmpty) ...[
// //                   _buildInfoRow('Active Loans', activeLoans.length.toString()),
// //                   _buildInfoRow('Total Active Debt', 'TZS $totalActiveDebt'),
// //                   _buildInfoRow('Loan Deducted (${deductionPercentage.toStringAsFixed(0)}%)',
// //                       'TZS ${purchase.loanDeducted.toStringAsFixed(0)}'),
// //                   _buildInfoRow('Remaining Debt After',
// //                       'TZS ${(totalActiveDebt - purchase.loanDeducted).toStringAsFixed(0)}'),
// //                   const Divider(height: 24),
// //                 ],
// //                 _buildInfoRow('Amount Paid to Farmer', 'TZS ${purchase.amountPaid.toStringAsFixed(0)}',
// //                     isHighlighted: true),
// //               ],
// //             ),
// //           ),
// //           Container(
// //             padding: const EdgeInsets.all(20),
// //             decoration: BoxDecoration(color: theme.cardColor,
// //                 border: Border(top: BorderSide(color: Colors.grey.shade200))),
// //             child: Row(children: [
// //               Expanded(child: OutlinedButton.icon(onPressed: () => Navigator.pop(context),
// //                   icon: const Icon(Icons.close), label: const Text('Close'))),
// //               const SizedBox(width: 12),
// //               Expanded(child: ElevatedButton.icon(onPressed: () => Navigator.pop(context),
// //                   icon: const Icon(Icons.print), label: const Text('Print'))),
// //             ]),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Widget _buildInfoRow(String label, String value, {bool isHighlighted = false}) {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 4),
// //       child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
// //         Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
// //         Text(value, style: TextStyle(
// //             fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w500,
// //             fontSize: isHighlighted ? 16 : 14,
// //             color: isHighlighted ? Colors.green.shade700 : null)),
// //       ]),
// //     );
// //   }
// //
// //   String _formatDate(DateTime date) {
// //     return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
// //   }
// // }
// // 🔥 Updated ReceiptBottomSheet with professional printing
// class ReceiptBottomSheet extends StatelessWidget {
//   final Purchase purchase;
//   final List<FarmerLoan> activeLoans;
//   final double deductionPercentage;
//   final double totalActiveDebt;
//   final List<Map<String, dynamic>> loanDeductionBreakdown;
//
//   const ReceiptBottomSheet({
//     super.key,
//     required this.purchase,
//     required this.activeLoans,
//     this.deductionPercentage = 30.0,
//     this.totalActiveDebt = 0,
//     this.loanDeductionBreakdown = const [],
//   });
//
//   Future<void> _printProfessionalReceipt(BuildContext context) async {
//     final printingService = PrintingService();
//
//     final headerInfo = [
//       {'label': 'Farmer', 'value': purchase.farmer?.fullName ?? 'N/A'},
//       {'label': 'Farmer Code', 'value': purchase.farmer?.code ?? 'N/A'},
//       {'label': 'Buyer', 'value': '${purchase.buyerId}'},
//       {'label': 'Warehouse', 'value': '${purchase.warehouseId}'},
//     ];
//
//     final tableHeaders = ['SN', 'Bale Tag', 'Crop', 'Grade', 'Mass (kg)', 'Price', 'Total'];
//     final tableRows = purchase.bales?.asMap().entries.map((entry) {
//       final bale = entry.value;
//       return [
//         (entry.key + 1).toString(),
//         bale.baleTag,
//         bale.crop?.name ?? '',
//         bale.grade?.name ?? '',
//         bale.mass.toStringAsFixed(2),
//         'TZS ${bale.price.toStringAsFixed(0)}',
//         'TZS ${bale.totalAmount.toStringAsFixed(0)}',
//       ];
//     }).toList() ?? [];
//
//     final totalsLabels = [
//       'Total Bales',
//       'Total Mass',
//       if (purchase.loanDeducted > 0) 'Total Before Deduction',
//       if (purchase.loanDeducted > 0) 'Loan Deducted',
//       'Grand Total',
//     ];
//     final totalsValues = [
//       '${purchase.bales?.length ?? 0}',
//       '${purchase.totalMass.toStringAsFixed(2)} kg',
//       if (purchase.loanDeducted > 0) 'TZS ${purchase.totalAmount.toStringAsFixed(0)}',
//       if (purchase.loanDeducted > 0) 'TZS ${purchase.loanDeducted.toStringAsFixed(0)}',
//       'TZS ${purchase.amountPaid.toStringAsFixed(0)}',
//     ];
//
//     await printingService.printA4Receipt(
//       title: 'PURCHASE RECEIPT',
//       receiptNumber: purchase.receiptNumber,
//       date: purchase.purchaseDate,
//       headerInfo: headerInfo,
//       tableHeaders: tableHeaders,
//       tableRows: tableRows,
//       totalsLabels: totalsLabels,
//       totalsValues: totalsValues,
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//
//     return Container(
//       height: MediaQuery.of(context).size.height * 0.85,
//       decoration: BoxDecoration(
//         color: theme.scaffoldBackgroundColor,
//         borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       child: Column(
//         children: [
//           Container(margin: const EdgeInsets.only(top: 12), width: 40, height: 4,
//               decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
//           Padding(
//             padding: const EdgeInsets.all(20),
//             child: Column(children: [
//               Container(width: 60, height: 60,
//                   decoration: BoxDecoration(color: Colors.green.shade100, shape: BoxShape.circle),
//                   child: Icon(Icons.check_circle, size: 40, color: Colors.green.shade700)),
//               const SizedBox(height: 12),
//               const Text('Purchase Completed!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
//               Text(purchase.receiptNumber, style: TextStyle(color: Colors.grey.shade600)),
//             ]),
//           ),
//
//           // 🔥 TABLE VIEW of bales
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 16),
//             child: SingleChildScrollView(
//               scrollDirection: Axis.horizontal,
//               child: DataTable(
//                 columnSpacing: 12,
//                 horizontalMargin: 8,
//                 headingRowColor: WidgetStateProperty.all(theme.colorScheme.primaryContainer.withOpacity(0.3)),
//                 columns: const [
//                   DataColumn(label: Text('SN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
//                   DataColumn(label: Text('Bale Tag', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
//                   DataColumn(label: Text('Mass', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
//                   DataColumn(label: Text('Price', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
//                   DataColumn(label: Text('Total', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
//                 ],
//                 rows: purchase.bales?.asMap().entries.map((entry) {
//                   final bale = entry.value;
//                   return DataRow(cells: [
//                     DataCell(Text('${entry.key + 1}', style: const TextStyle(fontSize: 12))),
//                     DataCell(Text(bale.baleTag, style: const TextStyle(fontSize: 12))),
//                     DataCell(Text('${bale.mass.toStringAsFixed(1)} kg', style: const TextStyle(fontSize: 12))),
//                     DataCell(Text('TZS ${bale.price.toStringAsFixed(0)}', style: const TextStyle(fontSize: 12))),
//                     DataCell(Text('TZS ${bale.totalAmount.toStringAsFixed(0)}',
//                         style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
//                   ]);
//                 }).toList() ?? [],
//               ),
//             ),
//           ),
//
//           Expanded(
//             child: ListView(
//               padding: const EdgeInsets.symmetric(horizontal: 20),
//               children: [
//                 const Divider(),
//                 _buildInfoRow('Total Mass', '${purchase.totalMass.toStringAsFixed(2)} kg'),
//                 _buildInfoRow('Total Amount', 'TZS ${purchase.totalAmount.toStringAsFixed(0)}'),
//
//                 // 🔥 Loan deduction breakdown
//                 if (loanDeductionBreakdown.isNotEmpty) ...[
//                   const SizedBox(height: 12),
//                   Container(
//                     padding: const EdgeInsets.all(12),
//                     decoration: BoxDecoration(
//                       color: Colors.orange.shade50,
//                       borderRadius: BorderRadius.circular(12),
//                       border: Border.all(color: Colors.orange.shade200),
//                     ),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text('Loan Deduction Details',
//                             style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange.shade700)),
//                         const SizedBox(height: 8),
//                         ...loanDeductionBreakdown.map((bd) => Padding(
//                           padding: const EdgeInsets.symmetric(vertical: 2),
//                           child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
//                             Text('Loan #${bd['loanId']}', style: const TextStyle(fontSize: 13)),
//                             Text('Deducted: TZS ${(bd['deducted'] as double).toStringAsFixed(0)}',
//                                 style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
//                           ]),
//                         )),
//                         const Divider(),
//                         _buildInfoRow('Total Deducted', 'TZS ${purchase.loanDeducted.toStringAsFixed(0)}'),
//                         _buildInfoRow('Debt Before', 'TZS $totalActiveDebt'),
//                         _buildInfoRow('Debt After', 'TZS ${(totalActiveDebt - purchase.loanDeducted).toStringAsFixed(0)}'),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(height: 12),
//                 ],
//
//                 _buildInfoRow('Amount Paid to Farmer', 'TZS ${purchase.amountPaid.toStringAsFixed(0)}',
//                     isHighlighted: true),
//               ],
//             ),
//           ),
//
//           Container(
//             padding: const EdgeInsets.all(20),
//             decoration: BoxDecoration(color: theme.cardColor,
//                 border: Border(top: BorderSide(color: Colors.grey.shade200))),
//             child: Row(children: [
//               Expanded(child: OutlinedButton.icon(onPressed: () => Navigator.pop(context),
//                   icon: const Icon(Icons.close), label: const Text('Close'))),
//               const SizedBox(width: 12),
//               Expanded(child: ElevatedButton.icon(
//                   onPressed: () => _printProfessionalReceipt(context),
//                   icon: const Icon(Icons.print), label: const Text('Print A4'))),
//             ]),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildInfoRow(String label, String value, {bool isHighlighted = false}) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4),
//       child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
//         Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
//         Text(value, style: TextStyle(
//             fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w500,
//             fontSize: isHighlighted ? 16 : 14,
//             color: isHighlighted ? Colors.green.shade700 : null)),
//       ]),
//     );
//   }
//
//   String _formatDate(DateTime date) {
//     return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
//   }
// }
// lib/screens/operations/buying_screen.dart
// Complete enhanced version with all requested features

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ukulima_mobile_v1/config/app_config.dart';
import 'package:ukulima_mobile_v1/core/database/app_database.dart';
import 'package:ukulima_mobile_v1/core/services/printing_service.dart';
import 'package:ukulima_mobile_v1/models/bale.dart';
import 'package:ukulima_mobile_v1/models/crop.dart';
import 'package:ukulima_mobile_v1/models/grade.dart';
import 'package:ukulima_mobile_v1/models/purchase.dart';
import 'package:ukulima_mobile_v1/models/user.dart';
import 'package:ukulima_mobile_v1/repositories/crop_repository.dart';
import 'package:ukulima_mobile_v1/repositories/grade_repository.dart';
import 'package:ukulima_mobile_v1/repositories/location_repository.dart';
import 'package:ukulima_mobile_v1/repositories/price_repository.dart';
import 'package:ukulima_mobile_v1/repositories/loan_repository.dart';
import 'package:ukulima_mobile_v1/repositories/bale_repository.dart';
import '../../providers/auth_provider.dart';
import '../../providers/sync_provider.dart';
import '../../repositories/purchase_repository.dart';
import '../../models/farmer.dart';
import '../../models/loan.dart';
import '../../widgets/common/animated_app_bar.dart';
import '../../widgets/forms/searchable_dropdown.dart';
import '../../repositories/farmer_repository.dart';
import '../../config/constants.dart';
import '../../core/utils/error_handler.dart';

class BuyingScreen extends StatefulWidget {
  const BuyingScreen({super.key});

  @override
  State<BuyingScreen> createState() => _BuyingScreenState();
}

class _BuyingScreenState extends State<BuyingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final PurchaseRepository _purchaseRepository = PurchaseRepository();
  final FarmerRepository _farmerRepository = FarmerRepository();
  final CropRepository _cropRepository = CropRepository();
  final GradeRepository _gradeRepository = GradeRepository();
  final PriceRepository _priceRepository = PriceRepository();
  final LoanRepository _loanRepository = LoanRepository();
  final BaleRepository _baleRepository = BaleRepository();

  Farmer? _selectedFarmer;
  List<FarmerLoan> _activeLoans = [];
  List<FarmerLoan> globalActiveLoans = [];
  Map<String, String> _farmerLocationInfo = {};
  double globalDeductionPercentage = 0;
  double globalTotalActiveDebt = 0;
  final List<BaleFormData> _accumulatedBales = [];
  final _formKey = GlobalKey<FormState>();

  final _baleTagController = TextEditingController();
  final _cropController = TextEditingController();
  final _gradeController = TextEditingController();
  final _massController = TextEditingController();

  Crop? _selectedCrop;
  Grade? _selectedGrade;
  double? _currentPrice;
  bool _lockCrop = false;

  bool _isLoading = false;
  double _totalAmount = 0;
  double _totalMass = 0;
  double _deductionPercentage = 30.0;
  double _loanDeducted = 0;
  double _amountPaid = 0;

  List<Farmer> _farmerList = [];
  List<Crop> _cropList = [];
  List<Grade> _gradeList = [];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _animationController.forward();
    _massController.addListener(() => setState(() {}));
    _loadDeductionSettings();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      final crops = await _cropRepository.getCrops();
      final grades = await _gradeRepository.getGrades();
      setState(() {
        _cropList = crops;
        _gradeList = grades;
      });
    } catch (e) {
      ErrorHandler.logError(e, null, screen: 'BuyingScreen', action: 'loadInitialData');
    }
  }

  Future<void> _loadDeductionSettings1() async {
    try {
      // 🔥 Load from Settings table in local database
      final db = await AppDatabase().database;
      final result = await db.query('settings', limit: 1);

      if (result.isNotEmpty) {
        final settings = result.first;
        final percentage = settings['deductionPercentage'];
        if (percentage != null) {
          setState(() => _deductionPercentage = (percentage as num).toDouble());
        } else {
          setState(() => _deductionPercentage = 30.0); // Default fallback
        }
      } else {
        // Try SharedPreferences as fallback
        final prefs = await SharedPreferences.getInstance();
        final prefsPercentage = prefs.getDouble('deduction_percentage');
        setState(() => _deductionPercentage = prefsPercentage ?? 30.0);
      }
    } catch (e) {
      ErrorHandler.logError(e, null, screen: 'BuyingScreen', action: 'loadDeductionSettings');
      setState(() => _deductionPercentage = 30.0); // Default fallback
    }
  }

  // Updated _loadDeductionSettings - checks SharedPreferences first, then falls back to database
  Future<void> _loadDeductionSettings() async {
    try {
      // 🔥 FIRST: Try SharedPreferences (synced from sync screen)
      final prefs = await SharedPreferences.getInstance();
      final prefsPercentage = prefs.getDouble('deduction_percentage');

      if (prefsPercentage != null) {
        setState(() => _deductionPercentage = prefsPercentage);
        print('📊 Loaded deduction from SharedPreferences: $prefsPercentage%');
        return;
      }

      // 🔥 SECOND: Try Settings table in local database
      final db = await AppDatabase().database;
      final result = await db.query('settings', limit: 1);

      if (result.isNotEmpty) {
        final settings = result.first;
        final percentage = settings['deductionPercentage'];
        if (percentage != null) {
          final value = (percentage is num)
              ? percentage.toDouble()
              : double.tryParse(percentage.toString()) ?? 30.0;

          setState(() => _deductionPercentage = value);

          // Also save to SharedPreferences for next time
          await prefs.setDouble('deduction_percentage', value);
          print('📊 Loaded deduction from database: $value%');
          return;
        }
      }

      // 🔥 THIRD: Default fallback
      setState(() => _deductionPercentage = 30.0);
      await prefs.setDouble('deduction_percentage', 30.0);
      print('📊 Using default deduction: 30%');

    } catch (e) {
      ErrorHandler.logError(e, null, screen: 'BuyingScreen', action: 'loadDeductionSettings');
      setState(() => _deductionPercentage = 30.0);
    }
  }


  @override
  void dispose() {
    _animationController.dispose();
    _baleTagController.dispose();
    _massController.dispose();
    super.dispose();
  }

  double get _calculatedAmount {
    final mass = double.tryParse(_massController.text);
    if (mass == null || _currentPrice == null) return 0;
    return mass * _currentPrice!;
  }

  double get _totalActiveDebt {
    double total = 0;
    for (final loan in _activeLoans) total += loan.remainingDebt;
    return total;
  }

  Future<List<Farmer>> _searchFarmer(String query) async {
    try {
      final authProvider = context.read<AuthProvider>();
      final locationId = authProvider.currentUser?.locationId;
      final results = await _farmerRepository.searchFarmers(query, locationId: locationId);
      setState(() => _farmerList = results);
      return results;
    } catch (e) {
      ErrorHandler.logError(e, null, screen: 'BuyingScreen', action: 'searchFarmer');
      return [];
    }
  }

  Future<void> _selectFarmer1(Farmer farmer) async {
    setState(() {
      _selectedFarmer = farmer;
      _activeLoans = [];
      _loanDeducted = 0;
      _amountPaid = _totalAmount;
    });

    // 🔥 Load location info immediately when farmer is selected
    _farmerLocationInfo = await _getFarmerLocationInfo(farmer.locationId);

    try {
      final activeLoans = await _loanRepository.getActiveLoans(farmer.id!);
      setState(() => _activeLoans = activeLoans);
      _calculateTotals();
    } catch (e) {
      ErrorHandler.logError(e, null, screen: 'BuyingScreen', action: 'getActiveLoans');
    }
  }
  // 🔥 FIXED _selectFarmer method - now uses setState for all changes
  Future<void> _selectFarmer(Farmer farmer) async {
    // Load location and loans in parallel
    final locationFuture = _getFarmerLocationInfo(farmer.locationId);
    final loansFuture = _loanRepository.getActiveLoans(farmer.id!)
        .catchError((e) {
      ErrorHandler.logError(e, null, screen: 'BuyingScreen', action: 'getActiveLoans');
      return <FarmerLoan>[];
    });

    final results = await Future.wait([locationFuture, loansFuture]);
    final locationInfo = results[0] as Map<String, String>;
    final activeLoans = results[1] as List<FarmerLoan>;

    if (!mounted) return;

    setState(() {
      _selectedFarmer = farmer;
      _farmerLocationInfo = locationInfo;
      _activeLoans = activeLoans;
      _loanDeducted = 0;
      _amountPaid = _totalAmount;
    });

    print('📊 Farmer selected: ${farmer.fullName}');
    print('📊 Location: ${locationInfo}');
    print('📊 Active Loans: ${activeLoans.length}');
    for (final loan in activeLoans) {
      print('   Loan #${loan.id}: TZS ${loan.remainingDebt} remaining');
    }

    _calculateTotals();
  }

  setSelectedFarmerLocation(Farmer farmer) async {
    // 🔥 Load location info immediately when farmer is selected
    _farmerLocationInfo = await _getFarmerLocationInfo(farmer.locationId);
  }

  Future<void> _addBale() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedFarmer == null) {
      _showSnackBar('Please select a farmer first', isError: true);
      return;
    }
    if (_selectedCrop == null || _selectedGrade == null || _currentPrice == null) {
      _showSnackBar('Please select crop and grade', isError: true);
      return;
    }

    final tag = _baleTagController.text.trim();
    final mass = double.tryParse(_massController.text);

    // 🔥 Check duplicate in queue
    if (_accumulatedBales.any((b) => b.baleTag.toLowerCase() == tag.toLowerCase())) {
      _showSnackBar('Bale tag already exists in queue', isError: true);
      return;
    }

    // 🔥 Check duplicate in database
    try {
      final existingBales = await _baleRepository.getBalesByStatus('purchased');
      if (existingBales.any((b) => b.baleTag.toLowerCase() == tag.toLowerCase())) {
        _showSnackBar('Bale tag already exists in database', isError: true);
        return;
      }
    } catch (e) {}

    if (mass == null || mass <= 0) {
      _showSnackBar('Invalid mass value', isError: true);
      return;
    }

    setState(() {
      _accumulatedBales.add(BaleFormData(
        baleTag: tag,
        mass: mass,
        cropId: _selectedCrop!.id!,
        gradeId: _selectedGrade!.id!,
        price: _currentPrice!,
      ));
      _calculateTotals();
      _clearForm();
    });
    _showSnackBar('Bale added: $tag');
  }

  void _editBale(int index) {
    final bale = _accumulatedBales[index];
    setState(() {
      _baleTagController.text = bale.baleTag;
      _massController.text = bale.mass.toString();
      _selectedCrop = _cropList.firstWhere((c) => c.id == bale.cropId, orElse: () => _cropList.first);
      _selectedGrade = _gradeList.firstWhere((g) => g.id == bale.gradeId, orElse: () => _gradeList.first);
      _currentPrice = bale.price;
      _accumulatedBales.removeAt(index);
      _calculateTotals();
    });
  }

  void _deleteBale(int index) {
    setState(() {
      _accumulatedBales.removeAt(index);
      _calculateTotals();
    });
    _showSnackBar('Bale removed');
  }

  void _calculateTotals() {
    _totalMass = _accumulatedBales.fold(0, (sum, b) => sum + b.mass);
    _totalAmount = _accumulatedBales.fold(0, (sum, b) => sum + b.totalAmount);
    _calculateLoanDeduction();
  }

  void _calculateLoanDeduction() {
    if (_activeLoans.isEmpty || _totalActiveDebt <= 0) {
      _loanDeducted = 0;
      _amountPaid = _totalAmount;
      return;
    }
    final maxDeduction = (_totalAmount * _deductionPercentage) / 100;
    _loanDeducted = maxDeduction > _totalActiveDebt ? _totalActiveDebt : maxDeduction;
    _amountPaid = _totalAmount - _loanDeducted;
  }

  void _clearForm() {
    _baleTagController.clear();
    _massController.clear();
    // _selectedCrop = null;
    if (!_lockCrop) {
      _selectedCrop = null;
    }
    _selectedGrade = null;
    _currentPrice = null;
  }

  Future<void> _completePurchase1() async {
    if (_selectedFarmer == null || _accumulatedBales.isEmpty) {
      _showSnackBar('Please select a farmer and add at least one bale');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authProvider = context.read<AuthProvider>();
      final user = authProvider.currentUser;
      final now = DateTime.now();
      final receiptNumber = 'PUR-${AppConfig.deviceId}-${now.millisecondsSinceEpoch}';

      final bales = _accumulatedBales.map((bf) => Bale(
        baleTag: bf.baleTag,
        purchaseId: 0,
        cropId: bf.cropId,
        gradeId: bf.gradeId,
        mass: bf.mass,
        price: bf.price,
        totalAmount: bf.totalAmount,
        warehouseId: user?.warehouseId ?? 1,
        status: 'purchased',
        createdAt: now,
        updatedAt: now,
        deviceId: AppConfig.deviceId,
      )).toList();

      final purchase = Purchase(
        receiptNumber: receiptNumber,
        farmerId: _selectedFarmer!.id!,
        buyerId: user?.id ?? 1,
        clerkId: user?.id ?? 1,
        warehouseId: user?.warehouseId ?? 1,
        totalMass: _totalMass,
        totalAmount: _totalAmount,
        loanDeducted: _loanDeducted,
        amountPaid: _amountPaid,
        purchaseDate: now,
        createdAt: now,
        updatedAt: now,
        deviceId: AppConfig.deviceId,
        bales: bales,
        farmer: _selectedFarmer,
      );

      // 🔥 Deduct from loans using cascading logic
      await _purchaseRepository.createPurchaseWithLoanDeduction(
        purchase,
        bales,
        farmerLoanId: _activeLoans.isNotEmpty ? _activeLoans.first.id : null,
        loanDeducted: _loanDeducted,
      );

      if (mounted) context.read<SyncProvider>().markPendingSync();

      _showReceipt(purchase, bales);

      setState(() {
        _selectedFarmer = null;
        _activeLoans = [];
        _accumulatedBales.clear();
        _totalAmount = 0;
        _totalMass = 0;
        _loanDeducted = 0;
        _amountPaid = 0;
      });
      _clearForm();
    } catch (e) {
      ErrorHandler.logError(e, null, screen: 'BuyingScreen', action: 'completePurchase');
      _showSnackBar('Error: ${e.toString()}', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _completePurchase() async {
    if (_selectedFarmer == null || _accumulatedBales.isEmpty) {
      _showSnackBar('Please select a farmer and add at least one bale');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authProvider = context.read<AuthProvider>();
      final user = authProvider.currentUser;
      final now = DateTime.now();
      final receiptNumber = 'PUR-${AppConfig.deviceId}-${now.millisecondsSinceEpoch}';

      final bales = _accumulatedBales.map((bf) => Bale(
        baleTag: bf.baleTag,
        purchaseId: 0,
        cropId: bf.cropId,
        gradeId: bf.gradeId,
        mass: bf.mass,
        price: bf.price,
        totalAmount: bf.totalAmount,
        warehouseId: user?.warehouseId ?? 1,
        status: 'purchased',
        createdAt: now,
        updatedAt: now,
        deviceId: AppConfig.deviceId,
      )).toList();

      final purchase = Purchase(
        receiptNumber: receiptNumber,
        farmerId: _selectedFarmer!.id!,
        buyerId: user?.id ?? 1,
        clerkId: user?.id ?? 1,
        warehouseId: user?.warehouseId ?? 1,
        totalMass: _totalMass,
        totalAmount: _totalAmount,
        loanDeducted: _loanDeducted,
        amountPaid: _amountPaid,
        purchaseDate: now,
        createdAt: now,
        updatedAt: now,
        deviceId: AppConfig.deviceId,
        bales: bales,
        farmer: _selectedFarmer,
      );

      // 🔥 CASCADING LOAN DEDUCTION: Pass all active loans for cascading payoff
      await _purchaseRepository.createPurchaseWithCascadingLoanDeduction(
        purchase,
        bales,
        activeLoans: _activeLoans,  // Pass ALL active loans
        totalDeductionAmount: _loanDeducted,
      );

      if (mounted) context.read<SyncProvider>().markPendingSync();

      setState(() {
        globalActiveLoans = _activeLoans;
        globalDeductionPercentage = _deductionPercentage;
        globalTotalActiveDebt = _totalActiveDebt;

        _selectedFarmer = null;
        _activeLoans = [];
        _accumulatedBales.clear();
        _totalAmount = 0;
        _totalMass = 0;
        _loanDeducted = 0;
        _amountPaid = 0;
      });
      _showReceipt(purchase, bales);

      _clearForm();
    } catch (e) {
      ErrorHandler.logError(e, null, screen: 'BuyingScreen', action: 'completePurchase');
      _showSnackBar('Error: ${e.toString()}', isError: true);
    } finally {
      setState(() => _isLoading = false);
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

  // lib/screens/operations/buying_screen.dart

  void _showReceipt1(Purchase purchase, List<Bale> bales) {
    // 🔥 Store values before they get reset
    final activeLoans = List<FarmerLoan>.from(_activeLoans);
    final deductionPercentage = _deductionPercentage;
    final totalActiveDebt = _totalActiveDebt;
    final cropList = List<Crop>.from(_cropList);
    final gradeList = List<Grade>.from(_gradeList);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FutureBuilder<Map<String, String>>(
        // 🔥 Call the async function here
        future: _getFarmerLocationInfo(purchase.farmer?.locationId),
        builder: (context, snapshot) {
          // Wait for location data or use empty map while loading
          final locationInfo = snapshot.data ?? {};

          return PurchaseReceiptSheet(
            purchase: purchase,
            bales: bales,
            activeLoans: activeLoans,
            deductionPercentage: deductionPercentage,
            totalActiveDebt: totalActiveDebt,
            crops: cropList,
            grades: gradeList,
            farmerLocationInfo: locationInfo, // 🔥 Pass the resolved data
          );
        },
      ),
    );
  }

  void _showReceipt(Purchase purchase, List<Bale> bales) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => PurchaseReceiptSheet(
        purchase: purchase,
        bales: bales,
        activeLoans: globalActiveLoans,
        deductionPercentage: _deductionPercentage,
        totalActiveDebt: globalTotalActiveDebt,
        crops: _cropList,
        grades: _gradeList,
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
        margin: const EdgeInsets.only(bottom: 100, left: 16, right: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authProvider = context.watch<AuthProvider>();

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Scaffold(
        // appBar: AnimatedAppBar(
        //   title: 'Buying Form',
        //   actions: [
        //     IconButton(
        //       icon: const Icon(Icons.receipt_outlined),
        //       onPressed: () => Navigator.pushNamed(context, '/receipts'),
        //     ),
        //   ],
        // ),
        body: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildBuyerInfoCard(authProvider.currentUser, theme),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFarmerSection(theme),
                      const SizedBox(height: 24),
                      _buildBaleEntryForm(theme),
                      const SizedBox(height: 24),
                      if (_activeLoans.isNotEmpty) _buildLoanInfoCard(theme),
                      const SizedBox(height: 16),
                      if (_accumulatedBales.isNotEmpty) _buildAccumulatedBalesList(theme),
                    ],
                  ),
                ),
              ),
              _buildBottomBar(theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBuyerInfoCard(User? user, ThemeData theme) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [theme.colorScheme.primary.withOpacity(0.1), theme.colorScheme.secondary.withOpacity(0.05)]),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.primary.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          CircleAvatar(radius: 24, backgroundColor: theme.colorScheme.primary,
              child: Text(user?.firstName.isNotEmpty == true ? user!.firstName[0] : 'U',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white))),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${user?.firstName ?? ''} ${user?.lastName ?? ''}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text(user?.code ?? '', style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
            ]),
          ),
          Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: theme.colorScheme.primary, borderRadius: BorderRadius.circular(20)),
              child: Text(user?.role ?? '', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }

  Widget _buildFarmerSection(ThemeData theme) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Select Farmer', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey.shade700)),
      const SizedBox(height: 12),
      SearchableDropdown<Farmer>(
        hintText: 'Search farmer by name or code',
        onSearch: _searchFarmer,
        // onSelected: _selectFarmer,
        onSelected: (farmer) async {
          await _selectFarmer(farmer);
          // setSelectedFarmerLocation(farmer);
          // setState(() {
          //   _selectedFarmer = farmer;
          // });
        },
        showInitialResults: true,
        initialResults: _farmerList,
        itemBuilder: (farmer) => ListTile(
          leading: CircleAvatar(backgroundColor: theme.colorScheme.primaryContainer,
              child: Text(farmer.firstName.isNotEmpty ? farmer.firstName[0] : 'F')),
          title: Text('${farmer.firstName} ${farmer.lastName}'),
          subtitle: Text('${farmer.code} • Debt: TZS ${farmer.totalDebt?.toStringAsFixed(0) ?? '0'}'),
        ),
        displayValue: (farmer) => '${farmer.firstName} ${farmer.lastName} (${farmer.code})',
      ),
      if (_selectedFarmer != null) ...[const SizedBox(height: 12), _buildSelectedFarmerCard(theme)],
    ]);
  }

  Widget _buildSelectedFarmerCard(ThemeData theme) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: theme.colorScheme.primaryContainer.withOpacity(0.3),
          borderRadius: BorderRadius.circular(12), border: Border.all(color: theme.colorScheme.primary)),
      child: Row(children: [
        Icon(Icons.check_circle, color: theme.colorScheme.primary), const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${_selectedFarmer!.firstName} ${_selectedFarmer!.lastName}', style: const TextStyle(fontWeight: FontWeight.bold)),
          Text('Total Debt: TZS ${_selectedFarmer!.totalDebt?.toStringAsFixed(0) ?? '0'}',
              style: TextStyle(color: (_selectedFarmer!.totalDebt ?? 0) > 0 ? Colors.orange.shade700 : Colors.green.shade700)),
          if (_activeLoans.isNotEmpty)
            Text('${_activeLoans.length} active loan${_activeLoans.length > 1 ? 's' : ''}',
                style: TextStyle(fontSize: 12, color: Colors.orange.shade600)),
        ])),
        TextButton(onPressed: () => setState(() { _selectedFarmer = null; _activeLoans = []; }), child: const Text('Change')),
      ]),
    );
  }

  Widget _buildLoanInfoCard(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.orange.shade200)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.account_balance, color: Colors.orange.shade700), const SizedBox(width: 8),
          Text('Active Loans (${_activeLoans.length})', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange.shade700)),
        ]),
        const SizedBox(height: 12),
        _buildLoanRow('Total Active Debt:', 'TZS ${_totalActiveDebt.toStringAsFixed(0)}'),
        if (_activeLoans.length > 1) ...[const Divider(),
          ..._activeLoans.map((loan) => _buildLoanRow('Loan #${loan.id}:', 'TZS ${loan.remainingDebt.toStringAsFixed(0)}', small: true)),
        ],
        _buildLoanRow('Deduction (${_deductionPercentage.toStringAsFixed(0)}%):', 'TZS ${_loanDeducted.toStringAsFixed(0)}'),
        _buildLoanRow('Amount to Pay:', 'TZS ${_amountPaid.toStringAsFixed(0)}', highlight: true),
      ]),
    );
  }

  Widget _buildLoanRow(String label, String value, {bool highlight = false, bool small = false}) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: small ? 12 : 14)),
      Text(value, style: TextStyle(fontWeight: highlight ? FontWeight.bold : FontWeight.w500,
          fontSize: small ? 12 : 14, color: highlight ? Colors.green.shade700 : null)),
    ]);
  }

  Widget _buildBaleEntryForm(ThemeData theme) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Bale Details', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey.shade700)),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]),
        child: Column(children: [
          TextFormField(
            controller: _baleTagController,
            decoration: const InputDecoration(labelText: 'Bale Tag', hintText: 'BL-2026-0001', prefixIcon: Icon(Icons.qr_code_scanner)),
            validator: (v) => v == null || v.isEmpty ? 'Bale tag is required' : null,
            onTap: () => _baleTagController.clear(),
          ),
          const SizedBox(height: 16),
          Row(children: [
            // // Expanded(
            // //   child: SearchableDropdown<Crop>(
            // //     hintText: 'Select Crop',
            // //     displayValue: (crop) => crop.name,
            // //     showInitialResults: true,
            // //     initialResults: _cropList,
            // //     onSearch: (query) async => _cropList.where((c) => c.name.toLowerCase().contains(query.toLowerCase()) || c.code.toLowerCase().contains(query.toLowerCase())).toList(),
            // //     onSelected: (crop) => setState(() { _selectedCrop = crop; _selectedGrade = null; _currentPrice = null; }),
            // //     itemBuilder: (crop) => ListTile(title: Text(crop.name), subtitle: Text(crop.code)),
            // //   ),
            // // ),
            // Expanded(
            //   child: Row(
            //     children: [
            //       Expanded(
            //         child: SearchableDropdown<Crop>(
            //           hintText: _lockCrop && _selectedCrop != null ? '${_selectedCrop!.name} (Locked)' : 'Select Crop',
            //           displayValue: (crop) => crop.name,
            //           showInitialResults: true,
            //           initialResults: _cropList,
            //           lockCrop: _lockCrop,
            //           onSearch: (query) async => _cropList
            //               .where((c) => c.name.toLowerCase().contains(query.toLowerCase()) || c.code.toLowerCase().contains(query.toLowerCase()))
            //               .toList(),
            //           onSelected: _lockCrop ? null : (crop) {
            //             print('🟣 Crop selected: ${crop.name}');
            //             setState(() {
            //               _selectedCrop = crop;
            //               _selectedGrade = null;
            //               _currentPrice = null;
            //             });
            //           },
            //           itemBuilder: (crop) => ListTile(
            //             title: Text(crop.name),
            //             subtitle: Text(crop.code),
            //           ),
            //         ),
            //       ),
            //       // 🔥 Lock/Unlock button
            //       IconButton(
            //         icon: Icon(
            //           _lockCrop ? Icons.lock : Icons.lock_open,
            //           color: _lockCrop ? Colors.orange : Colors.grey,
            //           size: 20,
            //         ),
            //         onPressed: () {
            //           setState(() => _lockCrop = !_lockCrop);
            //           _showSnackBar(_lockCrop ? 'Crop locked: ${_selectedCrop?.name ?? "None"}' : 'Crop unlocked');
            //         },
            //         tooltip: _lockCrop ? 'Unlock Crop' : 'Lock Crop',
            //       ),
            //     ],
            //   ),
            // ),
            // 🔥 In the crop selection section of _buildBaleEntryForm:
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: SearchableDropdown<Crop>(
                      hintText: _lockCrop && _selectedCrop != null
                          ? '${_selectedCrop!.name} (Locked)'
                          : 'Select Crop',
                      displayValue: (crop) => crop.name,
                      showInitialResults: true,
                      initialResults: _lockCrop ? null : _cropList, // Don't show dropdown if locked
                      onSearch: (query) async {
                        // 🔥 Return empty list if locked
                        if (_lockCrop) return [];
                        return _cropList
                            .where((c) => c.name.toLowerCase().contains(query.toLowerCase()) ||
                            c.code.toLowerCase().contains(query.toLowerCase()))
                            .toList();
                      },
                      canBeLocked: true,
                      onSelected: (crop) {
                        // 🔥 Don't do anything if locked (shouldn't reach here anyway)
                        if (_lockCrop) return;
                        print('✅ Crop selected: ${crop.name}');
                        setState(() {
                          _selectedCrop = crop;
                          _selectedGrade = null;
                          _currentPrice = null;
                        });
                      },
                      itemBuilder: (crop) => ListTile(
                        leading: const Icon(Icons.grass),
                        title: Text(crop.name),
                        subtitle: Text(crop.code),
                      ),
                    ),
                  ),
                  // 🔥 Lock/Unlock toggle button
                  IconButton(
                    icon: Icon(
                      _lockCrop ? Icons.lock : Icons.lock_open,
                      color: _lockCrop ? Colors.orange : Colors.grey,
                      size: 20,
                    ),
                    onPressed: () {
                      setState(() {
                        _lockCrop = !_lockCrop;
                      });
                      _showSnackBar(
                        _lockCrop
                            ? '🔒 Crop locked: ${_selectedCrop?.name ?? "None selected"}'
                            : '🔓 Crop unlocked',
                      );
                    },
                    tooltip: _lockCrop ? 'Unlock Crop' : 'Lock Crop Selection',
                    style: IconButton.styleFrom(
                      backgroundColor: _lockCrop
                          ? Colors.orange.withOpacity(0.1)
                          : Colors.transparent,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SearchableDropdown<Grade>(
                hintText: 'Select Grade',
                displayValue: (grade) => grade.name,
                showInitialResults: true,
                initialResults: _selectedCrop != null ? _gradeList : [],
                onSearch: (query) async {
                  if (_selectedCrop == null) return [];
                  return _gradeList.where((g) => g.name.toLowerCase().contains(query.toLowerCase()) || g.code.toLowerCase().contains(query.toLowerCase())).toList();
                },
                onSelected: (grade) async {
                  setState(() => _selectedGrade = grade);
                  if (_selectedCrop != null) {
                    final price = await _priceRepository.getCurrentPrice(_selectedCrop!.id!, grade.id!);
                    setState(() => _currentPrice = price);
                  }
                },
                itemBuilder: (grade) => ListTile(title: Text(grade.name), subtitle: Text(grade.code)),
              ),
            ),
          ]),
          // 🔥 Add this right after the crop row to show lock status
          if (_lockCrop && _selectedCrop != null)
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 8),
              child: Row(
                children: [
                  Icon(Icons.lock, size: 14, color: Colors.orange.shade700),
                  const SizedBox(width: 6),
                  Text(
                    'Crop locked: ${_selectedCrop!.name} - Grade will still need to be selected each time',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.orange.shade700,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: TextFormField(
                controller: _massController,
                decoration: const InputDecoration(labelText: 'Mass (kg)', hintText: '50.00', prefixIcon: Icon(Icons.scale)),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                // inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))],
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Mass is required';
                  final mass = double.tryParse(v);
                  if (mass == null || mass <= 0) return 'Invalid mass';
                  return null;
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: theme.colorScheme.primaryContainer.withOpacity(0.3), borderRadius: BorderRadius.circular(12)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Amount', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                  Text(
                    _currentPrice != null && _massController.text.isNotEmpty
                        ? 'TZS ${_calculatedAmount.toStringAsFixed(0)}'
                        : _currentPrice != null ? 'TZS ${_currentPrice}/kg' : 'Select crop & grade',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ]),
              ),
            ),
          ]),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, child: ElevatedButton.icon(
            onPressed: _selectedFarmer == null ? null : _addBale,
            icon: const Icon(Icons.add), label: const Text('Add Bale'),
          )),
        ]),
      ),
    ]);
  }

  Widget _buildAccumulatedBalesList(ThemeData theme) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('Accumulated Bales (${_accumulatedBales.length})',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey.shade700)),
        TextButton.icon(onPressed: () { setState(() { _accumulatedBales.clear(); _calculateTotals(); }); },
            icon: const Icon(Icons.delete_outline, size: 18), label: const Text('Clear All')),
      ]),
      const SizedBox(height: 12),
      ListView.separated(
        shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        itemCount: _accumulatedBales.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final bale = _accumulatedBales[index];
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
            child: Row(children: [
              Container(width: 40, height: 40, decoration: BoxDecoration(color: theme.colorScheme.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                  child: Icon(Icons.inventory_2_outlined, color: theme.colorScheme.primary)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(bale.baleTag, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('${bale.mass} kg • TZS ${bale.totalAmount.toStringAsFixed(0)}', style: TextStyle(color: Colors.grey.shade600)),
              ])),
              IconButton(icon: Icon(Icons.edit, color: Colors.blue.shade400), onPressed: () => _editBale(index)),
              IconButton(icon: Icon(Icons.delete, color: Colors.red.shade400), onPressed: () => _deleteBale(index)),
              Text('TZS ${bale.totalAmount.toStringAsFixed(0)}',
                  style: TextStyle(fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
            ]),
          );
        },
      ),
    ]);
  }

  Widget _buildBottomBar(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: theme.scaffoldBackgroundColor,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -4))]),
      child: SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Total Mass', style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
              Text('${_totalMass.toStringAsFixed(2)} kg', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ]),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text('Total Amount', style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
              Text('TZS ${_totalAmount.toStringAsFixed(0)}', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
            ]),
          ]),
          if (_activeLoans.isNotEmpty && _loanDeducted > 0) ...[
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Loan Deducted (${_deductionPercentage.toStringAsFixed(0)}%)', style: TextStyle(color: Colors.orange.shade700)),
              Text('TZS ${_loanDeducted.toStringAsFixed(0)}', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange.shade700)),
            ]),
            const SizedBox(height: 4),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Amount to Pay', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('TZS ${_amountPaid.toStringAsFixed(0)}', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green.shade700)),
            ]),
          ],
          const SizedBox(height: 16),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: _isLoading ? null : _completePurchase,
            style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), backgroundColor: theme.colorScheme.primary, foregroundColor: Colors.white),
            child: _isLoading ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Complete Purchase', style: TextStyle(fontSize: 16)),
          )),
        ]),
      ),
    );
  }
}

class BaleFormData {
  final String baleTag;
  final double mass;
  final int cropId;
  final int gradeId;
  final double price;
  BaleFormData({required this.baleTag, required this.mass, required this.cropId, required this.gradeId, required this.price});
  double get totalAmount => mass * price;
}

// 🔥 ENHANCED RECEIPT WITH PRINT FUNCTIONALITY
class PurchaseReceiptSheet extends StatelessWidget {
  final Purchase purchase;
  final List<Bale> bales;
  final List<FarmerLoan> activeLoans;
  final double deductionPercentage;
  final double totalActiveDebt;
  final List<Crop> crops;
  final List<Grade> grades;
  final Map<String, String> farmerLocationInfo;

  const PurchaseReceiptSheet({
    super.key,
    required this.purchase, required this.bales,
    required this.activeLoans, required this.deductionPercentage,
    required this.totalActiveDebt, required this.crops, required this.grades,
    this.farmerLocationInfo = const {},
  });

  Future<void> _printA4Receipt(BuildContext context) async {
    final printingService = PrintingService();
    final totalBefore = totalActiveDebt;
    final totalAfter = (totalActiveDebt - purchase.loanDeducted).clamp(0, double.infinity);

    final user = context.read<AuthProvider>().currentUser;

    final headerInfo = [
      {'label': 'Farmer', 'value': purchase.farmer?.fullName ?? 'N/A'},
      {'label': 'Farmer Code', 'value': purchase.farmer?.code ?? 'N/A'},
      {'label': 'Buyer', 'value': user?.fullName ?? 'N/A'},
      {'label': 'Buyer code', 'value':user?.code ?? 'N/A'},
    ];
    print('farmerLocation: ${farmerLocationInfo.entries}');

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
    headerInfo.add({'label': 'Date', 'value': '${purchase.purchaseDate.day}/${purchase.purchaseDate.month}/${purchase.purchaseDate.year} ${purchase.purchaseDate.hour}:${purchase.purchaseDate.minute.toString().padLeft(2, '0')}'});


    final tableHeaders = ['SN', 'Bale Tag', 'Crop', 'Grade', 'Mass (kg)', 'Price', 'Total'];
    final tableRows = <List<String>>[];
    for (var i = 0; i < bales.length; i++) {
      final b = bales[i];
      final crop = crops.firstWhere((c) => c.id == b.cropId, orElse: () => Crop(id: 0, name: 'N/A', code: ''));
      final grade = grades.firstWhere((g) => g.id == b.gradeId, orElse: () => Grade(id: 0, name: 'N/A', code: ''));
      tableRows.add([
        '${i + 1}', b.baleTag, crop.name, grade.name,
        b.mass.toStringAsFixed(2), 'TZS ${b.price}',
        'TZS ${b.totalAmount.toStringAsFixed(0)}',
      ]);
    }

    final totalsLabels = ['Total Bales: ${bales.length}', 'Total Mass: ${purchase.totalMass.toStringAsFixed(2)} kg'];
    final totalsValues = ['', 'TZS ${purchase.totalAmount.toStringAsFixed(0)}'];

    if (activeLoans.isNotEmpty) {
      totalsLabels.addAll(['Loan Before', 'Loan Paid', 'Loan Remain']);
      totalsValues.addAll([
        'TZS ${totalBefore.toStringAsFixed(0)}',
        'TZS ${purchase.loanDeducted.toStringAsFixed(0)}',
        'TZS ${totalAfter.toStringAsFixed(0)}',
      ]);
    }
    totalsLabels.add('Amount Paid to Farmer');
    totalsValues.add('TZS ${purchase.amountPaid.toStringAsFixed(0)}');

    await printingService.printA4Receipt(
      title: 'PURCHASE RECEIPT',
      receiptNumber: purchase.receiptNumber,
      date: purchase.purchaseDate,
      headerInfo: headerInfo,
      tableHeaders: tableHeaders,
      tableRows: tableRows,
      totalsLabels: totalsLabels,
      totalsValues: totalsValues,
      totalsRow:[purchase.totalMass.toStringAsFixed(2),purchase.totalAmount.toStringAsFixed(0)],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(color: theme.scaffoldBackgroundColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
      child: Column(children: [
        Container(margin: const EdgeInsets.only(top: 12), width: 40, height: 4,
            decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
        Padding(padding: const EdgeInsets.all(20), child: Column(children: [
          Container(width: 60, height: 60, decoration: BoxDecoration(color: Colors.green.shade100, shape: BoxShape.circle),
              child: Icon(Icons.check_circle, size: 40, color: Colors.green.shade700)),
          const SizedBox(height: 12),
          const Text('Purchase Completed!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Text(purchase.receiptNumber, style: TextStyle(color: Colors.grey.shade600)),
        ])),
        Expanded(child: ListView(padding: const EdgeInsets.symmetric(horizontal: 20), children: [
          _buildInfoRow('Farmer', purchase.farmer?.fullName ?? 'N/A'),
          _buildInfoRow('Date', _formatDate(purchase.purchaseDate)),
          const Divider(height: 24),
          Text('Bales (${bales.length})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          ...bales.asMap().entries.map((entry) {
            final i = entry.key;
            final b = entry.value;
            final crop = crops.firstWhere((c) => c.id == b.cropId, orElse: () => Crop(id: 0, name: 'N/A', code: ''));
            final grade = grades.firstWhere((g) => g.id == b.gradeId, orElse: () => Grade(id: 0, name: 'N/A', code: ''));
            return Card(margin: const EdgeInsets.only(bottom: 8), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  leading: CircleAvatar(backgroundColor: theme.colorScheme.primaryContainer, child: Text('${i + 1}')),
                  title: Text(b.baleTag),
                  subtitle: Text('${crop.name} - ${grade.name} | ${b.mass.toStringAsFixed(2)} kg @ TZS ${b.price}/kg', style: const TextStyle(fontSize: 12)),
                  trailing: Text('TZS ${b.totalAmount.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                ));
          }),
          const Divider(height: 24),
          _buildInfoRow('Total Mass', '${purchase.totalMass.toStringAsFixed(2)} kg'),
          _buildInfoRow('Subtotal', 'TZS ${purchase.totalAmount.toStringAsFixed(0)}'),
          if (activeLoans.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text('Loan Details', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            _buildInfoRow('Loan Before', 'TZS ${totalActiveDebt.toStringAsFixed(0)}'),
            _buildInfoRow('Loan Deducted (${deductionPercentage.toStringAsFixed(0)}%)', 'TZS ${purchase.loanDeducted.toStringAsFixed(0)}'),
            _buildInfoRow('Loan After', 'TZS ${(totalActiveDebt - purchase.loanDeducted).toStringAsFixed(0)}'),
            const Divider(height: 24),
          ],
          _buildInfoRow('Amount Paid to Farmer', 'TZS ${purchase.amountPaid.toStringAsFixed(0)}', isHighlighted: true),
        ])),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: theme.cardColor, border: Border(top: BorderSide(color: Colors.grey.shade200))),
          child: Row(children: [
            Expanded(child: OutlinedButton.icon(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close), label: const Text('Close'))),
            const SizedBox(width: 12),
            Expanded(child: ElevatedButton.icon(onPressed: () => _printA4Receipt(context), icon: const Icon(Icons.print), label: const Text('Print'))),
          ]),
        ),
      ]),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isHighlighted = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
        Text(value, style: TextStyle(fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w500, fontSize: isHighlighted ? 16 : 14, color: isHighlighted ? Colors.green.shade700 : null)),
      ]),
    );
  }

  String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
}