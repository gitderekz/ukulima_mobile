// // lib/screens/operations/rebale_screen.dart
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:ukulima_mobile_v1/core/database/app_database.dart';
// import 'package:ukulima_mobile_v1/core/services/printing_service.dart';
// import 'package:ukulima_mobile_v1/models/crop.dart';
// import 'package:ukulima_mobile_v1/models/grade.dart';
// import '../../l10n/app_localizations.dart';
// import '../../providers/auth_provider.dart';
// import '../../providers/sync_provider.dart';
// import '../../models/bale.dart';
// import '../../models/rebale.dart';
// // import '../../models/crop.dart';
// // import '../../models/grade.dart';
// import '../../repositories/rebale_repository.dart';
// import '../../repositories/bale_repository.dart';
// import '../../repositories/crop_repository.dart';
// import '../../repositories/grade_repository.dart';
// import '../../repositories/price_repository.dart';
// import '../../widgets/common/animated_app_bar.dart';
// import '../../widgets/common/loading_indicator.dart';
// import '../../widgets/common/empty_state.dart';
// import '../../widgets/forms/searchable_dropdown.dart';
// import '../../widgets/forms/numeric_input.dart';
// import '../../widgets/forms/barcode_scanner.dart';
// import '../../config/app_config.dart';
//
// enum RebaleMode { manual, track }
//
// class RebaleScreen extends StatefulWidget {
//   const RebaleScreen({super.key});
//
//   @override
//   State<RebaleScreen> createState() => _RebaleScreenState();
// }
//
// class _RebaleScreenState extends State<RebaleScreen>
//     with TickerProviderStateMixin {
//   final RebaleRepository _rebaleRepository = RebaleRepository();
//   final BaleRepository _baleRepository = BaleRepository();
//   final CropRepository _cropRepository = CropRepository();
//   final GradeRepository _gradeRepository = GradeRepository();
//   final PriceRepository _priceRepository = PriceRepository();
//
//   late AnimationController _animationController;
//   late TabController _tabController;
//
//   // Mode selection
//   RebaleMode _mode = RebaleMode.manual;
//
//   // Manual mode
//   final _manualFormKey = GlobalKey<FormState>();
//   final _rebaleTagController = TextEditingController();
//   final _massController = TextEditingController();
//   Crop? _selectedCrop;
//   Grade? _selectedGrade;
//   double _currentPrice = 0;
//
//   // Track mode
//   final _trackFormKey = GlobalKey<FormState>();
//   final _trackRebaleTagController = TextEditingController();
//   final _baleSearchController = TextEditingController();
//   List<Bale> _selectedBales = [];
//   List<Bale> _availableBales = [];
//   List<Bale> _searchResults = [];
//   Crop? _trackSelectedCrop;
//   Grade? _trackSelectedGrade;
//   double _trackCurrentPrice = 0;
//
//   // Accumulated rebales
//   final List<AccumulatedRebale> _accumulatedRebales = [];
//
//   // Editing state
//   AccumulatedRebale? _editingRebale;
//
//   // Loading states
//   bool _isLoading = true;
//   bool _isSubmitting = false;
//   bool _isSearching = false;
//
//   // Data caches
//   List<Crop> _crops = [];
//   List<Grade> _grades = [];
//
//   @override
//   void initState() {
//     super.initState();
//     _animationController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 600),
//     )..forward();
//     _tabController = TabController(length: 2, vsync: this);
//     _loadData();
//   }
//
//   @override
//   void dispose() {
//     _animationController.dispose();
//     _tabController.dispose();
//     _rebaleTagController.dispose();
//     _massController.dispose();
//     _trackRebaleTagController.dispose();
//     _baleSearchController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _loadData() async {
//     setState(() => _isLoading = true);
//
//     try {
//       final crops = await _cropRepository.getCrops();
//       final grades = await _gradeRepository.getGrades();
//       final availableBales = await _baleRepository.getAvailableBales();
//
//       setState(() {
//         _crops = crops;
//         _grades = grades;
//         _availableBales = availableBales;
//       });
//     } catch (e) {
//       _showSnackBar('Failed to load data: $e', isError: true);
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }
//
//   Future<void> _searchBales(String query) async {
//     if (query.length < 2) {
//       setState(() => _searchResults = []);
//       return;
//     }
//
//     setState(() => _isSearching = true);
//
//     try {
//       final results = _availableBales.where((bale) {
//         final selectedIds = _selectedBales.map((b) => b.id).toSet();
//         return !selectedIds.contains(bale.id) &&
//             bale.baleTag.toLowerCase().contains(query.toLowerCase());
//       }).toList();
//
//       setState(() => _searchResults = results);
//     } finally {
//       setState(() => _isSearching = false);
//     }
//   }
//
//   Future<void> _selectBale(Bale bale) async {
//     // Check if bale can be added
//     if (_selectedBales.isNotEmpty) {
//       if (bale.cropId != _trackSelectedCrop?.id ||
//           bale.gradeId != _trackSelectedGrade?.id) {
//         _showSnackBar('All bales must have the same crop and grade', isError: true);
//         return;
//       }
//     } else {
//       // First bale - set crop and grade
//       final crop = _crops.firstWhere((c) => c.id == bale.cropId);
//       final grade = _grades.firstWhere((g) => g.id == bale.gradeId);
//       final price = await _priceRepository.getCurrentPrice(bale.cropId, bale.gradeId);
//
//       setState(() {
//         _trackSelectedCrop = crop;
//         _trackSelectedGrade = grade;
//         _trackCurrentPrice = price;
//       });
//     }
//
//     setState(() {
//       _selectedBales.add(bale);
//       _baleSearchController.clear();
//       _searchResults = [];
//     });
//
//     _showSnackBar('Bale added: ${bale.baleTag}');
//   }
//
//   void _removeBale(Bale bale) {
//     setState(() {
//       _selectedBales.remove(bale);
//
//       if (_selectedBales.isEmpty) {
//         _trackSelectedCrop = null;
//         _trackSelectedGrade = null;
//         _trackCurrentPrice = 0;
//       }
//     });
//   }
//
//   Future<void> _handleCropChange(Crop? crop) async {
//     setState(() => _selectedCrop = crop);
//
//     if (crop != null && _selectedGrade != null) {
//       final price = await _priceRepository.getCurrentPrice(crop.id, _selectedGrade!.id);
//       setState(() => _currentPrice = price);
//     }
//   }
//
//   Future<void> _handleGradeChange(Grade? grade) async {
//     setState(() => _selectedGrade = grade);
//
//     if (_selectedCrop != null && grade != null) {
//       final price = await _priceRepository.getCurrentPrice(_selectedCrop!.id, grade.id);
//       setState(() => _currentPrice = price);
//     }
//   }
//
//   void _addManualRebale1() {
//     if (!_manualFormKey.currentState!.validate()) return;
//
//     final mass = double.parse(_massController.text);
//     final totalAmount = mass * _currentPrice;
//
//     final rebale = AccumulatedRebale(
//       id: DateTime.now().millisecondsSinceEpoch.toString(),
//       rebaleTag: _rebaleTagController.text,
//       cropId: _selectedCrop!.id,
//       gradeId: _selectedGrade!.id,
//       mass: mass,
//       price: _currentPrice,
//       totalAmount: totalAmount,
//       sourceBaleIds: [],
//       crop: _selectedCrop,
//       grade: _selectedGrade,
//     );
//
//     if (_editingRebale != null) {
//       setState(() {
//         final index = _accumulatedRebales.indexWhere((r) => r.id == _editingRebale!.id);
//         _accumulatedRebales[index] = rebale;
//         _editingRebale = null;
//       });
//       _showSnackBar('Rebale updated');
//     } else {
//       setState(() => _accumulatedRebales.add(rebale));
//       _showSnackBar('Rebale added');
//     }
//
//     _clearManualForm(coverage: 'partial');
//   }
//
//   void _addTrackRebale() {
//     if (!_trackFormKey.currentState!.validate()) return;
//     if (_selectedBales.isEmpty) {
//       _showSnackBar('Please select at least one bale', isError: true);
//       return;
//     }
//
//     final totalMass = _selectedBales.fold(0.0, (sum, b) => sum + b.mass);
//     final totalAmount = totalMass * _trackCurrentPrice;
//
//     final rebale = AccumulatedRebale(
//       id: DateTime.now().millisecondsSinceEpoch.toString(),
//       rebaleTag: _trackRebaleTagController.text,
//       cropId: _trackSelectedCrop!.id,
//       gradeId: _trackSelectedGrade!.id,
//       mass: totalMass,
//       price: _trackCurrentPrice,
//       totalAmount: totalAmount,
//       sourceBaleIds: _selectedBales.map((b) => b.id).toList(),
//       crop: _trackSelectedCrop,
//       grade: _trackSelectedGrade,
//     );
//
//     setState(() {
//       _accumulatedRebales.add(rebale);
//       _selectedBales = [];
//       _trackSelectedCrop = null;
//       _trackSelectedGrade = null;
//       _trackCurrentPrice = 0;
//     });
//
//     _clearTrackForm();
//     _showSnackBar('Rebale generated from ${rebale.sourceBaleIds.length} bales');
//   }
//
//   void _editRebale(AccumulatedRebale rebale) {
//     if (_mode == RebaleMode.manual) {
//       setState(() {
//         _editingRebale = rebale;
//         _rebaleTagController.text = rebale.rebaleTag;
//         _massController.text = rebale.mass.toString();
//         _selectedCrop = rebale.crop;
//         _selectedGrade = rebale.grade;
//         _currentPrice = rebale.price;
//       });
//     }
//     _tabController.animateTo(0);
//   }
//
//   void _removeRebale(String id) {
//     setState(() {
//       _accumulatedRebales.removeWhere((r) => r.id == id);
//       if (_editingRebale?.id == id) {
//         _editingRebale = null;
//         _clearManualForm();
//       }
//     });
//     _showSnackBar('Rebale removed');
//   }
//
//   void _clearManualForm({String? coverage}) {
//     _manualFormKey.currentState?.reset();
//     _rebaleTagController.clear();
//     _massController.clear();
//     setState(() {
//       if (coverage != 'partial') {
//         _selectedCrop = null;
//       }
//       _selectedGrade = null;
//       _currentPrice = 0;
//     });
//   }
//
//   void _clearTrackForm() {
//     _trackFormKey.currentState?.reset();
//     _trackRebaleTagController.clear();
//     _baleSearchController.clear();
//     setState(() => _searchResults = []);
//   }
//
//   // Future<void> _completeRebaling1() async {
//   //   if (_isSubmitting) return;
//   //   if (_accumulatedRebales.isEmpty) {
//   //     _showSnackBar('No rebales to process', isError: true);
//   //     return;
//   //   }
//   //
//   //   setState(() => _isSubmitting = true);
//   //
//   //   try {
//   //     // final receiptNumber = 'REB-${DateTime.now().microsecondsSinceEpoch}';
//   //     final receiptNumber =
//   //         'REB-${AppConfig.deviceId}-${DateTime.now().microsecondsSinceEpoch}';
//   //     final rebalesData = _accumulatedRebales.map((r) => Rebale(
//   //       // id: 0,
//   //       rebaleTag: r.rebaleTag,
//   //       receiptNumber: receiptNumber,//'REB-${DateTime.now().millisecondsSinceEpoch}',
//   //       cropId: r.cropId,
//   //       gradeId: r.gradeId,
//   //       totalMass: r.mass,
//   //       price: r.price,
//   //       totalAmount: r.totalAmount,
//   //       warehouseId: context.read<AuthProvider>().currentUser?.warehouseId ?? 1,
//   //       buyerId: context.read<AuthProvider>().currentUser!.id!,
//   //       sourceBaleIds: r.sourceBaleIds.isNotEmpty ? r.sourceBaleIds.join(',') : null,
//   //       rebaleDate: DateTime.now(),
//   //       status: 'stored',
//   //       createdAt: DateTime.now(),
//   //       updatedAt: DateTime.now(),
//   //       deviceId: AppConfig.deviceId,
//   //     )).toList();
//   //
//   //     // for (final rebale in rebalesData) {
//   //     //   await _rebaleRepository.createRebale(rebale, rebale.sourceBaleIds != null
//   //     //       ? rebale.sourceBaleIds!.split(',').map(int.parse).toList()
//   //     //       : []);
//   //     // }
//   //     await _rebaleRepository.createRebalesBatch(rebalesData);
//   //
//   //     // slight delay (optional but helps)
//   //     await Future.delayed(const Duration(milliseconds: 100));
//   //
//   //     context.read<SyncProvider>().markPendingSync();
//   //
//   //     _showReceipt(rebalesData);
//   //
//   //     setState(() => _accumulatedRebales.clear());
//   //
//   //     _showSnackBar('Rebaling completed successfully');
//   //   } catch (e) {
//   //     _showSnackBar('Failed to complete rebaling: $e', isError: true);
//   //   } finally {
//   //     setState(() => _isSubmitting = false);
//   //   }
//   // }
//
//   // lib/screens/operations/rebale_screen.dart
// // Updated _completeRebaling method
//
//   Future<void> _completeRebaling() async {
//     if (_isSubmitting) return;
//     if (_accumulatedRebales.isEmpty) {
//       _showSnackBar('No rebales to process', isError: true);
//       return;
//     }
//
//     setState(() => _isSubmitting = true);
//
//     try {
//       final authProvider = context.read<AuthProvider>();
//       final user = authProvider.currentUser;
//       final now = DateTime.now();
//       final baseReceiptNumber = 'REB-${AppConfig.deviceId}-${now.millisecondsSinceEpoch}';
//
//       // Prepare rebales and their bale IDs
//       final rebalesList = <Rebale>[];
//       final baleIdsList = <List<int>>[];
//
//       for (var i = 0; i < _accumulatedRebales.length; i++) {
//         final r = _accumulatedRebales[i];
//
//         // 🔥 FIX: Clean way to get non-nullable List<int>
//         final baleIds = r.sourceBaleIds.whereType<int>().toList();
//
//         final rebale = Rebale(
//           id: 0,
//           rebaleTag: r.rebaleTag,
//           // receiptNumber: '$baseReceiptNumber-${i + 1}',
//           receiptNumber: '$baseReceiptNumber',
//           cropId: r.cropId,
//           gradeId: r.gradeId,
//           totalMass: r.mass,
//           price: r.price,
//           totalAmount: r.totalAmount,
//           warehouseId: user?.warehouseId ?? 1,
//           buyerId: user?.id ?? 1,
//           sourceBaleIds: baleIds.isNotEmpty ? baleIds.join(',') : null,
//           rebaleDate: now,
//           status: 'stored',
//           createdAt: now,
//           updatedAt: now,
//           deviceId: AppConfig.deviceId,
//         );
//
//         rebalesList.add(rebale);
//         baleIdsList.add(baleIds);
//       }
//
//       final createdRebales = await _rebaleRepository.createRebalesBatch(
//         rebalesList,
//         baleIdsList,
//       );
//
//       if (createdRebales == null || createdRebales.isEmpty) {
//         throw Exception('Failed to create rebales');
//       }
//
//       if (mounted) {
//         context.read<SyncProvider>().markPendingSync();
//       }
//
//       _showReceipt(createdRebales);
//
//       setState(() {
//         _accumulatedRebales.clear();
//         _editingRebale = null;
//       });
//
//       _showSnackBar('${createdRebales.length} rebale(s) created successfully');
//
//     } catch (e) {
//       _showSnackBar('Failed to complete rebaling: $e', isError: true);
//     } finally {
//       setState(() => _isSubmitting = false);
//     }
//   }
//
//   void _showReceipt(List<Rebale> rebales) {
//     final totalMass = rebales.fold(0.0, (sum, r) => sum + r.totalMass);
//     final totalAmount = rebales.fold(0.0, (sum, r) => sum + r.totalAmount);
//
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (context) => RebaleReceiptSheet(
//         rebales: rebales,
//         totalMass: totalMass,
//         totalAmount: totalAmount,
//         crops: _crops,
//         grades: _grades,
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
//
//         // ✅ THIS FIXES IT
//         margin: EdgeInsets.only(
//           bottom: 100, // adjust based on your bottom bar height
//           left: 16,
//           right: 16,
//         ),
//
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//       ),
//     );
//   }
//
//   void _scanBarcode() async {
//     final result = await Navigator.push<String>(
//       context,
//       MaterialPageRoute(
//         builder: (context) => BarcodeScanner(
//           onScan: (code) => Navigator.pop(context, code),
//           onClose: () => Navigator.pop(context),
//         ),
//       ),
//     );
//
//     if (result != null) {
//       if (_mode == RebaleMode.manual) {
//         _rebaleTagController.text = result;
//       } else {
//         _baleSearchController.text = result;
//         _searchBales(result);
//       }
//     }
//   }
//
//   double get _totalMass => _accumulatedRebales.fold(0.0, (sum, r) => sum + r.mass);
//   double get _totalAmount => _accumulatedRebales.fold(0.0, (sum, r) => sum + r.totalAmount);
//
//
// // 🔥 Check duplicate rebale tag
//   Future<bool> _isRebaleTagDuplicate(String tag) async {
//     if (_accumulatedRebales.any((r) => r.rebaleTag == tag)) return true;
//     final db = await AppDatabase().database;
//     final result = await db.query('rebales', where: 'rebaleTag = ?', whereArgs: [tag]);
//     return result.isNotEmpty;
//   }
//
// // 🔥 Updated _addManualRebale with validations
//   void _addManualRebale() {
//     if (!_manualFormKey.currentState!.validate()) return;
//     if (_selectedCrop == null) {
//       _showSnackBar('Please select a crop', isError: true);
//       return;
//     }
//     if (_selectedGrade == null) {
//       _showSnackBar('Please select a grade', isError: true);
//       return;
//     }
//     if (_currentPrice <= 0) {
//       _showSnackBar('Invalid price', isError: true);
//       return;
//     }
//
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
//     // Check duplicate tag
//     final tag = _rebaleTagController.text.trim();
//     if (tag.isEmpty) {
//       _showSnackBar('Please enter rebale tag', isError: true);
//       return;
//     }
//
//     _isRebaleTagDuplicate(tag).then((isDup) {
//       if (isDup) {
//         _showSnackBar('Rebale tag already exists', isError: true);
//         return;
//       }
//
//       final totalAmount = mass * _currentPrice;
//       final rebale = AccumulatedRebale(
//         id: _editingRebale?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
//         rebaleTag: tag,
//         cropId: _selectedCrop!.id!,
//         gradeId: _selectedGrade!.id!,
//         mass: mass,
//         price: _currentPrice,
//         totalAmount: totalAmount,
//         sourceBaleIds: _editingRebale?.sourceBaleIds ?? [],
//         crop: _selectedCrop,
//         grade: _selectedGrade,
//       );
//
//       setState(() {
//         if (_editingRebale != null) {
//           final index = _accumulatedRebales.indexWhere((r) => r.id == _editingRebale!.id);
//           if (index >= 0) _accumulatedRebales[index] = rebale;
//           _editingRebale = null;
//         } else {
//           _accumulatedRebales.add(rebale);
//         }
//       });
//
//       _clearManualForm(coverage: 'partial');
//       _showSnackBar(_editingRebale != null ? 'Rebale updated' : 'Rebale added');
//     });
//   }
//
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final l10n = AppLocalizations.of(context)!;
//
//     return Scaffold(
//       appBar: AnimatedAppBar(
//         title: l10n.rebale,
//         // bottom: TabBar(
//         leading: TabBar(
//           controller: _tabController,
//           onTap: (index) {
//             setState(() {
//               _mode = index == 0 ? RebaleMode.manual : RebaleMode.track;
//               _editingRebale = null;
//             });
//           },
//           tabs: const [
//             Tab(icon: Icon(Icons.edit_note), text: 'Manual'),
//             Tab(icon: Icon(Icons.track_changes), text: 'Track Bales'),
//           ],
//         ),
//       ),
//       body: _isLoading
//           ? const Center(child: LoadingIndicator())
//           : TabBarView(
//         controller: _tabController,
//         children: [
//           _buildManualMode(theme),
//           _buildTrackMode(theme),
//         ],
//       ),
//       bottomNavigationBar: _accumulatedRebales.isNotEmpty
//           ? _buildBottomBar(theme)
//           : null,
//     );
//   }
//
//   Widget _buildManualMode(ThemeData theme) {
//     return SingleChildScrollView(
//       padding: const EdgeInsets.all(16),
//       child: Form(
//         key: _manualFormKey,
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Rebale Tag
//             Text(
//               'Rebale Details',
//               style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 16),
//             Row(
//               children: [
//                 Expanded(
//                   child: TextFormField(
//                     controller: _rebaleTagController,
//                     decoration: const InputDecoration(
//                       labelText: 'Rebale Tag',
//                       hintText: 'RB-2026-0001',
//                       prefixIcon: Icon(Icons.qr_code),
//                     ),
//                     validator: (v) => v?.isEmpty == true ? 'Required' : null,
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 IconButton(
//                   onPressed: _scanBarcode,
//                   icon: const Icon(Icons.qr_code_scanner),
//                   tooltip: 'Scan Barcode',
//                   style: IconButton.styleFrom(
//                     backgroundColor: theme.colorScheme.primaryContainer,
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16),
//
//             // Crop Selection
//             SearchableDropdown<Crop>(
//               hintText: 'Select Crop',
//               onSearch: (query) async {
//                 return _crops.where((c) =>
//                 c.name.toLowerCase().contains(query.toLowerCase()) ||
//                     c.code.toLowerCase().contains(query.toLowerCase())
//                 ).toList();
//               },
//               onSelected: _handleCropChange,
//               itemBuilder: (crop) => ListTile(
//                 leading: const Icon(Icons.grass),
//                 title: Text(crop.name),
//                 subtitle: Text(crop.code),
//               ),
//               displayValue: (crop) => '${crop.name} (${crop.code})',
//             ),
//             const SizedBox(height: 16),
//
//             // Grade Selection
//             SearchableDropdown<Grade>(
//               hintText: 'Select Grade',
//               onSearch: (query) async {
//                 return _grades.where((g) =>
//                 g.name.toLowerCase().contains(query.toLowerCase()) ||
//                     g.code.toLowerCase().contains(query.toLowerCase())
//                 ).toList();
//               },
//               onSelected: _handleGradeChange,
//               itemBuilder: (grade) => ListTile(
//                 leading: const Icon(Icons.star),
//                 title: Text(grade.name),
//                 subtitle: Text(grade.code),
//               ),
//               displayValue: (grade) => '${grade.name} (${grade.code})',
//             ),
//             const SizedBox(height: 16),
//
//             // Mass Input
//             NumericInput(
//               label: 'Mass (kg)',
//               initialValue: 0,
//               min: 0.01,
//               step: 0.1,
//               onChanged: (value) => _massController.text = value.toString(),
//               unit: 'kg',
//             ),
//             const SizedBox(height: 16),
//
//             // Price Display
//             if (_currentPrice > 0)
//               Container(
//                 padding: const EdgeInsets.all(16),
//                 decoration: BoxDecoration(
//                   color: theme.colorScheme.primaryContainer.withOpacity(0.3),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       'Price per kg:',
//                       style: TextStyle(color: Colors.grey.shade600),
//                     ),
//                     Text(
//                       'TZS ${_currentPrice.toStringAsFixed(2)}',
//                       style: const TextStyle(
//                         fontWeight: FontWeight.bold,
//                         fontSize: 16,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             const SizedBox(height: 24),
//
//             // Add Button
//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton.icon(
//                 onPressed: _addManualRebale,
//                 icon: Icon(_editingRebale != null ? Icons.check : Icons.add),
//                 label: Text(_editingRebale != null ? 'Update Rebale' : 'Add Rebale'),
//                 style: ElevatedButton.styleFrom(
//                   padding: const EdgeInsets.symmetric(vertical: 16),
//                 ),
//               ),
//             ),
//
//             if (_editingRebale != null) ...[
//               const SizedBox(height: 8),
//               TextButton(
//                 onPressed: () {
//                   setState(() {
//                     _editingRebale = null;
//                     _clearManualForm();
//                   });
//                 },
//                 child: const Text('Cancel Editing'),
//               ),
//             ],
//
//             const SizedBox(height: 24),
//
//             // Accumulated Rebales Preview
//             if (_accumulatedRebales.isNotEmpty)
//               _buildAccumulatedRebalesList(theme),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildTrackMode(ThemeData theme) {
//     final trackMass = _selectedBales.fold(0.0, (sum, b) => sum + b.mass);
//     final trackAmount = trackMass * _trackCurrentPrice;
//
//     return SingleChildScrollView(
//       padding: const EdgeInsets.all(16),
//       child: Form(
//         key: _trackFormKey,
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Rebale Tag
//             Text(
//               'Rebale Details',
//               style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 16),
//             TextFormField(
//               controller: _trackRebaleTagController,
//               decoration: const InputDecoration(
//                 labelText: 'Rebale Tag',
//                 hintText: 'RB-2026-0001',
//                 prefixIcon: Icon(Icons.qr_code),
//               ),
//               validator: (v) => v?.isEmpty == true ? 'Required' : null,
//             ),
//             const SizedBox(height: 24),
//
//             // Bale Search
//             Text(
//               'Select Source Bales',
//               style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               'Search and add bales to combine into this rebale',
//               style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
//             ),
//             const SizedBox(height: 16),
//             Row(
//               children: [
//                 Expanded(
//                   child: TextField(
//                     controller: _baleSearchController,
//                     decoration: InputDecoration(
//                       hintText: 'Search bale by tag...',
//                       prefixIcon: const Icon(Icons.search),
//                       suffixIcon: _baleSearchController.text.isNotEmpty
//                           ? IconButton(
//                         icon: const Icon(Icons.clear),
//                         onPressed: () {
//                           _baleSearchController.clear();
//                           setState(() => _searchResults = []);
//                         },
//                       )
//                           : null,
//                     ),
//                     onChanged: _searchBales,
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 IconButton(
//                   onPressed: _scanBarcode,
//                   icon: const Icon(Icons.qr_code_scanner),
//                   style: IconButton.styleFrom(
//                     backgroundColor: theme.colorScheme.primaryContainer,
//                   ),
//                 ),
//               ],
//             ),
//
//             // Search Results
//             if (_isSearching)
//               const Padding(
//                 padding: EdgeInsets.all(16),
//                 child: LoadingIndicator(),
//               )
//             else if (_searchResults.isNotEmpty)
//               Container(
//                 margin: const EdgeInsets.only(top: 8),
//                 constraints: const BoxConstraints(maxHeight: 200),
//                 decoration: BoxDecoration(
//                   color: theme.cardColor,
//                   borderRadius: BorderRadius.circular(12),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.1),
//                       blurRadius: 8,
//                     ),
//                   ],
//                 ),
//                 child: ListView.builder(
//                   shrinkWrap: true,
//                   itemCount: _searchResults.length,
//                   itemBuilder: (context, index) {
//                     final bale = _searchResults[index];
//                     return ListTile(
//                       leading: CircleAvatar(
//                         backgroundColor: theme.colorScheme.primaryContainer,
//                         child: const Icon(Icons.inventory_2),
//                       ),
//                       title: Text(bale.baleTag),
//                       subtitle: Text('${bale.mass} kg • ${bale.crop?.name} - ${bale.grade?.name}'),
//                       trailing: const Icon(Icons.add_circle, color: Colors.green),
//                       onTap: () => _selectBale(bale),
//                     );
//                   },
//                 ),
//               ),
//
//             const SizedBox(height: 16),
//
//             // Selected Bales
//             if (_selectedBales.isNotEmpty) ...[
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     'Selected Bales (${_selectedBales.length})',
//                     style: const TextStyle(fontWeight: FontWeight.bold),
//                   ),
//                   TextButton(
//                     onPressed: () => setState(() => _selectedBales.clear()),
//                     child: const Text('Clear All'),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 8),
//               Container(
//                 constraints: const BoxConstraints(maxHeight: 200),
//                 decoration: BoxDecoration(
//                   color: theme.colorScheme.surfaceVariant,
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: ListView.builder(
//                   shrinkWrap: true,
//                   itemCount: _selectedBales.length,
//                   itemBuilder: (context, index) {
//                     final bale = _selectedBales[index];
//                     return ListTile(
//                       dense: true,
//                       leading: const Icon(Icons.check_circle, color: Colors.green, size: 20),
//                       title: Text(bale.baleTag),
//                       subtitle: Text('${bale.mass} kg'),
//                       trailing: IconButton(
//                         icon: const Icon(Icons.close, size: 20),
//                         onPressed: () => _removeBale(bale),
//                       ),
//                     );
//                   },
//                 ),
//               ),
//
//               const SizedBox(height: 16),
//
//               // Summary
//               Container(
//                 padding: const EdgeInsets.all(16),
//                 decoration: BoxDecoration(
//                   color: theme.colorScheme.primaryContainer.withOpacity(0.3),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Column(
//                   children: [
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text('Crop:', style: TextStyle(color: Colors.grey.shade600)),
//                         Text(_trackSelectedCrop?.name ?? '-'),
//                       ],
//                     ),
//                     const SizedBox(height: 4),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text('Grade:', style: TextStyle(color: Colors.grey.shade600)),
//                         Text(_trackSelectedGrade?.name ?? '-'),
//                       ],
//                     ),
//                     const SizedBox(height: 4),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text('Total Mass:', style: TextStyle(color: Colors.grey.shade600)),
//                         Text('${trackMass.toStringAsFixed(2)} kg', style: const TextStyle(fontWeight: FontWeight.bold)),
//                       ],
//                     ),
//                     if (_trackCurrentPrice > 0) ...[
//                       const SizedBox(height: 4),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text('Price:', style: TextStyle(color: Colors.grey.shade600)),
//                           Text('TZS ${_trackCurrentPrice.toStringAsFixed(2)}/kg'),
//                         ],
//                       ),
//                       const Divider(height: 16),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           const Text('Total Amount:', style: TextStyle(fontWeight: FontWeight.bold)),
//                           Text(
//                             'TZS ${trackAmount.toStringAsFixed(0)}',
//                             style: TextStyle(
//                               fontWeight: FontWeight.bold,
//                               fontSize: 18,
//                               color: theme.colorScheme.primary,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ],
//                 ),
//               ),
//
//               const SizedBox(height: 24),
//
//               // Generate Button
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton.icon(
//                   onPressed: _addTrackRebale,
//                   icon: const Icon(Icons.merge),
//                   label: const Text('Generate Rebale'),
//                   style: ElevatedButton.styleFrom(
//                     padding: const EdgeInsets.symmetric(vertical: 16),
//                   ),
//                 ),
//               ),
//             ],
//
//             const SizedBox(height: 24),
//
//             // Accumulated Rebales Preview
//             if (_accumulatedRebales.isNotEmpty)
//               _buildAccumulatedRebalesList(theme),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildAccumulatedRebalesList1(ThemeData theme) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Text(
//               'Accumulated Rebales (${_accumulatedRebales.length})',
//               style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
//             ),
//             TextButton(
//               onPressed: () => setState(() => _accumulatedRebales.clear()),
//               child: const Text('Clear All'),
//             ),
//           ],
//         ),
//         const SizedBox(height: 12),
//         ListView.separated(
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           itemCount: _accumulatedRebales.length,
//           separatorBuilder: (_, __) => const SizedBox(height: 8),
//           itemBuilder: (context, index) {
//             final rebale = _accumulatedRebales[index];
//             return Card(
//               elevation: 0,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 side: BorderSide(color: Colors.grey.shade200),
//               ),
//               child: ListTile(
//                 contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                 leading: Container(
//                   width: 40,
//                   height: 40,
//                   decoration: BoxDecoration(
//                     color: theme.colorScheme.primary.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Icon(
//                     Icons.inventory,
//                     color: theme.colorScheme.primary,
//                   ),
//                 ),
//                 title: Text(
//                   rebale.rebaleTag,
//                   style: const TextStyle(fontWeight: FontWeight.bold),
//                 ),
//                 subtitle: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text('${rebale.crop?.name} - ${rebale.grade?.name}'),
//                     Text(
//                       '${rebale.mass.toStringAsFixed(2)} kg • TZS ${rebale.totalAmount.toStringAsFixed(0)}',
//                       style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
//                     ),
//                     if (rebale.sourceBaleIds.isNotEmpty)
//                       Text(
//                         'Source: ${rebale.sourceBaleIds.length} bales',
//                         style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
//                       ),
//                   ],
//                 ),
//                 trailing: Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     IconButton(
//                       icon: const Icon(Icons.edit, size: 20),
//                       onPressed: () => _editRebale(rebale),
//                     ),
//                     IconButton(
//                       icon: const Icon(Icons.delete, size: 20),
//                       onPressed: () => _removeRebale(rebale.id),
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
// // 🔥 Updated _buildAccumulatedRebalesList with edit/delete
//   Widget _buildAccumulatedRebalesList(ThemeData theme) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
//           Text('Accumulated Rebales (${_accumulatedRebales.length})',
//               style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
//           TextButton(onPressed: () => setState(() => _accumulatedRebales.clear()), child: const Text('Clear All')),
//         ]),
//         const SizedBox(height: 12),
//         ListView.separated(
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           itemCount: _accumulatedRebales.length,
//           separatorBuilder: (_, __) => const SizedBox(height: 8),
//           itemBuilder: (context, index) {
//             final rebale = _accumulatedRebales[index];
//             return Card(
//               elevation: 0,
//               shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
//               child: ListTile(
//                 contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                 leading: Container(
//                   width: 40, height: 40,
//                   decoration: BoxDecoration(
//                       color: theme.colorScheme.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
//                   child: Icon(Icons.inventory, color: theme.colorScheme.primary),
//                 ),
//                 title: Text(rebale.rebaleTag, style: const TextStyle(fontWeight: FontWeight.bold)),
//                 subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//                   Text('${rebale.crop?.name} - ${rebale.grade?.name}'),
//                   Text('${rebale.mass.toStringAsFixed(2)} kg • TZS ${rebale.totalAmount.toStringAsFixed(0)}',
//                       style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
//                   if (rebale.sourceBaleIds.isNotEmpty)
//                     Text('Source: ${rebale.sourceBaleIds.length} bales',
//                         style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
//                 ]),
//                 trailing: Row(mainAxisSize: MainAxisSize.min, children: [
//                   IconButton(icon: const Icon(Icons.edit, size: 20), onPressed: () => _editRebale(rebale)),
//                   IconButton(icon: const Icon(Icons.delete, size: 20), onPressed: () => _removeRebale(rebale.id)),
//                 ]),
//               ),
//             );
//           },
//         ),
//       ],
//     );
//   }
//
//   // 🔥 Professional printing for rebale receipt
//   Future<void> _printRebaleReceipt(BuildContext context, List<Rebale> rebales) async {
//     final printingService = PrintingService();
//
//     final headerInfo = [
//       {'label': 'Receipt', 'value': rebales.first.receiptNumber},
//       {'label': 'Date', 'value': '${rebales.first.rebaleDate.day}/${rebales.first.rebaleDate.month}/${rebales.first.rebaleDate.year}'},
//       {'label': 'Total Rebales', 'value': '${rebales.length}'},
//     ];
//
//     final tableHeaders = ['SN', 'Rebale Tag', 'Crop', 'Grade', 'Mass (kg)', 'Price', 'Total'];
//     final tableRows = rebales.asMap().entries.map((entry) {
//       final r = entry.value;
//       final crop = _crops.firstWhere((c) => c.id == r.cropId);
//       final grade = _grades.firstWhere((g) => g.id == r.gradeId);
//       return [
//         (entry.key + 1).toString(),
//         r.rebaleTag,
//         crop.name,
//         grade.name,
//         r.totalMass.toStringAsFixed(2),
//         'TZS ${r.price.toStringAsFixed(0)}',
//         'TZS ${r.totalAmount.toStringAsFixed(0)}',
//       ];
//     }).toList();
//
//     final totalMass = rebales.fold(0.0, (sum, r) => sum + r.totalMass);
//     final totalAmount = rebales.fold(0.0, (sum, r) => sum + r.totalAmount);
//
//     await printingService.printA4Receipt(
//       title: 'REBALE RECEIPT',
//       receiptNumber: rebales.first.receiptNumber,
//       date: rebales.first.rebaleDate,
//       headerInfo: headerInfo,
//       tableHeaders: tableHeaders,
//       tableRows: tableRows,
//       totalsLabels: ['Total Rebales', 'Total Mass', 'Grand Total'],
//       totalsValues: [
//         '${rebales.length}',
//         '${totalMass.toStringAsFixed(2)} kg',
//         'TZS ${totalAmount.toStringAsFixed(0)}',
//       ],
//     );
//   }
//
//   Widget _buildBottomBar(ThemeData theme) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: theme.scaffoldBackgroundColor,
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, -4),
//           ),
//         ],
//       ),
//       child: SafeArea(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Total Rebales',
//                       style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
//                     ),
//                     Text(
//                       _accumulatedRebales.length.toString(),
//                       style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                     ),
//                   ],
//                 ),
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.end,
//                   children: [
//                     Text(
//                       'Total Mass',
//                       style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
//                     ),
//                     Text(
//                       '${_totalMass.toStringAsFixed(2)} kg',
//                       style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                     ),
//                   ],
//                 ),
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.end,
//                   children: [
//                     Text(
//                       'Total Amount',
//                       style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
//                     ),
//                     Text(
//                       'TZS ${_totalAmount.toStringAsFixed(0)}',
//                       style: TextStyle(
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                         color: theme.colorScheme.primary,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16),
//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton(
//                 onPressed: _isSubmitting ? null : _completeRebaling,
//                 style: ElevatedButton.styleFrom(
//                   padding: const EdgeInsets.symmetric(vertical: 16),
//                   backgroundColor: theme.colorScheme.primary,
//                   foregroundColor: Colors.white,
//                 ),
//                 child: _isSubmitting
//                     ? const LoadingIndicator()
//                     : const Text(
//                   'Complete Rebaling',
//                   style: TextStyle(fontSize: 16),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class AccumulatedRebale {
//   final String id;
//   final String rebaleTag;
//   final int cropId;
//   final int gradeId;
//   final double mass;
//   final double price;
//   final double totalAmount;
//   final List<int?> sourceBaleIds;
//   final Crop? crop;
//   final Grade? grade;
//
//   AccumulatedRebale({
//     required this.id,
//     required this.rebaleTag,
//     required this.cropId,
//     required this.gradeId,
//     required this.mass,
//     required this.price,
//     required this.totalAmount,
//     required this.sourceBaleIds,
//     this.crop,
//     this.grade,
//   });
// }
//
// class RebaleReceiptSheet extends StatelessWidget {
//   final List<Rebale> rebales;
//   final double totalMass;
//   final double totalAmount;
//   final List<Crop> crops;
//   final List<Grade> grades;
//
//   const RebaleReceiptSheet({
//     super.key,
//     required this.rebales,
//     required this.totalMass,
//     required this.totalAmount,
//     required this.crops,
//     required this.grades,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final authProvider = context.read<AuthProvider>();
//     final user = authProvider.currentUser;
//
//     return Container(
//       height: MediaQuery.of(context).size.height * 0.8,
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
//                   width: 60,
//                   height: 60,
//                   decoration: BoxDecoration(
//                     color: Colors.green.shade100,
//                     shape: BoxShape.circle,
//                   ),
//                   child: Icon(
//                     Icons.check_circle,
//                     size: 40,
//                     color: Colors.green.shade700,
//                   ),
//                 ),
//                 const SizedBox(height: 12),
//                 const Text(
//                   'Rebaling Completed!',
//                   style: TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 Text(
//                   'Receipt: ${rebales.first.receiptNumber}',
//                   style: TextStyle(color: Colors.grey.shade600),
//                 ),
//               ],
//             ),
//           ),
//
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 20),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text('Processed by:', style: TextStyle(color: Colors.grey.shade600)),
//                 Text('${user?.firstName} ${user?.lastName} (${user?.code})'),
//               ],
//             ),
//           ),
//
//           const SizedBox(height: 16),
//
//           Expanded(
//             child: ListView.builder(
//               padding: const EdgeInsets.symmetric(horizontal: 20),
//               itemCount: rebales.length,
//               itemBuilder: (context, index) {
//                 final rebale = rebales[index];
//                 final crop = crops.firstWhere((c) => c.id == rebale.cropId);
//                 final grade = grades.firstWhere((g) => g.id == rebale.gradeId);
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
//                     title: Text(rebale.rebaleTag),
//                     subtitle: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text('${crop.name} - ${grade.name}'),
//                         Text(
//                           '${rebale.totalMass.toStringAsFixed(2)} kg @ TZS ${rebale.price}/kg',
//                           style: const TextStyle(fontSize: 12),
//                         ),
//                       ],
//                     ),
//                     trailing: Text(
//                       'TZS ${rebale.totalAmount.toStringAsFixed(0)}',
//                       style: const TextStyle(fontWeight: FontWeight.bold),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),
//
//           Container(
//             padding: const EdgeInsets.all(20),
//             decoration: BoxDecoration(
//               color: theme.cardColor,
//               border: Border(top: BorderSide(color: Colors.grey.shade200)),
//             ),
//             child: Column(
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     const Text('Total Rebales:'),
//                     Text(rebales.length.toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
//                   ],
//                 ),
//                 const SizedBox(height: 4),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     const Text('Total Mass:'),
//                     Text('${totalMass.toStringAsFixed(2)} kg', style: const TextStyle(fontWeight: FontWeight.bold)),
//                   ],
//                 ),
//                 const SizedBox(height: 8),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     const Text(
//                       'Total Amount:',
//                       style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//                     ),
//                     Text(
//                       'TZS ${totalAmount.toStringAsFixed(0)}',
//                       style: TextStyle(
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                         color: theme.colorScheme.primary,
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 16),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: OutlinedButton.icon(
//                         onPressed: () => Navigator.pop(context),
//                         icon: const Icon(Icons.close),
//                         label: const Text('Close'),
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: ElevatedButton.icon(
//                         onPressed: () {
//                           // Print functionality
//                           Navigator.pop(context);
//                         },
//                         icon: const Icon(Icons.print),
//                         label: const Text('Print'),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
// lib/screens/operations/rebale_screen.dart
// Complete enhanced version with all requested features

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:ukulima_mobile_v1/config/app_config.dart';
import 'package:ukulima_mobile_v1/core/services/printing_service.dart';
import 'package:ukulima_mobile_v1/core/utils/currency.dart';
import 'package:ukulima_mobile_v1/models/crop.dart';
import 'package:ukulima_mobile_v1/models/grade.dart';
import 'package:ukulima_mobile_v1/repositories/location_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../providers/sync_provider.dart';
import '../../models/bale.dart';
import '../../models/rebale.dart';
import '../../repositories/rebale_repository.dart';
import '../../repositories/bale_repository.dart';
import '../../repositories/crop_repository.dart';
import '../../repositories/grade_repository.dart';
import '../../repositories/price_repository.dart';
import '../../widgets/common/animated_app_bar.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/forms/searchable_dropdown.dart';
import '../../widgets/forms/numeric_input.dart';
import '../../widgets/forms/barcode_scanner.dart';
import '../../config/app_config.dart';

enum RebaleMode { manual, track }

class RebaleScreen extends StatefulWidget {
  const RebaleScreen({super.key});

  @override
  State<RebaleScreen> createState() => _RebaleScreenState();
}

class _RebaleScreenState extends State<RebaleScreen>
    with TickerProviderStateMixin {
  final RebaleRepository _rebaleRepository = RebaleRepository();
  final BaleRepository _baleRepository = BaleRepository();
  final CropRepository _cropRepository = CropRepository();
  final GradeRepository _gradeRepository = GradeRepository();
  final PriceRepository _priceRepository = PriceRepository();

  late AnimationController _animationController;
  late TabController _tabController;

  RebaleMode _mode = RebaleMode.manual;

  // Manual mode
  final _manualFormKey = GlobalKey<FormState>();
  final _rebaleTagController = TextEditingController();
  final _massController = TextEditingController();
  Crop? _selectedCrop;
  Grade? _selectedGrade;
  double _currentPrice = 0;

  // Track mode
  final _trackFormKey = GlobalKey<FormState>();
  final _trackRebaleTagController = TextEditingController();
  final _baleSearchController = TextEditingController();
  List<Bale> _selectedBales = [];
  List<Bale> _availableBales = [];
  List<Bale> _searchResults = [];
  final Set<int> _usedBaleIds = {};
  Crop? _trackSelectedCrop;
  Grade? _trackSelectedGrade;
  double _trackCurrentPrice = 0;

  // Accumulated rebales
  final List<AccumulatedRebale> _accumulatedRebales = [];

  // Editing state
  AccumulatedRebale? _editingRebale;

  // Loading states
  bool _isLoading = true;
  bool _isSubmitting = false;
  bool _isSearching = false;

  // Data caches
  List<Crop> _crops = [];
  List<Grade> _grades = [];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _tabController.dispose();
    _rebaleTagController.dispose();
    _massController.dispose();
    _trackRebaleTagController.dispose();
    _baleSearchController.dispose();
    super.dispose();
  }

  Future<void> _loadData1() async {
    setState(() => _isLoading = true);
    try {
      final crops = await _cropRepository.getCrops();
      final grades = await _gradeRepository.getGrades();
      final availableBales = await _baleRepository.getAvailableBales();
      setState(() {
        _crops = crops;
        _grades = grades;
        _availableBales = availableBales;
      });
    } catch (e) {
      _showSnackBar('Failed to load data: $e', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }
  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final crops = await _cropRepository.getCrops();
      final grades = await _gradeRepository.getGrades();
      // 🔥 Only get bales that haven't been rebaled (status = 'purchased')
      final availableBales = await _baleRepository.getAvailableBales(); // This already filters by status='purchased'

      setState(() {
        _crops = crops;
        _grades = grades;
        _availableBales = availableBales.where((b) => !_usedBaleIds.contains(b.id)).toList();
      });
    } catch (e) {
      _showSnackBar('Failed to load data: $e', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // 🔥 Get available bales that haven't been rebaled and aren't already selected
  List<Bale> get _selectableBales {
    final selectedIds = _selectedBales.map((b) => b.id).toSet();
    return _availableBales.where((b) => !selectedIds.contains(b.id)).toList();
  }

  Future<void> _searchBales(String query) async {
    if (query.length < 2) {
      setState(() => _searchResults = []);
      return;
    }
    setState(() => _isSearching = true);
    try {
      final selectable = _selectableBales;
      final results = selectable.where((bale) {
        return bale.baleTag.toLowerCase().contains(query.toLowerCase());
      }).toList();
      setState(() => _searchResults = results);
    } finally {
      setState(() => _isSearching = false);
    }
  }

  Future<void> _selectBale(Bale bale) async {
    if (_selectedBales.any((b) => b.id == bale.id)) {
      _showSnackBar('Bale already selected', isError: true);
      return;
    }

    if (_selectedBales.isNotEmpty) {
      if (bale.cropId != _trackSelectedCrop?.id || bale.gradeId != _trackSelectedGrade?.id) {
        _showSnackBar('All bales must have the same crop and grade', isError: true);
        return;
      }
    } else {
      final crop = _crops.firstWhere((c) => c.id == bale.cropId);
      final grade = _grades.firstWhere((g) => g.id == bale.gradeId);
      final price = await _priceRepository.getCurrentPrice(bale.cropId, bale.gradeId);
      setState(() {
        _trackSelectedCrop = crop;
        _trackSelectedGrade = grade;
        _trackCurrentPrice = price;
      });
    }

    setState(() {
      _selectedBales.add(bale);
      _baleSearchController.clear();
      _searchResults = []; // Clear search results
    });
    _showSnackBar('Bale added: ${bale.baleTag}');
  }

  void _removeBale(Bale bale) {
    setState(() {
      _selectedBales.remove(bale);
      if (_selectedBales.isEmpty) {
        _trackSelectedCrop = null;
        _trackSelectedGrade = null;
        _trackCurrentPrice = 0;
      }
    });
    _showSnackBar('Bale removed');
  }

  Future<void> _handleCropChange(Crop? crop) async {
    setState(() => _selectedCrop = crop);
    if (crop != null && _selectedGrade != null) {
      final price = await _priceRepository.getCurrentPrice(crop.id, _selectedGrade!.id);
      setState(() => _currentPrice = price);
    }
  }

  Future<void> _handleGradeChange(Grade? grade) async {
    setState(() => _selectedGrade = grade);
    if (_selectedCrop != null && grade != null) {
      final price = await _priceRepository.getCurrentPrice(_selectedCrop!.id, grade.id);
      setState(() => _currentPrice = price);
    }
  }

  void _addManualRebale() {
    if (!_manualFormKey.currentState!.validate()) return;
    if (_selectedCrop == null || _selectedGrade == null) {
      _showSnackBar('Please select crop and grade', isError: true);
      return;
    }
    if (_currentPrice <= 0) {
      _showSnackBar('Price not available for selected crop & grade', isError: true);
      return;
    }

    final tag = _rebaleTagController.text.trim();
    final mass = double.tryParse(_massController.text);

    // 🔥 Check duplicate in queue
    if (_accumulatedRebales.any((r) => r.rebaleTag.toLowerCase() == tag.toLowerCase())) {
      _showSnackBar('Rebale tag already exists in queue', isError: true);
      return;
    }

    // 🔥 Check duplicate in database
    if (_editingRebale == null) {
      // Would check database here
    }

    if (mass == null || mass <= 0) {
      _showSnackBar('Invalid mass value', isError: true);
      return;
    }

    final totalAmount = mass * _currentPrice;
    final rebale = AccumulatedRebale(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      rebaleTag: tag,
      cropId: _selectedCrop!.id,
      gradeId: _selectedGrade!.id,
      mass: mass,
      price: _currentPrice,
      totalAmount: totalAmount,
      sourceBaleIds: [],
      crop: _selectedCrop,
      grade: _selectedGrade,
    );

    if (_editingRebale != null) {
      setState(() {
        final index = _accumulatedRebales.indexWhere((r) => r.id == _editingRebale!.id);
        _accumulatedRebales[index] = rebale;
        _editingRebale = null;
      });
      _showSnackBar('Rebale updated');
    } else {
      setState(() => _accumulatedRebales.add(rebale));
      _showSnackBar('Rebale added');
    }
    _clearManualForm();
  }

  void _addTrackRebale() {
    if (!_trackFormKey.currentState!.validate()) return;
    if (_selectedBales.isEmpty) {
      _showSnackBar('Please select at least one bale', isError: true);
      return;
    }

    final tag = _trackRebaleTagController.text.trim();
    // 🔥 Check duplicate
    if (_accumulatedRebales.any((r) => r.rebaleTag.toLowerCase() == tag.toLowerCase())) {
      _showSnackBar('Rebale tag already exists in queue', isError: true);
      return;
    }

    final totalMass = _selectedBales.fold(0.0, (sum, b) => sum + b.mass);
    final totalAmount = totalMass * _trackCurrentPrice;

    final rebale = AccumulatedRebale(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      rebaleTag: tag,
      cropId: _trackSelectedCrop!.id,
      gradeId: _trackSelectedGrade!.id,
      mass: totalMass,
      price: _trackCurrentPrice,
      totalAmount: totalAmount,
      sourceBaleIds: _selectedBales.map((b) => b.id).toList(),
      crop: _trackSelectedCrop,
      grade: _trackSelectedGrade,
    );


    // 🔥 Mark these bales as used
    _usedBaleIds.addAll(_selectedBales.map((b) => b.id!));

    // Refresh available bales
    _loadData();

    setState(() {
      _accumulatedRebales.add(rebale);
      _selectedBales = [];
      _trackSelectedCrop = null;
      _trackSelectedGrade = null;
      _trackCurrentPrice = 0;
      _searchResults = [];
    });
    _clearTrackForm();
    _showSnackBar('Rebale generated from ${rebale.sourceBaleIds.length} bales');
  }

  void _editRebale(AccumulatedRebale rebale) {
    if (_mode == RebaleMode.manual) {
      setState(() {
        _editingRebale = rebale;
        _rebaleTagController.text = rebale.rebaleTag;
        _massController.text = rebale.mass.toString();
        _selectedCrop = rebale.crop;
        _selectedGrade = rebale.grade;
        _currentPrice = rebale.price;
      });
    }
    _tabController.animateTo(0);
  }

  void _removeRebale(String id) {
    setState(() {
      _accumulatedRebales.removeWhere((r) => r.id == id);
      if (_editingRebale?.id == id) {
        _editingRebale = null;
        _clearManualForm();
      }
    });
    _showSnackBar('Rebale removed');
  }

  void _clearManualForm({String? coverage}) {
    _manualFormKey.currentState?.reset();
    _rebaleTagController.clear();
    _massController.clear();
    setState(() {
      if (coverage != 'partial') _selectedCrop = null;
      _selectedGrade = null;
      _currentPrice = 0;
    });
  }

  void _clearTrackForm() {
    _trackFormKey.currentState?.reset();
    _trackRebaleTagController.clear();
    _baleSearchController.clear();
    setState(() => _searchResults = []);
  }

  Future<void> _completeRebaling() async {
    if (_isSubmitting) return;
    if (_accumulatedRebales.isEmpty) {
      _showSnackBar('No rebales to process', isError: true);
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      final authProvider = context.read<AuthProvider>();
      final user = authProvider.currentUser;
      final now = DateTime.now();
      final baseReceiptNumber = 'REB-${AppConfig.deviceId}-${now.millisecondsSinceEpoch}';

      final rebalesList = <Rebale>[];
      final baleIdsList = <List<int>>[];

      for (var i = 0; i < _accumulatedRebales.length; i++) {
        final r = _accumulatedRebales[i];
        final baleIds = r.sourceBaleIds.whereType<int>().toList();
        final rebale = Rebale(
          id: 0, rebaleTag: r.rebaleTag, receiptNumber: baseReceiptNumber,
          cropId: r.cropId, gradeId: r.gradeId, totalMass: r.mass,
          price: r.price, totalAmount: r.totalAmount,
          warehouseId: user?.warehouseId ?? 1, buyerId: user?.id ?? 1,
          sourceBaleIds: baleIds.isNotEmpty ? baleIds.join(',') : null,
          rebaleDate: now, status: 'stored', createdAt: now, updatedAt: now, deviceId: AppConfig.deviceId,
        );
        rebalesList.add(rebale);
        baleIdsList.add(baleIds);
      }

      final createdRebales = await _rebaleRepository.createRebalesBatch(rebalesList, baleIdsList);
      if (createdRebales == null || createdRebales.isEmpty) throw Exception('Failed to create rebales');
      if (mounted) context.read<SyncProvider>().markPendingSync();

      // 🔥 Mark source bales as used
      for (final baleIds in baleIdsList) {
        _usedBaleIds.addAll(baleIds);
      }
      _showReceipt(createdRebales, baseReceiptNumber);
      // Reset form but KEEP used IDs
      setState(() {
        _accumulatedRebales.clear();
        _editingRebale = null;
        _selectedBales = [];
        // 🔥 Filter out used bales from available list
        _availableBales = _availableBales
            .where((b) => !_usedBaleIds.contains(b.id))
            .toList();
      });
      _showSnackBar('${createdRebales.length} rebale(s) created successfully');
    } catch (e) {
      _showSnackBar('Failed to complete rebaling: $e', isError: true);
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  void _showReceipt(List<Rebale> rebales, String receiptNumber) {
    final totalMass = rebales.fold(0.0, (sum, r) => sum + r.totalMass);
    final totalAmount = rebales.fold(0.0, (sum, r) => sum + r.totalAmount);
    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (context) => RebaleReceiptSheet(
        rebales: rebales, totalMass: totalMass, totalAmount: totalAmount,
        crops: _crops, grades: _grades, receiptNumber: receiptNumber,
      ),
    );
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message), backgroundColor: isError ? Colors.red : Colors.green,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.only(bottom: 100, left: 16, right: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  void _scanBarcode() async {
    final result = await Navigator.push<String>(context, MaterialPageRoute(
      builder: (context) => BarcodeScanner(onScan: (code) => Navigator.pop(context, code), onClose: () => Navigator.pop(context)),
    ));
    if (result != null) {
      if (_mode == RebaleMode.manual) {
        _rebaleTagController.text = result;
      } else {
        _baleSearchController.text = result;
        _searchBales(result);
      }
    }
  }

  double get _totalMass => _accumulatedRebales.fold(0.0, (sum, r) => sum + r.mass);
  double get _totalAmount => _accumulatedRebales.fold(0.0, (sum, r) => sum + r.totalAmount);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      // appBar: AnimatedAppBar(title: l10n.rebale, leading: TabBar(
      //   controller: _tabController,
      //   onTap: (index) => setState(() { _mode = index == 0 ? RebaleMode.manual : RebaleMode.track; _editingRebale = null; }),
      //   tabs: const [Tab(icon: Icon(Icons.edit_note), text: 'Manual'), Tab(icon: Icon(Icons.track_changes), text: 'Track Bales')],
      // )),
      body: _isLoading ?
      const Center(child: LoadingIndicator()) :
      Column(
        children: [
          // Container(
          //   padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          //   decoration: BoxDecoration(
          //     color: theme.colorScheme.surfaceVariant.withOpacity(0.5),
          //     border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
          //   ),
          //   child: Row(
          //     children: [
          //       Text(
          //         l10n.rebale,
          //         style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          //       ),
          //       const Spacer(),
          //       // Action buttons moved here
          //       IconButton(
          //         icon: const Icon(Icons.receipt_outlined),
          //         onPressed: () => Navigator.pushNamed(context, '/receipts'),
          //         tooltip: 'Receipts',
          //       ),
          //     ],
          //   ),
          // ),
          // TabBar
          TabBar(
            controller: _tabController,
            onTap: (index) {
              setState(() {
                _mode = index == 0 ? RebaleMode.manual : RebaleMode.track;
                _editingRebale = null;
              });
            },
            tabs: const [
              Tab(icon: Icon(Icons.edit_note), text: 'Manual'),
              Tab(icon: Icon(Icons.track_changes), text: 'Track Bales'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [_buildManualMode(theme), _buildTrackMode(theme)],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _accumulatedRebales.isNotEmpty ? _buildBottomBar(theme) : null,
    );
  }

  Widget _buildManualMode(ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(key: _manualFormKey, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Rebale Details', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: TextFormField(
            controller: _rebaleTagController,
            decoration: const InputDecoration(labelText: 'Rebale Tag', hintText: 'RB-2026-0001', prefixIcon: Icon(Icons.qr_code)),
            validator: (v) => v?.isEmpty == true ? 'Required' : null,
            onTap: () => _rebaleTagController.clear(),
          )),
          const SizedBox(width: 8),
          IconButton(onPressed: _scanBarcode, icon: const Icon(Icons.qr_code_scanner), tooltip: 'Scan',
              style: IconButton.styleFrom(backgroundColor: theme.colorScheme.primaryContainer)),
        ]),
        const SizedBox(height: 16),
        SearchableDropdown<Crop>(
          hintText: 'Select Crop', displayValue: (crop) => '${crop.name} (${crop.code})',
          showInitialResults: true, initialResults: _crops,
          onSearch: (query) async => _crops.where((c) => c.name.toLowerCase().contains(query.toLowerCase()) || c.code.toLowerCase().contains(query.toLowerCase())).toList(),
          onSelected: _handleCropChange,
          itemBuilder: (crop) => ListTile(leading: const Icon(Icons.grass), title: Text(crop.name), subtitle: Text(crop.code)),
        ),
        const SizedBox(height: 16),
        SearchableDropdown<Grade>(
          hintText: 'Select Grade', displayValue: (grade) => '${grade.name} (${grade.code})',
          showInitialResults: true, initialResults: _grades,
          onSearch: (query) async => _grades.where((g) => g.name.toLowerCase().contains(query.toLowerCase()) || g.code.toLowerCase().contains(query.toLowerCase())).toList(),
          onSelected: _handleGradeChange,
          itemBuilder: (grade) => ListTile(leading: const Icon(Icons.star), title: Text(grade.name), subtitle: Text(grade.code)),
        ),
        const SizedBox(height: 16),
        NumericInput(label: 'Mass (kg)', initialValue: 0, min: 0.01, step: 0.1,
            onChanged: (value) => _massController.text = value.toString(), unit: 'kg'),
        const SizedBox(height: 16),
        if (_currentPrice > 0)
          Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: theme.colorScheme.primaryContainer.withOpacity(0.3), borderRadius: BorderRadius.circular(12)),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Price per kg:', style: TextStyle(color: Colors.grey.shade600)),
                Text('TZS ${_currentPrice.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ])),
        const SizedBox(height: 24),
        SizedBox(width: double.infinity, child: ElevatedButton.icon(
          onPressed: _addManualRebale,
          icon: Icon(_editingRebale != null ? Icons.check : Icons.add),
          label: Text(_editingRebale != null ? 'Update Rebale' : 'Add Rebale'),
          style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
        )),
        if (_editingRebale != null) ...[const SizedBox(height: 8),
          TextButton(onPressed: () { setState(() { _editingRebale = null; _clearManualForm(); }); }, child: const Text('Cancel Editing')),
        ],
        const SizedBox(height: 24),
        if (_accumulatedRebales.isNotEmpty) _buildAccumulatedRebalesList(theme),
      ])),
    );
  }

  Widget _buildTrackMode(ThemeData theme) {
    final trackMass = _selectedBales.fold(0.0, (sum, b) => sum + b.mass);
    final trackAmount = trackMass * _trackCurrentPrice;
    final selectableBales = _selectableBales;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(key: _trackFormKey, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Rebale Details', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        TextFormField(
          controller: _trackRebaleTagController,
          decoration: const InputDecoration(labelText: 'Rebale Tag', hintText: 'RB-2026-0001', prefixIcon: Icon(Icons.qr_code)),
          validator: (v) => v?.isEmpty == true ? 'Required' : null,
          onTap: () => _trackRebaleTagController.clear(),
        ),
        const SizedBox(height: 24),
        Text('Select Source Bales', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text('Search and add bales to combine into this rebale', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
        const SizedBox(height: 16),
        // Search field
        Row(children: [
          Expanded(child: TextField(
            controller: _baleSearchController,
            decoration: InputDecoration(
              hintText: 'Search bale by tag...', prefixIcon: const Icon(Icons.search),
              suffixIcon: _baleSearchController.text.isNotEmpty ? IconButton(icon: const Icon(Icons.clear), onPressed: () { _baleSearchController.clear(); setState(() => _searchResults = []); }) : null,
            ),
            onChanged: _searchBales,
          )),
          const SizedBox(width: 8),
          IconButton(onPressed: _scanBarcode, icon: const Icon(Icons.qr_code_scanner), style: IconButton.styleFrom(backgroundColor: theme.colorScheme.primaryContainer)),
        ]),
        // 🔥 Available bales list with checkboxes
        if (selectableBales.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Available Bales (${selectableBales.length})', style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Container(
            constraints: const BoxConstraints(maxHeight: 200),
            decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
            child: ListView.builder(
              shrinkWrap: true, itemCount: selectableBales.length,
              itemBuilder: (context, index) {
                final bale = selectableBales[index];
                return ListTile(
                  dense: true,
                  leading: const Icon(Icons.check_box_outline_blank, size: 20),
                  title: Text(bale.baleTag),
                  subtitle: Text('${bale.mass} kg • ${bale.crop?.name} - ${bale.grade?.name}', style: const TextStyle(fontSize: 12)),
                  trailing: const Icon(Icons.add_circle, color: Colors.green, size: 20),
                  onTap: () => _selectBale(bale),
                );
              },
            ),
          ),
        ],
        // Search results
        if (_isSearching) const Padding(padding: EdgeInsets.all(16), child: LoadingIndicator())
        else if (_searchResults.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 8), constraints: const BoxConstraints(maxHeight: 200),
            decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8)]),
            child: ListView.builder(shrinkWrap: true, itemCount: _searchResults.length, itemBuilder: (context, index) {
              final bale = _searchResults[index];
              return ListTile(
                leading: CircleAvatar(backgroundColor: theme.colorScheme.primaryContainer, child: const Icon(Icons.inventory_2)),
                title: Text(bale.baleTag),
                subtitle: Text('${bale.mass} kg • ${bale.crop?.name} - ${bale.grade?.name}'),
                trailing: const Icon(Icons.add_circle, color: Colors.green),
                onTap: () => _selectBale(bale),
              );
            }),
          ),
        const SizedBox(height: 16),
        if (_selectedBales.isNotEmpty) ...[
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Selected Bales (${_selectedBales.length})', style: const TextStyle(fontWeight: FontWeight.bold)),
            TextButton(onPressed: () => setState(() => _selectedBales.clear()), child: const Text('Clear All')),
          ]),
          const SizedBox(height: 8),
          Container(
            constraints: const BoxConstraints(maxHeight: 200), decoration: BoxDecoration(color: theme.colorScheme.surfaceVariant, borderRadius: BorderRadius.circular(12)),
            child: ListView.builder(shrinkWrap: true, itemCount: _selectedBales.length, itemBuilder: (context, index) {
              final bale = _selectedBales[index];
              return ListTile(dense: true, leading: const Icon(Icons.check_circle, color: Colors.green, size: 20),
                  title: Text(bale.baleTag), subtitle: Text('${bale.mass} kg'),
                  trailing: IconButton(icon: const Icon(Icons.close, size: 20), onPressed: () => _removeBale(bale)));
            }),
          ),
          const SizedBox(height: 16),
          Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: theme.colorScheme.primaryContainer.withOpacity(0.3), borderRadius: BorderRadius.circular(12)),
              child: Column(children: [
                _buildTrackRow('Crop:', _trackSelectedCrop?.name ?? '-'),
                _buildTrackRow('Grade:', _trackSelectedGrade?.name ?? '-'),
                _buildTrackRow('Total Mass:', '${trackMass.toStringAsFixed(2)} kg', bold: true),
                if (_trackCurrentPrice > 0) ...[
                  _buildTrackRow('Price:', 'TZS ${_trackCurrentPrice.toStringAsFixed(2)}/kg'),
                  const Divider(height: 16),
                  _buildTrackRow('Total Amount:', 'TZS ${trackAmount.toStringAsFixed(0)}', bold: true, large: true),
                ],
              ])),
          const SizedBox(height: 24),
          SizedBox(width: double.infinity, child: ElevatedButton.icon(
            onPressed: _addTrackRebale, icon: const Icon(Icons.merge), label: const Text('Generate Rebale'),
            style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
          )),
        ],
        const SizedBox(height: 24),
        if (_accumulatedRebales.isNotEmpty) _buildAccumulatedRebalesList(theme),
      ])),
    );
  }

  Widget _buildTrackRow(String label, String value, {bool bold = false, bool large = false}) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: TextStyle(color: Colors.grey.shade600)),
      Text(value, style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal, fontSize: large ? 18 : 14)),
    ]);
  }

  Widget _buildAccumulatedRebalesList(ThemeData theme) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('Accumulated Rebales (${_accumulatedRebales.length})', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        TextButton(onPressed: () => setState(() => _accumulatedRebales.clear()), child: const Text('Clear All')),
      ]),
      const SizedBox(height: 12),
      ListView.separated(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        itemCount: _accumulatedRebales.length, separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final rebale = _accumulatedRebales[index];
          return Card(elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: Container(width: 40, height: 40, decoration: BoxDecoration(color: theme.colorScheme.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                  child: Icon(Icons.inventory, color: theme.colorScheme.primary)),
              title: Text(rebale.rebaleTag, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${rebale.crop?.name} - ${rebale.grade?.name}'),
                Text('${rebale.mass.toStringAsFixed(2)} kg • TZS ${rebale.totalAmount.toStringAsFixed(0)}', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                if (rebale.sourceBaleIds.isNotEmpty) Text('Source: ${rebale.sourceBaleIds.length} bales', style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
              ]),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(icon: const Icon(Icons.edit, size: 20), onPressed: () => _editRebale(rebale)),
                IconButton(icon: const Icon(Icons.delete, size: 20), onPressed: () => _removeRebale(rebale.id)),
              ]),
            ),
          );
        },
      ),
    ]);
  }

  Widget _buildBottomBar(ThemeData theme) {
    return Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: theme.scaffoldBackgroundColor,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -4))]),
      child: SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          _buildBottomStat('Total Rebales', _accumulatedRebales.length.toString()),
          _buildBottomStat('Total Mass', '${_totalMass.toStringAsFixed(2)} kg'),
          _buildBottomStat('Total Amount', 'TZS ${_totalAmount.toStringAsFixed(0)}', highlight: true),
        ]),
        const SizedBox(height: 16),
        SizedBox(width: double.infinity, child: ElevatedButton(
          onPressed: _isSubmitting ? null : _completeRebaling,
          style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), backgroundColor: theme.colorScheme.primary, foregroundColor: Colors.white),
          child: _isSubmitting ? const LoadingIndicator() : const Text('Complete Rebaling', style: TextStyle(fontSize: 16)),
        )),
      ])),
    );
  }

  Widget _buildBottomStat(String label, String value, {bool highlight = false}) {
    return Column(children: [
      Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
      Text(value, style: TextStyle(fontSize: highlight ? 20 : 18, fontWeight: FontWeight.bold,
          color: highlight ? Theme.of(context).colorScheme.primary : null)),
    ]);
  }
}

class AccumulatedRebale {
  final String id;
  final String rebaleTag;
  final int cropId;
  final int gradeId;
  final double mass;
  final double price;
  final double totalAmount;
  final List<int?> sourceBaleIds;
  final Crop? crop;
  final Grade? grade;
  AccumulatedRebale({required this.id, required this.rebaleTag, required this.cropId, required this.gradeId,
    required this.mass, required this.price, required this.totalAmount, required this.sourceBaleIds, this.crop, this.grade});
}

// 🔥 ENHANCED REBALE RECEIPT WITH PRINT
class RebaleReceiptSheet extends StatelessWidget {
  final List<Rebale> rebales;
  final double totalMass;
  final double totalAmount;
  final List<Crop> crops;
  final List<Grade> grades;
  final String receiptNumber;

  const RebaleReceiptSheet({super.key, required this.rebales, required this.totalMass, required this.totalAmount,
    required this.crops, required this.grades, required this.receiptNumber});


// 🔥 New method to get buyer's location hierarchy
  Future<Map<String, String>> _getBuyerLocationInfo(int? locationId) async {
    if (locationId == null) return {};
    try {
      final locationRepo = LocationRepository();
      return await locationRepo.getLocationHierarchy(locationId);
    } catch (e) {
      return {};
    }
  }

  Future<void> _printA4Receipt(BuildContext context) async {
    final printingService = PrintingService();
    final user = context.read<AuthProvider>().currentUser;
    final Map<String, String> buyerLocationInfo = await _getBuyerLocationInfo(user!.locationId);
    final now = DateTime.now();
    final headerInfo = [
      {'label':'Processed by', 'value': '${user?.firstName} ${user?.lastName}'},
      {'label':'Code', 'value': user?.code ?? 'N/A'},
      {'label':'Date', 'value': '${rebales.first.rebaleDate.day}/${rebales.first.rebaleDate.month}/${rebales.first.rebaleDate.year}'},
    ];

    if (buyerLocationInfo.containsKey('cpp')) {
      headerInfo.add({
        'label': 'CPP',
        'value': buyerLocationInfo['cpp']!,
      });
    }

    if (buyerLocationInfo.containsKey('zone')) {
      headerInfo.add({
        'label': 'Zone',
        'value': buyerLocationInfo['zone']!,
      });
    }

    if (buyerLocationInfo.containsKey('name')) {
      headerInfo.add({
        'label': 'Location',
        'value': buyerLocationInfo['name']!,
      });
    }
    headerInfo.add({'label':'Date', 'value':'${now.day}/${now.month}/${now.year} ${now.hour}:${now.minute.toString().padLeft(2, '0')}'});

    final tableHeaders = ['SN', 'Rebale Tag', 'Crop', 'Grade', 'Mass (kg)', 'Price/kg', 'Total'];
    final tableRows = <List<String>>[];
    for (var i = 0; i < rebales.length; i++) {
      final r = rebales[i];
      final crop = crops.firstWhere((c) => c.id == r.cropId, orElse: () => Crop(id: 0, name: 'N/A', code: ''));
      final grade = grades.firstWhere((g) => g.id == r.gradeId, orElse: () => Grade(id: 0, name: 'N/A', code: ''));
      tableRows.add(['${i + 1}', r.rebaleTag, crop.name, grade.name, r.totalMass.toStringAsFixed(2), 'TZS ${r.price}', 'TZS ${r.totalAmount.toStringAsFixed(0)}']);
    }
    final quantityColumnTotal = totalMass.toStringAsFixed(0);
    final totalColumnTotal = formatTsh(totalAmount);
    final totalsLabels = ['Total Rebales: ${rebales.length}', 'Total Mass: ${totalMass.toStringAsFixed(2)} kg'];
    final totalsValues = ['', '${formatTsh(totalAmount)}'];

    await printingService.printA4Receipt(
      title: 'REBALE RECEIPT', receiptNumber: receiptNumber, date: rebales.first.rebaleDate,
      headerInfo: headerInfo, tableHeaders: tableHeaders, tableRows: tableRows,
      totalsLabels: totalsLabels, totalsValues: totalsValues,
      totalsRow:[quantityColumnTotal,totalColumnTotal]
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
          const Text('Rebaling Completed!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Text(receiptNumber, style: TextStyle(color: Colors.grey.shade600)),
        ])),
        Expanded(child: ListView(padding: const EdgeInsets.symmetric(horizontal: 20), children: [
          ...rebales.asMap().entries.map((entry) {
            final i = entry.key;
            final r = entry.value;
            final crop = crops.firstWhere((c) => c.id == r.cropId, orElse: () => Crop(id: 0, name: 'N/A', code: ''));
            final grade = grades.firstWhere((g) => g.id == r.gradeId, orElse: () => Grade(id: 0, name: 'N/A', code: ''));
            return Card(margin: const EdgeInsets.only(bottom: 8), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  leading: CircleAvatar(backgroundColor: theme.colorScheme.primaryContainer, child: Text('${i + 1}')),
                  title: Text(r.rebaleTag),
                  subtitle: Text('${crop.name} - ${grade.name} | ${r.totalMass.toStringAsFixed(2)} kg @ TZS ${r.price}/kg', style: const TextStyle(fontSize: 12)),
                  trailing: Text('TZS ${r.totalAmount.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                ));
          }),
          const Divider(height: 24),
          _buildSummaryRow(context,'Total Rebales:', rebales.length.toString()),
          _buildSummaryRow(context,'Total Mass:', '${totalMass.toStringAsFixed(2)} kg'),
          _buildSummaryRow(context,'Total Amount:', 'TZS ${totalAmount.toStringAsFixed(0)}', highlight: true),
        ])),
        Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: theme.cardColor, border: Border(top: BorderSide(color: Colors.grey.shade200))),
            child: Row(children: [
              Expanded(child: OutlinedButton.icon(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close), label: const Text('Close'))),
              const SizedBox(width: 12),
              Expanded(child: ElevatedButton.icon(onPressed: () => _printA4Receipt(context), icon: const Icon(Icons.print), label: const Text('Print'))),
            ])),
      ]),
    );
  }

  Widget _buildSummaryRow(BuildContext context,String label, String value, {bool highlight = false}) {
    return Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: TextStyle(color: Colors.grey.shade600)),
      Text(value, style: TextStyle(fontWeight: highlight ? FontWeight.bold : FontWeight.w500, fontSize: highlight ? 18 : 14, color: highlight ? Theme.of(context).colorScheme.primary : null)),
    ]));
  }
}