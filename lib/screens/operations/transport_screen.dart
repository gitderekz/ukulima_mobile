// // lib/screens/operations/transport_screen.dart
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../../l10n/app_localizations.dart';
// import '../../providers/auth_provider.dart';
// import '../../providers/sync_provider.dart';
// import '../../models/transport.dart';
// import '../../models/rebale.dart';
// import '../../models/location.dart';
// import '../../repositories/transport_repository.dart';
// import '../../repositories/rebale_repository.dart';
// import '../../repositories/location_repository.dart';
// import '../../widgets/common/animated_app_bar.dart';
// import '../../widgets/common/loading_indicator.dart';
// import '../../widgets/common/empty_state.dart';
// import '../../widgets/forms/searchable_dropdown.dart';
// import '../../config/app_config.dart';
// import '../../core/utils/validators.dart';
//
// class TransportScreen extends StatefulWidget {
//   const TransportScreen({super.key});
//
//   @override
//   State<TransportScreen> createState() => _TransportScreenState();
// }
//
// class _TransportScreenState extends State<TransportScreen>
//     with SingleTickerProviderStateMixin {
//   final TransportRepository _transportRepository = TransportRepository();
//   final RebaleRepository _rebaleRepository = RebaleRepository();
//   final LocationRepository _locationRepository = LocationRepository();
//
//   late AnimationController _animationController;
//
//   final _formKey = GlobalKey<FormState>();
//   final _driverNameController = TextEditingController();
//   final _driverPhoneController = TextEditingController();
//   final _truckPlate1Controller = TextEditingController();
//   final _truckPlate2Controller = TextEditingController();
//   final _rebaleSearchController = TextEditingController();
//
//   List<Rebale> _selectedRebales = [];
//   List<Rebale> _availableRebales = [];
//   List<Rebale> _searchResults = [];
//   List<Location> _locations = [];
//   Location? _originLocation;
//   Location? _destinationLocation;
//
//   bool _isLoading = true;
//   bool _isSubmitting = false;
//   bool _isSearching = false;
//
// // 🔥 Checkbox list for rebale selection
//   List<Rebale> _allAvailableRebales = [];
//   final Set<int> _selectedRebaleIds = {}; // Track selected by ID
//   String _rebaleListSearchQuery = '';
//
// // 🔥 Load all available rebales for checkbox selection
//   Future<void> _loadAllRebales() async {
//     _allAvailableRebales = await _rebaleRepository.getAvailableRebales();
//     setState(() {});
//   }
//
// // 🔥 Filter rebales by search
//   List<Rebale> get _filteredAvailableRebales {
//     if (_rebaleListSearchQuery.isEmpty) return _allAvailableRebales;
//     return _allAvailableRebales.where((r) =>
//     r.rebaleTag.toLowerCase().contains(_rebaleListSearchQuery.toLowerCase()) ||
//         (r.sourceBaleIds ?? '').toLowerCase().contains(_rebaleListSearchQuery.toLowerCase())
//     ).toList();
//   }
//
// // 🔥 Toggle between search and checkbox modes
//   bool _showCheckboxList = false;
//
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
//     _driverNameController.dispose();
//     _driverPhoneController.dispose();
//     _truckPlate1Controller.dispose();
//     _truckPlate2Controller.dispose();
//     _rebaleSearchController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _loadData() async {
//     setState(() => _isLoading = true);
//
//     try {
//       final rebales = await _rebaleRepository.getAvailableRebales();
//       final locations = await _locationRepository.getLocations();
//       final authProvider = context.read<AuthProvider>();
//
//       setState(() {
//         _availableRebales = rebales;
//         _locations = locations;
//         _originLocation = locations.firstWhere(
//               (l) => l.id == authProvider.currentUser?.locationId,
//           orElse: () => locations.first,
//         );
//       });
//     } catch (e) {
//       _showSnackBar('Failed to load data: $e', isError: true);
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }
//
//   Future<void> _searchRebales(String query) async {
//     if (query.length < 2) {
//       setState(() => _searchResults = []);
//       return;
//     }
//
//     setState(() => _isSearching = true);
//
//     try {
//       final selectedIds = _selectedRebales.map((r) => r.id).toSet();
//       final results = _availableRebales.where((rebale) {
//         return !selectedIds.contains(rebale.id) &&
//             rebale.rebaleTag.toLowerCase().contains(query.toLowerCase());
//       }).toList();
//
//       setState(() => _searchResults = results);
//     } finally {
//       setState(() => _isSearching = false);
//     }
//   }
//
//   void _selectRebale(Rebale rebale) {
//     if (_selectedRebales.any((r) => r.id == rebale.id)) {
//       _showSnackBar('Rebale already added', isError: true);
//       return;
//     }
//
//     setState(() {
//       _selectedRebales.add(rebale);
//       _rebaleSearchController.clear();
//       _searchResults = [];
//     });
//
//     _showSnackBar('Rebale added: ${rebale.rebaleTag}');
//   }
//
//   void _removeRebale(Rebale rebale) {
//     setState(() => _selectedRebales.remove(rebale));
//     _showSnackBar('Rebale removed');
//   }
//
//   // Future<void> _createTransport() async {
//   //   if (!_formKey.currentState!.validate()) return;
//   //
//   //   if (_selectedRebales.isEmpty) {
//   //     _showSnackBar('Please select at least one rebale', isError: true);
//   //     return;
//   //   }
//   //
//   //   if (_originLocation == null || _destinationLocation == null) {
//   //     _showSnackBar('Please select origin and destination locations', isError: true);
//   //     return;
//   //   }
//   //
//   //   setState(() => _isSubmitting = true);
//   //
//   //   try {
//   //     final totalMass = _selectedRebales.fold(0.0, (sum, r) => sum + r.totalMass);
//   //     final totalAmount = _selectedRebales.fold(0.0, (sum, r) => sum + r.totalAmount);
//   //
//   //     final transport = Transport(
//   //       id: 0,
//   //       receiptNumber: 'TRN-${DateTime.now().millisecondsSinceEpoch}',
//   //       driverName: _driverNameController.text.trim(),
//   //       driverPhone: _driverPhoneController.text.trim(),
//   //       truckPlate1: _truckPlate1Controller.text.trim().toUpperCase(),
//   //       truckPlate2: _truckPlate2Controller.text.trim().toUpperCase().isEmpty
//   //           ? null
//   //           : _truckPlate2Controller.text.trim().toUpperCase(),
//   //       totalMass: totalMass,
//   //       totalAmount: totalAmount,
//   //       buyerId: context.read<AuthProvider>().currentUser!.id!,
//   //       warehouseId: context.read<AuthProvider>().currentUser?.warehouseId ?? 1,
//   //       originLocationId: _originLocation!.id!,
//   //       destinationLocationId: _destinationLocation!.id!,
//   //       status: 'in_transit',
//   //       transportDate: DateTime.now(),
//   //       arrivalDate: null,
//   //       createdAt: DateTime.now(),
//   //       updatedAt: DateTime.now(),
//   //       deviceId: AppConfig.deviceId,
//   //     );
//   //
//   //     final rebaleIds = _selectedRebales.map((r) => r.id).toList();
//   //     await _transportRepository.createTransport(transport, rebaleIds);
//   //
//   //     context.read<SyncProvider>().markPendingSync();
//   //
//   //     final selectedRebales = List<Rebale>.from(_selectedRebales);
//   //     final origin = _originLocation;
//   //     final destination = _destinationLocation;
//   //     _showReceipt(transport,selectedRebales, origin, destination);
//   //     _resetForm();
//   //
//   //     _showSnackBar('Transport created successfully');
//   //   } catch (e) {
//   //     _showSnackBar('Failed to create transport: $e', isError: true);
//   //   } finally {
//   //     setState(() => _isSubmitting = false);
//   //   }
//   // }
//
//   // lib/screens/operations/transport_screen.dart
// // Updated _createTransport method
//
//   Future<void> _createTransport() async {
//     if (!_formKey.currentState!.validate()) return;
//
//     if (_selectedRebales.isEmpty) {
//       _showSnackBar('Please select at least one rebale', isError: true);
//       return;
//     }
//
//     if (_originLocation == null || _destinationLocation == null) {
//       _showSnackBar('Please select origin and destination locations', isError: true);
//       return;
//     }
//
//     setState(() => _isSubmitting = true);
//
//     try {
//       final authProvider = context.read<AuthProvider>();
//       final user = authProvider.currentUser;
//       final now = DateTime.now();
//
//       // Calculate totals
//       final totalMass = _selectedRebales.fold(0.0, (sum, r) => sum + r.totalMass);
//       final totalAmount = _selectedRebales.fold(0.0, (sum, r) => sum + r.totalAmount);
//
//       // Generate receipt number
//       final receiptNumber = 'TRN-${AppConfig.deviceId}-${now.millisecondsSinceEpoch}';
//
//       // Create transport object
//       final transport = Transport(
//         id: 0,
//         receiptNumber: receiptNumber,
//         rebaleId: null, // We're using junction table, so this can be null
//         driverName: _driverNameController.text.trim(),
//         driverPhone: _driverPhoneController.text.trim(),
//         truckPlate1: _truckPlate1Controller.text.trim().toUpperCase(),
//         truckPlate2: _truckPlate2Controller.text.trim().isEmpty
//             ? null
//             : _truckPlate2Controller.text.trim().toUpperCase(),
//         totalMass: totalMass,
//         totalAmount: totalAmount,
//         buyerId: user?.id ?? 1,
//         warehouseId: user?.warehouseId ?? 1,
//         originLocationId: _originLocation!.id!,
//         destinationLocationId: _destinationLocation!.id!,
//         status: 'in_transit',
//         transportDate: now,
//         arrivalDate: null,
//         createdAt: now,
//         updatedAt: now,
//         deviceId: AppConfig.deviceId,
//       );
//
//       // Get rebale IDs (filter out nulls)
//       final rebaleIds = _selectedRebales
//           .map((r) => r.id)
//           .where((id) => id != null)
//           .cast<int>()
//           .toList();
//
//       if (rebaleIds.isEmpty) {
//         throw Exception('No valid rebale IDs found');
//       }
//
//       // ✅ Call single creation method with rebale IDs
//       final createdTransport = await _transportRepository.createTransport(
//         transport,
//         rebaleIds,
//       );
//
//       if (createdTransport == null) {
//         throw Exception('Failed to create transport');
//       }
//
//       // Mark for sync
//       if (mounted) {
//         context.read<SyncProvider>().markPendingSync();
//       }
//
//       // Store data for receipt before resetting
//       final selectedRebales = List<Rebale>.from(_selectedRebales);
//       final origin = _originLocation;
//       final destination = _destinationLocation;
//
//       // Show receipt
//       _showReceipt(createdTransport, selectedRebales, origin!, destination!);
//
//       // Reset form
//       _resetForm();
//
//       _showSnackBar('Transport ${createdTransport.receiptNumber} created successfully');
//
//     } catch (e) {
//       _showSnackBar('Failed to create transport: $e', isError: true);
//     } finally {
//       setState(() => _isSubmitting = false);
//     }
//   }
//
//   void _resetForm() {
//     _formKey.currentState?.reset();
//     _driverNameController.clear();
//     _driverPhoneController.clear();
//     _truckPlate1Controller.clear();
//     _truckPlate2Controller.clear();
//     setState(() {
//       _selectedRebales = [];
//       _destinationLocation = null;
//     });
//   }
//
//   void _showReceipt(Transport transport,
//   List<Rebale> rebales,
//   Location? origin,
//   Location? destination,) {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (context) => TransportReceiptSheet(
//         transport: transport,
//         rebales: rebales,
//         originLocation: origin!,
//         destinationLocation: destination!,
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
//   double get _totalMass => _selectedRebales.fold(0.0, (sum, r) => sum + r.totalMass);
//   double get _totalAmount => _selectedRebales.fold(0.0, (sum, r) => sum + r.totalAmount);
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final l10n = AppLocalizations.of(context)!;
//
//     return Scaffold(
//       // appBar: AnimatedAppBar(
//       //   title: l10n.transport,
//       // ),
//       body: _isLoading
//           ? const Center(child: LoadingIndicator())
//           : SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Driver Information
//               _buildSectionTitle('Driver Information', Icons.person),
//               const SizedBox(height: 16),
//               _buildDriverForm(theme),
//
//               const SizedBox(height: 24),
//
//               // Vehicle Information
//               _buildSectionTitle('Vehicle Information', Icons.local_shipping),
//               const SizedBox(height: 16),
//               _buildVehicleForm(theme),
//
//               const SizedBox(height: 24),
//
//               // Location Information
//               _buildSectionTitle('Route Information', Icons.location_on),
//               const SizedBox(height: 16),
//               _buildLocationForm(theme),
//
//               const SizedBox(height: 24),
//
//               // Load Rebales
//               _buildSectionTitle('Load Rebales', Icons.inventory),
//               const SizedBox(height: 8),
//               Text(
//                 'Search and add rebales to transport',
//                 style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
//               ),
//               const SizedBox(height: 16),
//               _buildRebaleSearch(theme),
//
//               const SizedBox(height: 16),
//
//               // Selected Rebales
//               if (_selectedRebales.isNotEmpty)
//                 _buildSelectedRebalesList(theme),
//
//               const SizedBox(height: 24),
//
//               // Summary
//               if (_selectedRebales.isNotEmpty)
//                 _buildSummaryCard(theme),
//
//               const SizedBox(height: 24),
//
//               // Submit Button
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: _isSubmitting ? null : _createTransport,
//                   style: ElevatedButton.styleFrom(
//                     padding: const EdgeInsets.symmetric(vertical: 16),
//                     backgroundColor: theme.colorScheme.primary,
//                     foregroundColor: Colors.white,
//                   ),
//                   child: _isSubmitting
//                       ? const LoadingIndicator()
//                       : Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       const Icon(Icons.local_shipping),
//                       const SizedBox(width: 8),
//                       Text(
//                         'Create Transport',
//                         style: const TextStyle(fontSize: 16),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSectionTitle(String title, IconData icon) {
//     return Row(
//       children: [
//         Container(
//           padding: const EdgeInsets.all(8),
//           decoration: BoxDecoration(
//             color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
//             borderRadius: BorderRadius.circular(8),
//           ),
//           child: Icon(icon, color: Theme.of(context).colorScheme.primary),
//         ),
//         const SizedBox(width: 12),
//         Text(
//           title,
//           style: const TextStyle(
//             fontSize: 18,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildDriverForm(ThemeData theme) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: theme.cardColor,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: Colors.grey.shade200),
//       ),
//       child: Column(
//         children: [
//           TextFormField(
//             controller: _driverNameController,
//             decoration: const InputDecoration(
//               labelText: 'Driver Name',
//               hintText: 'John Doe',
//               prefixIcon: Icon(Icons.person_outline),
//             ),
//             validator: (v) => v?.isEmpty == true ? 'Driver name is required' : null,
//           ),
//           const SizedBox(height: 16),
//           TextFormField(
//             controller: _driverPhoneController,
//             decoration: const InputDecoration(
//               labelText: 'Driver Phone',
//               hintText: '+255712345678',
//               prefixIcon: Icon(Icons.phone_outlined),
//             ),
//             keyboardType: TextInputType.phone,
//             validator: Validators.validatePhone,
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildVehicleForm(ThemeData theme) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: theme.cardColor,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: Colors.grey.shade200),
//       ),
//       child: Column(
//         children: [
//           TextFormField(
//             controller: _truckPlate1Controller,
//             decoration: const InputDecoration(
//               labelText: 'Truck Plate Number',
//               hintText: 'T123ABC',
//               prefixIcon: Icon(Icons.directions_car),
//             ),
//             textCapitalization: TextCapitalization.characters,
//             validator: (v) => v?.isEmpty == true ? 'Truck plate is required' : null,
//           ),
//           const SizedBox(height: 16),
//           TextFormField(
//             controller: _truckPlate2Controller,
//             decoration: const InputDecoration(
//               labelText: 'Trailer Plate Number (Optional)',
//               hintText: 'T456XYZ',
//               prefixIcon: Icon(Icons.directions_car),
//             ),
//             textCapitalization: TextCapitalization.characters,
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildLocationForm(ThemeData theme) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: theme.cardColor,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: Colors.grey.shade200),
//       ),
//       child: Column(
//         children: [
//           SearchableDropdown<Location>(
//             hintText: 'Origin Location',
//             onSearch: (query) async {
//               return _locations.where((l) =>
//                   l.name.toLowerCase().contains(query.toLowerCase())
//               ).toList();
//             },
//             onSelected: (location) {
//               setState(() => _originLocation = location);
//             },
//             itemBuilder: (location) => ListTile(
//               leading: const Icon(Icons.location_on, color: Colors.green),
//               title: Text(location.name),
//               subtitle: Text(location.type),
//             ),
//             displayValue: (location) => location.name,
//           ),
//           const SizedBox(height: 16),
//           Icon(Icons.arrow_downward, color: Colors.grey.shade400),
//           const SizedBox(height: 16),
//           SearchableDropdown<Location>(
//             hintText: 'Destination Location',
//             onSearch: (query) async {
//               return _locations.where((l) =>
//                   l.name.toLowerCase().contains(query.toLowerCase())
//               ).toList();
//             },
//             onSelected: (location) {
//               setState(() => _destinationLocation = location);
//             },
//             itemBuilder: (location) => ListTile(
//               leading: Icon(Icons.location_on, color: Colors.red.shade400),
//               title: Text(location.name),
//               subtitle: Text(location.type),
//             ),
//             displayValue: (location) => location.name,
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildRebaleSearch1(ThemeData theme) {
//     return Column(
//       children: [
//         TextField(
//           controller: _rebaleSearchController,
//           decoration: InputDecoration(
//             hintText: 'Search rebale by tag...',
//             prefixIcon: const Icon(Icons.search),
//             suffixIcon: _rebaleSearchController.text.isNotEmpty
//                 ? IconButton(
//               icon: const Icon(Icons.clear),
//               onPressed: () {
//                 _rebaleSearchController.clear();
//                 setState(() => _searchResults = []);
//               },
//             )
//                 : null,
//           ),
//           onChanged: _searchRebales,
//         ),
//
//         if (_isSearching)
//           const Padding(
//             padding: EdgeInsets.all(16),
//             child: LoadingIndicator(),
//           )
//         else if (_searchResults.isNotEmpty)
//           Container(
//             margin: const EdgeInsets.only(top: 8),
//             constraints: const BoxConstraints(maxHeight: 250),
//             decoration: BoxDecoration(
//               color: theme.cardColor,
//               borderRadius: BorderRadius.circular(12),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.1),
//                   blurRadius: 8,
//                 ),
//               ],
//             ),
//             child: ListView.builder(
//               shrinkWrap: true,
//               itemCount: _searchResults.length,
//               itemBuilder: (context, index) {
//                 final rebale = _searchResults[index];
//                 return ListTile(
//                   leading: CircleAvatar(
//                     backgroundColor: theme.colorScheme.primaryContainer,
//                     child: const Icon(Icons.inventory),
//                   ),
//                   title: Text(rebale.rebaleTag),
//                   subtitle: Text(
//                       '${rebale.totalMass.toStringAsFixed(2)} kg • TZS ${rebale.totalAmount.toStringAsFixed(0)}'
//                   ),
//                   trailing: const Icon(Icons.add_circle, color: Colors.green),
//                   onTap: () => _selectRebale(rebale),
//                 );
//               },
//             ),
//           ),
//       ],
//     );
//   }
//
//   // 🔥 Updated _buildRebaleSearch with both modes
//   Widget _buildRebaleSearch(ThemeData theme) {
//     return Column(
//       children: [
//         // Toggle button
//         Row(children: [
//           Expanded(
//             child: SegmentedButton<bool>(
//               segments: const [
//                 ButtonSegment(value: false, label: Text('Search'), icon: Icon(Icons.search)),
//                 ButtonSegment(value: true, label: Text('Browse All'), icon: Icon(Icons.list)),
//               ],
//               selected: {_showCheckboxList},
//               onSelectionChanged: (value) {
//                 setState(() => _showCheckboxList = value.first);
//                 if (_showCheckboxList) _loadAllRebales();
//               },
//             ),
//           ),
//         ]),
//         const SizedBox(height: 12),
//
//         if (!_showCheckboxList) ...[
//           // Search mode
//           TextField(
//             controller: _rebaleSearchController,
//             decoration: InputDecoration(
//               hintText: 'Search rebale by tag...',
//               prefixIcon: const Icon(Icons.search),
//               suffixIcon: _rebaleSearchController.text.isNotEmpty
//                   ? IconButton(icon: const Icon(Icons.clear), onPressed: () {
//                 _rebaleSearchController.clear();
//                 setState(() => _searchResults = []);
//               })
//                   : null,
//             ),
//             onChanged: _searchRebales,
//           ),
//           if (_searchResults.isNotEmpty)
//             Container(
//               margin: const EdgeInsets.only(top: 8),
//               constraints: const BoxConstraints(maxHeight: 250),
//               decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(12),
//                   boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8)]),
//               child: ListView.builder(
//                 shrinkWrap: true,
//                 itemCount: _searchResults.length,
//                 itemBuilder: (context, index) {
//                   final rebale = _searchResults[index];
//                   return ListTile(
//                     leading: CircleAvatar(backgroundColor: theme.colorScheme.primaryContainer,
//                         child: const Icon(Icons.inventory)),
//                     title: Text(rebale.rebaleTag),
//                     subtitle: Text('${rebale.totalMass.toStringAsFixed(2)} kg'),
//                     trailing: const Icon(Icons.add_circle, color: Colors.green),
//                     onTap: () => _selectRebale(rebale),
//                   );
//                 },
//               ),
//             ),
//         ] else ...[
//           // Checkbox list mode
//           TextField(
//             decoration: InputDecoration(
//               hintText: 'Filter rebales...',
//               prefixIcon: const Icon(Icons.filter_list),
//             ),
//             onChanged: (v) => setState(() => _rebaleListSearchQuery = v),
//           ),
//           const SizedBox(height: 8),
//           Container(
//             constraints: const BoxConstraints(maxHeight: 300),
//             child: ListView.builder(
//               shrinkWrap: true,
//               itemCount: _filteredAvailableRebales.length,
//               itemBuilder: (context, index) {
//                 final rebale = _filteredAvailableRebales[index];
//                 final isSelected = _selectedRebales.any((r) => r.id == rebale.id);
//                 final isDisabled = _selectedRebales.any((r) => r.id == rebale.id && r.status != 'stored');
//
//                 return CheckboxListTile(
//                   value: isSelected,
//                   onChanged: isDisabled ? null : (checked) {
//                     if (checked == true) {
//                       _selectRebale(rebale);
//                     } else {
//                       _removeRebale(rebale);
//                     }
//                   },
//                   title: Text(rebale.rebaleTag),
//                   subtitle: Text('${rebale.totalMass.toStringAsFixed(2)} kg • TZS ${rebale.totalAmount.toStringAsFixed(0)}'),
//                   secondary: CircleAvatar(
//                     backgroundColor: theme.colorScheme.primaryContainer,
//                     child: const Icon(Icons.inventory, size: 18),
//                   ),
//                 );
//               },
//             ),
//           ),
//         ],
//       ],
//     );
//   }
//
//
// // 🔥 Professional printing for transport receipt
//   Future<void> _printTransportReceipt(BuildContext context) async {
//     final printingService = PrintingService();
//
//     final headerInfo = [
//       {'label': 'Driver', 'value': _driverNameController.text},
//       {'label': 'Phone', 'value': _driverPhoneController.text},
//       {'label': 'Truck Plate 1', 'value': _truckPlate1Controller.text},
//       if (_truckPlate2Controller.text.isNotEmpty)
//         {'label': 'Truck Plate 2', 'value': _truckPlate2Controller.text},
//       {'label': 'Origin', 'value': _originLocation?.name ?? ''},
//       {'label': 'Destination', 'value': _destinationLocation?.name ?? ''},
//     ];
//
//     final tableHeaders = ['SN', 'Rebale Tag', 'Crop', 'Grade', 'Mass (kg)', 'Price', 'Total'];
//     final tableRows = _selectedRebales.asMap().entries.map((entry) {
//       final r = entry.value;
//       return [
//         (entry.key + 1).toString(),
//         r.rebaleTag,
//         r.crop?.name ?? '',
//         r.grade?.name ?? '',
//         r.totalMass.toStringAsFixed(2),
//         'TZS ${r.price.toStringAsFixed(0)}',
//         'TZS ${r.totalAmount.toStringAsFixed(0)}',
//       ];
//     }).toList();
//
//     final totalMass = _selectedRebales.fold(0.0, (sum, r) => sum + r.totalMass);
//     final totalAmount = _selectedRebales.fold(0.0, (sum, r) => sum + r.totalAmount);
//
//     await printingService.printA4Receipt(
//       title: 'TRANSPORT RECEIPT',
//       receiptNumber: 'TRN-${DateTime.now().millisecondsSinceEpoch}',
//       date: DateTime.now(),
//       headerInfo: headerInfo,
//       tableHeaders: tableHeaders,
//       tableRows: tableRows,
//       totalsLabels: ['Total Rebales', 'Total Mass', 'Grand Total'],
//       totalsValues: [
//         '${_selectedRebales.length}',
//         '${totalMass.toStringAsFixed(2)} kg',
//         'TZS ${totalAmount.toStringAsFixed(0)}',
//       ],
//     );
//   }
//
//   Widget _buildSelectedRebalesList(ThemeData theme) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Text(
//               'Loaded Rebales (${_selectedRebales.length})',
//               style: const TextStyle(fontWeight: FontWeight.bold),
//             ),
//             TextButton(
//               onPressed: () => setState(() => _selectedRebales.clear()),
//               child: const Text('Clear All'),
//             ),
//           ],
//         ),
//         const SizedBox(height: 8),
//         Container(
//           constraints: const BoxConstraints(maxHeight: 300),
//           decoration: BoxDecoration(
//             color: theme.colorScheme.surfaceVariant,
//             borderRadius: BorderRadius.circular(12),
//           ),
//           child: ListView.builder(
//             shrinkWrap: true,
//             itemCount: _selectedRebales.length,
//             itemBuilder: (context, index) {
//               final rebale = _selectedRebales[index];
//               return ListTile(
//                 dense: true,
//                 leading: const Icon(Icons.check_circle, color: Colors.green, size: 20),
//                 title: Text(rebale.rebaleTag),
//                 subtitle: Text(
//                     '${rebale.totalMass.toStringAsFixed(2)} kg • TZS ${rebale.totalAmount.toStringAsFixed(0)}'
//                 ),
//                 trailing: IconButton(
//                   icon: const Icon(Icons.close, size: 20),
//                   onPressed: () => _removeRebale(rebale),
//                 ),
//               );
//             },
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildSummaryCard(ThemeData theme) {
//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             theme.colorScheme.primary.withOpacity(0.1),
//             theme.colorScheme.secondary.withOpacity(0.05),
//           ],
//         ),
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: theme.colorScheme.primary.withOpacity(0.2)),
//       ),
//       child: Column(
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 'Load Summary',
//                 style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
//               ),
//               Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//                 decoration: BoxDecoration(
//                   color: theme.colorScheme.primary,
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Text(
//                   '${_selectedRebales.length} items',
//                   style: const TextStyle(color: Colors.white, fontSize: 12),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceAround,
//             children: [
//               _buildSummaryItem('Total Mass', '${_totalMass.toStringAsFixed(2)} kg'),
//               Container(width: 1, height: 30, color: Colors.grey.shade300),
//               _buildSummaryItem('Total Value', 'TZS ${_totalAmount.toStringAsFixed(0)}'),
//             ],
//           ),
//           const Divider(height: 24),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text('Origin:', style: TextStyle(color: Colors.grey.shade600)),
//               Text(_originLocation?.name ?? '-', style: const TextStyle(fontWeight: FontWeight.w500)),
//             ],
//           ),
//           const SizedBox(height: 4),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text('Destination:', style: TextStyle(color: Colors.grey.shade600)),
//               Text(_destinationLocation?.name ?? '-', style: const TextStyle(fontWeight: FontWeight.w500)),
//             ],
//           ),
//           const SizedBox(height: 4),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text('Driver:', style: TextStyle(color: Colors.grey.shade600)),
//               Text(
//                 _driverNameController.text.isNotEmpty
//                     ? _driverNameController.text
//                     : '-',
//                 style: const TextStyle(fontWeight: FontWeight.w500),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildSummaryItem(String label, String value) {
//     return Column(
//       children: [
//         Text(
//           label,
//           style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
//         ),
//         const SizedBox(height: 4),
//         Text(
//           value,
//           style: const TextStyle(
//             fontSize: 16,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//       ],
//     );
//   }
// }
//
// class TransportReceiptSheet extends StatelessWidget {
//   final Transport transport;
//   final List<Rebale> rebales;
//   final Location originLocation;
//   final Location destinationLocation;
//
//   const TransportReceiptSheet({
//     super.key,
//     required this.transport,
//     required this.rebales,
//     required this.originLocation,
//     required this.destinationLocation,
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
//                     color: Colors.indigo.shade100,
//                     shape: BoxShape.circle,
//                   ),
//                   child: Icon(
//                     Icons.local_shipping,
//                     size: 36,
//                     color: Colors.indigo.shade700,
//                   ),
//                 ),
//                 const SizedBox(height: 12),
//                 const Text(
//                   'Transport Created!',
//                   style: TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 Text(
//                   transport.receiptNumber,
//                   style: TextStyle(color: Colors.grey.shade600),
//                 ),
//               ],
//             ),
//           ),
//
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 20),
//             child: Column(
//               children: [
//                 _buildInfoRow('Driver', transport.driverName),
//                 _buildInfoRow('Phone', transport.driverPhone),
//                 _buildInfoRow('Truck', '${transport.truckPlate1}${transport.truckPlate2 != null ? ' / ${transport.truckPlate2}' : ''}'),
//                 _buildInfoRow('From', originLocation==null?'abc':originLocation.name),
//                 _buildInfoRow('To', destinationLocation==null? 'abc':destinationLocation.name),
//                 _buildInfoRow('Processed by', '${user?.firstName} ${user?.lastName}'),
//               ],
//             ),
//           ),
//
//           const Divider(height: 24),
//
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 20),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   'Loaded Rebales (${rebales.length})',
//                   style: const TextStyle(fontWeight: FontWeight.bold),
//                 ),
//                 Text(
//                   'Status: ${transport.status.toUpperCase()}',
//                   style: TextStyle(
//                     color: Colors.orange.shade700,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//
//           Expanded(
//             child: ListView.builder(
//               padding: const EdgeInsets.symmetric(horizontal: 20),
//               itemCount: rebales.length,
//               itemBuilder: (context, index) {
//                 final rebale = rebales[index];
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
//                     subtitle: Text(
//                         '${rebale.totalMass.toStringAsFixed(2)} kg'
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
//                     const Text('Total Mass:', style: TextStyle(fontSize: 14)),
//                     Text(
//                       '${transport.totalMass.toStringAsFixed(2)} kg',
//                       style: const TextStyle(fontWeight: FontWeight.bold),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 8),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     const Text(
//                       'Total Value:',
//                       style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//                     ),
//                     Text(
//                       'TZS ${transport.totalAmount.toStringAsFixed(0)}',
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
//
//   Widget _buildInfoRow(String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
//           Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
//         ],
//       ),
//     );
//   }
// }
// lib/screens/operations/transport_screen.dart
// Complete enhanced version with all requested features

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ukulima_mobile_v1/config/app_config.dart';
import 'package:ukulima_mobile_v1/core/services/printing_service.dart';
import 'package:ukulima_mobile_v1/core/utils/currency.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../providers/sync_provider.dart';
import '../../models/transport.dart';
import '../../models/rebale.dart';
import '../../models/location.dart';
import '../../repositories/transport_repository.dart';
import '../../repositories/rebale_repository.dart';
import '../../repositories/location_repository.dart';
import '../../widgets/common/animated_app_bar.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/forms/searchable_dropdown.dart';
import '../../config/app_config.dart';
import '../../core/utils/validators.dart';

class TransportScreen extends StatefulWidget {
  const TransportScreen({super.key});

  @override
  State<TransportScreen> createState() => _TransportScreenState();
}

class _TransportScreenState extends State<TransportScreen>
    with SingleTickerProviderStateMixin {
  final TransportRepository _transportRepository = TransportRepository();
  final RebaleRepository _rebaleRepository = RebaleRepository();
  final LocationRepository _locationRepository = LocationRepository();

  late AnimationController _animationController;

  final _formKey = GlobalKey<FormState>();
  final _driverNameController = TextEditingController();
  final _driverPhoneController = TextEditingController();
  final _truckPlate1Controller = TextEditingController();
  final _truckPlate2Controller = TextEditingController();
  final _rebaleSearchController = TextEditingController();

  final Set<int> _usedRebaleIds = {};
  List<Rebale> _selectedRebales = [];
  List<Rebale> _availableRebales = [];
  List<Rebale> _searchResults = [];
  List<Location> _locations = [];
  Location? _originLocation;
  Location? _destinationLocation;

  bool _isLoading = true;
  bool _isSubmitting = false;
  bool _isSearching = false;
  bool _showCheckboxList = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))..forward();
    _loadData();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _driverNameController.dispose();
    _driverPhoneController.dispose();
    _truckPlate1Controller.dispose();
    _truckPlate2Controller.dispose();
    _rebaleSearchController.dispose();
    super.dispose();
  }

  Future<void> _loadData1() async {
    setState(() => _isLoading = true);
    try {
      final rebales = await _rebaleRepository.getAvailableRebales();
      final locations = await _locationRepository.getLocations();
      final authProvider = context.read<AuthProvider>();
      setState(() {
        _availableRebales = rebales;
        _locations = locations;
        _originLocation = locations.firstWhere((l) => l.id == authProvider.currentUser?.locationId, orElse: () => locations.first);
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
      // 🔥 Only get rebales that haven't been transported (status = 'stored')
      final rebales = await _rebaleRepository.getAvailableRebales(); // This filters by status='stored'
      final locations = await _locationRepository.getLocations();
      final authProvider = context.read<AuthProvider>();

      setState(() {
        _availableRebales = rebales.where((r) => !_usedRebaleIds.contains(r.id)).toList();
        _locations = locations;
        _originLocation = locations.firstWhere(
              (l) => l.id == authProvider.currentUser?.locationId,
          orElse: () => locations.first,
        );
      });

      print('📦 Loaded ${_availableRebales.length} available rebales (${_usedRebaleIds.length} already used)');
    } catch (e) {
      _showSnackBar('Failed to load data: $e', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

// Get selectable rebales (not already selected and not already used)
  List<Rebale> get _selectableRebales {
    final selectedIds = _selectedRebales.map((r) => r.id).toSet();
    return _availableRebales
        .where((r) => !selectedIds.contains(r.id) && !_usedRebaleIds.contains(r.id))
        .toList();
  }

  Future<void> _searchRebales(String query) async {
    if (query.length < 2) {
      setState(() => _searchResults = []);
      return;
    }
    setState(() => _isSearching = true);
    try {
      final selectable = _selectableRebales;
      final results = selectable.where((rebale) {
        return rebale.rebaleTag.toLowerCase().contains(query.toLowerCase());
      }).toList();
      setState(() => _searchResults = results);
    } finally {
      setState(() => _isSearching = false);
    }
  }

  void _selectRebale(Rebale rebale) {
    if (_selectedRebales.any((r) => r.id == rebale.id)) {
      _showSnackBar('Rebale already added', isError: true);
      return;
    }
    setState(() {
      _selectedRebales.add(rebale);
      _rebaleSearchController.clear();
      _searchResults = [];
    });
    _showSnackBar('Rebale added: ${rebale.rebaleTag}');
  }

  void _removeRebale(Rebale rebale) {
    setState(() => _selectedRebales.remove(rebale));
    _showSnackBar('Rebale removed');
  }

  // 🔥 Toggle checkbox selection for a rebale
  void _toggleRebaleCheckbox(Rebale rebale, bool? checked) {
    if (checked == true) {
      _selectRebale(rebale);
    } else {
      _removeRebale(rebale);
    }
  }

  Future<void> _createTransport() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedRebales.isEmpty) {
      _showSnackBar('Please select at least one rebale', isError: true);
      return;
    }
    if (_originLocation == null || _destinationLocation == null) {
      _showSnackBar('Please select origin and destination locations', isError: true);
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final authProvider = context.read<AuthProvider>();
      final user = authProvider.currentUser;
      final now = DateTime.now();
      final totalMass = _selectedRebales.fold(0.0, (sum, r) => sum + r.totalMass);
      final totalAmount = _selectedRebales.fold(0.0, (sum, r) => sum + r.totalAmount);
      final receiptNumber = 'TRN-${AppConfig.deviceId}-${now.millisecondsSinceEpoch}';

      final transport = Transport(
        id: 0, receiptNumber: receiptNumber, rebaleId: null,
        driverName: _driverNameController.text.trim(),
        driverPhone: _driverPhoneController.text.trim(),
        truckPlate1: _truckPlate1Controller.text.trim().toUpperCase(),
        truckPlate2: _truckPlate2Controller.text.trim().isEmpty ? null : _truckPlate2Controller.text.trim().toUpperCase(),
        totalMass: totalMass, totalAmount: totalAmount,
        buyerId: user?.id ?? 1, warehouseId: user?.warehouseId ?? 1,
        originLocationId: _originLocation!.id!, destinationLocationId: _destinationLocation!.id!,
        status: 'in_transit', transportDate: now, arrivalDate: null,
        createdAt: now, updatedAt: now, deviceId: AppConfig.deviceId,
      );

      final rebaleIds = _selectedRebales.map((r) => r.id).whereType<int>().toList();
      if (rebaleIds.isEmpty) throw Exception('No valid rebale IDs found');

      final createdTransport = await _transportRepository.createTransport(transport, rebaleIds);
      if (createdTransport == null) throw Exception('Failed to create transport');

      // 🔥 Mark these rebales as used
      _usedRebaleIds.addAll(_selectedRebales.map((r) => r.id!));

      if (mounted) context.read<SyncProvider>().markPendingSync();

      final selectedRebales = List<Rebale>.from(_selectedRebales);
      final origin = _originLocation;
      final destination = _destinationLocation;
      _showReceipt(createdTransport, selectedRebales, origin!, destination!);
      _resetForm();
      await _loadData();
      _showSnackBar('Transport ${createdTransport.receiptNumber} created successfully');

      // 🔥 Refresh available rebales to exclude the used ones
      setState(() {
        _availableRebales = _availableRebales
            .where((r) => !_usedRebaleIds.contains(r.id))
            .toList();
      });
    } catch (e) {
      _showSnackBar('Failed to create transport: $e', isError: true);
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _driverNameController.clear();
    _driverPhoneController.clear();
    _truckPlate1Controller.clear();
    _truckPlate2Controller.clear();
    setState(() { _selectedRebales = []; _destinationLocation = null; });
  }

  void _showReceipt(Transport transport, List<Rebale> rebales, Location origin, Location destination) {
    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (context) => TransportReceiptSheet(
        transport: transport, rebales: rebales,
        originLocation: origin, destinationLocation: destination,
      ),
    );
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message), backgroundColor: isError ? Colors.red : Colors.green,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  double get _totalMass => _selectedRebales.fold(0.0, (sum, r) => sum + r.totalMass);
  double get _totalAmount => _selectedRebales.fold(0.0, (sum, r) => sum + r.totalAmount);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    if (_isLoading) return Scaffold(appBar: AnimatedAppBar(title: l10n.transport), body: const Center(child: LoadingIndicator()));

    return Scaffold(
      // appBar: AnimatedAppBar(title: l10n.transport),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _buildSection('Driver Information', Icons.person, _buildDriverForm(theme)),
          const SizedBox(height: 20),
          _buildSection('Vehicle Information', Icons.local_shipping, _buildVehicleForm(theme)),
          const SizedBox(height: 20),
          _buildSection('Route Information', Icons.location_on, _buildLocationForm(theme)),
          const SizedBox(height: 20),
          _buildSection('Load Rebales', Icons.inventory, _buildRebaleSection(theme)),
          if (_selectedRebales.isNotEmpty) ...[const SizedBox(height: 16), _buildSelectedRebalesList(theme)],
          if (_selectedRebales.isNotEmpty) ...[const SizedBox(height: 24), _buildSummaryCard(theme)],
          const SizedBox(height: 24),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: _isSubmitting ? null : _createTransport,
            style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: theme.colorScheme.primary, foregroundColor: Colors.white),
            child: _isSubmitting ? const LoadingIndicator()
                : Row(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.local_shipping), const SizedBox(width: 8), const Text('Create Transport', style: TextStyle(fontSize: 16))]),
          )),
        ])),
      ),
    );
  }

  Widget _buildSection(String title, IconData icon, Widget child) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: Theme.of(context).colorScheme.primary)),
        const SizedBox(width: 12),
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ]),
      const SizedBox(height: 12),
      child,
    ]);
  }

  Widget _buildDriverForm(ThemeData theme) {
    return Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
      child: Column(children: [
        TextFormField(controller: _driverNameController, decoration: const InputDecoration(labelText: 'Driver Name *', hintText: 'John Doe', prefixIcon: Icon(Icons.person_outline)),
            validator: (v) => v?.isEmpty == true ? 'Driver name is required' : null),
        const SizedBox(height: 16),
        TextFormField(controller: _driverPhoneController, decoration: const InputDecoration(labelText: 'Driver Phone *', hintText: '+255712345678', prefixIcon: Icon(Icons.phone_outlined)),
            keyboardType: TextInputType.phone, validator: Validators.validatePhone),
      ]),
    );
  }

  Widget _buildVehicleForm(ThemeData theme) {
    return Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
      child: Column(children: [
        TextFormField(controller: _truckPlate1Controller, decoration: const InputDecoration(labelText: 'Truck Plate *', hintText: 'T123ABC', prefixIcon: Icon(Icons.directions_car)),
            textCapitalization: TextCapitalization.characters, validator: (v) => v?.isEmpty == true ? 'Truck plate is required' : null),
        const SizedBox(height: 16),
        TextFormField(controller: _truckPlate2Controller, decoration: const InputDecoration(labelText: 'Trailer Plate (Optional)', hintText: 'T456XYZ', prefixIcon: Icon(Icons.directions_car)),
            textCapitalization: TextCapitalization.characters),
      ]),
    );
  }

  Widget _buildLocationForm(ThemeData theme) {
    return Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
      child: Column(children: [
        SearchableDropdown<Location>(hintText: 'Origin Location *', displayValue: (l) => '${l.name} (${l.type})', showInitialResults: true, initialResults: _locations,
          onSearch: (query) async => _locations.where((l) => l.name.toLowerCase().contains(query.toLowerCase())).toList(),
          onSelected: (l) => setState(() => _originLocation = l),
          itemBuilder: (l) => ListTile(leading: const Icon(Icons.location_on, color: Colors.green), title: Text(l.name), subtitle: Text(l.type)),
        ),
        const SizedBox(height: 16),
        Icon(Icons.arrow_downward, color: Colors.grey.shade400),
        const SizedBox(height: 16),
        SearchableDropdown<Location>(hintText: 'Destination Location *', displayValue: (l) => '${l.name} (${l.type})', showInitialResults: true, initialResults: _locations,
          onSearch: (query) async => _locations.where((l) => l.name.toLowerCase().contains(query.toLowerCase())).toList(),
          onSelected: (l) => setState(() => _destinationLocation = l),
          itemBuilder: (l) => ListTile(leading: Icon(Icons.location_on, color: Colors.red.shade400), title: Text(l.name), subtitle: Text(l.type)),
        ),
      ]),
    );
  }

  Widget _buildRebaleSection(ThemeData theme) {
    final selectableRebales = _selectableRebales;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      // Toggle between search and checkbox list
      Row(children: [
        Expanded(child: Text(_showCheckboxList ? 'Select from list ${selectableRebales.length} available' : 'Search rebale by tag', style: const TextStyle(fontWeight: FontWeight.w500))),
        TextButton.icon(onPressed: () => setState(() => _showCheckboxList = !_showCheckboxList),
            icon: Icon(_showCheckboxList ? Icons.search : Icons.list), label: Text(_showCheckboxList ? 'Search' : 'Browse List')),
      ]),
      const SizedBox(height: 8),
      if (!_showCheckboxList) ...[
        TextField(
          controller: _rebaleSearchController,
          decoration: InputDecoration(hintText: 'Search rebale by tag...', prefixIcon: const Icon(Icons.search),
              suffixIcon: _rebaleSearchController.text.isNotEmpty ? IconButton(icon: const Icon(Icons.clear), onPressed: () { _rebaleSearchController.clear(); setState(() => _searchResults = []); }) : null),
          onChanged: _searchRebales,
        ),
        if (_isSearching) const Padding(padding: EdgeInsets.all(16), child: LoadingIndicator())
        else if (_searchResults.isNotEmpty)
          Container(margin: const EdgeInsets.only(top: 8), constraints: const BoxConstraints(maxHeight: 250),
            decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8)]),
            child: ListView.builder(shrinkWrap: true, itemCount: _searchResults.length, itemBuilder: (context, index) {
              final rebale = _searchResults[index];
              return ListTile(
                leading: CircleAvatar(backgroundColor: theme.colorScheme.primaryContainer, child: const Icon(Icons.inventory)),
                title: Text(rebale.rebaleTag), subtitle: Text('${rebale.totalMass.toStringAsFixed(2)} kg • TZS ${rebale.totalAmount.toStringAsFixed(0)}'),
                trailing: const Icon(Icons.add_circle, color: Colors.green), onTap: () => _selectRebale(rebale),
              );
            }),
          ),
      ] else ...[
        if (selectableRebales.isEmpty)
          Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
              child: const Center(child: Text('No available rebales for transport'))),
        Container(
          constraints: const BoxConstraints(maxHeight: 300),
          decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
          child: ListView.builder(shrinkWrap: true, itemCount: selectableRebales.length, itemBuilder: (context, index) {
            final rebale = selectableRebales[index];
            final isSelected = _selectedRebales.any((r) => r.id == rebale.id);
            return CheckboxListTile(
              value: isSelected, dense: true,
              title: Text(rebale.rebaleTag, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
              subtitle: Text('${rebale.totalMass.toStringAsFixed(2)} kg • TZS ${rebale.totalAmount.toStringAsFixed(0)}', style: const TextStyle(fontSize: 12)),
              onChanged: (checked) => _toggleRebaleCheckbox(rebale, checked),
            );
          }),
        ),
      ],
    ]);
  }

  Widget _buildSelectedRebalesList(ThemeData theme) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('Loaded Rebales (${_selectedRebales.length})', style: const TextStyle(fontWeight: FontWeight.bold)),
        TextButton(onPressed: () => setState(() => _selectedRebales.clear()), child: const Text('Clear All')),
      ]),
      const SizedBox(height: 8),
      Container(
        constraints: const BoxConstraints(maxHeight: 300),
        decoration: BoxDecoration(color: theme.colorScheme.surfaceVariant, borderRadius: BorderRadius.circular(12)),
        child: ListView.builder(shrinkWrap: true, itemCount: _selectedRebales.length, itemBuilder: (context, index) {
          final rebale = _selectedRebales[index];
          return ListTile(dense: true, leading: const Icon(Icons.check_circle, color: Colors.green, size: 20),
              title: Text(rebale.rebaleTag), subtitle: Text('${rebale.totalMass.toStringAsFixed(2)} kg • TZS ${rebale.totalAmount.toStringAsFixed(0)}'),
              trailing: IconButton(icon: const Icon(Icons.close, size: 20), onPressed: () => _removeRebale(rebale)));
        }),
      ),
    ]);
  }

  Widget _buildSummaryCard(ThemeData theme) {
    return Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(
        gradient: LinearGradient(colors: [theme.colorScheme.primary.withOpacity(0.1), theme.colorScheme.secondary.withOpacity(0.05)]),
        borderRadius: BorderRadius.circular(16), border: Border.all(color: theme.colorScheme.primary.withOpacity(0.2))),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Load Summary', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), decoration: BoxDecoration(color: theme.colorScheme.primary, borderRadius: BorderRadius.circular(20)),
              child: Text('${_selectedRebales.length} items', style: const TextStyle(color: Colors.white, fontSize: 12))),
        ]),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          _buildSummaryItem('Total Mass', '${_totalMass.toStringAsFixed(2)} kg'),
          Container(width: 1, height: 30, color: Colors.grey.shade300),
          _buildSummaryItem('Total Value', 'TZS ${_totalAmount.toStringAsFixed(0)}'),
        ]),
        const Divider(height: 24),
        _buildSummaryRow('Origin:', _originLocation?.name ?? '-'),
        _buildSummaryRow('Destination:', _destinationLocation?.name ?? '-'),
        _buildSummaryRow('Driver:', _driverNameController.text.isNotEmpty ? _driverNameController.text : '-'),
      ]),
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Column(children: [Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)), const SizedBox(height: 4), Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))]);
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: TextStyle(color: Colors.grey.shade600)), Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
    ]);
  }
}

// 🔥 ENHANCED TRANSPORT RECEIPT WITH PRINT
class TransportReceiptSheet extends StatelessWidget {
  final Transport transport;
  final List<Rebale> rebales;
  final Location originLocation;
  final Location destinationLocation;

  const TransportReceiptSheet({super.key, required this.transport, required this.rebales, required this.originLocation, required this.destinationLocation});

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
    final headerInfo = [
      {'label':'Driver', 'value': transport.driverName},
      {'label':'Phone', 'value': transport.driverPhone},
      {'label':'Truck Plate 1', 'value': transport.truckPlate1},
      {'label':'Truck Plate 2', 'value': transport.truckPlate2 ?? 'N/A'},
      {'label':'From', 'value': originLocation.name},
      {'label':'To', 'value': destinationLocation.name},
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
    headerInfo.add({'label':'Date', 'value': '${transport.transportDate.day}/${transport.transportDate.month}/${transport.transportDate.year}'});


    final tableHeaders = ['SN', 'Rebale Tag', 'Crop', 'Grade', 'Mass (kg)', 'Price', 'Total'];
    final tableRows = <List<String>>[];
    for (var i = 0; i < rebales.length; i++) {
      final r = rebales[i];
      tableRows.add(['${i + 1}', r.rebaleTag,'N/A', 'N/A', r.totalMass.toStringAsFixed(2),  '${r.price}', 'TZS ${r.totalAmount.toStringAsFixed(0)}']);
    }
    final quantityColumnTotal = transport.totalMass.toStringAsFixed(0);
    final totalColumnTotal = formatTsh(transport.totalAmount);
    final totalsLabels = ['Total Rebales: ${rebales.length}', 'Total Mass: ${transport.totalMass.toStringAsFixed(2)} kg'];
    final totalsValues = ['', 'TZS ${transport.totalAmount.toStringAsFixed(0)}'];

    await printingService.printA4Receipt(
      title: 'TRANSPORT RECEIPT', receiptNumber: transport.receiptNumber, date: transport.transportDate,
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
        Container(margin: const EdgeInsets.only(top: 12), width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
        Padding(padding: const EdgeInsets.all(20), child: Column(children: [
          Container(width: 60, height: 60, decoration: BoxDecoration(color: Colors.indigo.shade100, shape: BoxShape.circle),
              child: Icon(Icons.local_shipping, size: 36, color: Colors.indigo.shade700)),
          const SizedBox(height: 12),
          const Text('Transport Created!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Text(transport.receiptNumber, style: TextStyle(color: Colors.grey.shade600)),
        ])),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Column(children: [
          _buildInfoRow('Driver', transport.driverName),
          _buildInfoRow('Phone', transport.driverPhone),
          _buildInfoRow('Truck', '${transport.truckPlate1}${transport.truckPlate2 != null ? ' / ${transport.truckPlate2}' : ''}'),
          _buildInfoRow('From', originLocation.name),
          _buildInfoRow('To', destinationLocation.name),
        ])),
        const Divider(height: 24),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Loaded Rebales (${rebales.length})', style: const TextStyle(fontWeight: FontWeight.bold)),
          Text('Status: ${transport.status.toUpperCase()}', style: TextStyle(color: Colors.orange.shade700, fontWeight: FontWeight.w500)),
        ])),
        Expanded(child: ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 20), itemCount: rebales.length, itemBuilder: (context, index) {
          final rebale = rebales[index];
          return Card(margin: const EdgeInsets.only(bottom: 8), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(leading: CircleAvatar(backgroundColor: theme.colorScheme.primaryContainer, child: Text('${index + 1}')),
                  title: Text(rebale.rebaleTag), subtitle: Text('${rebale.totalMass.toStringAsFixed(2)} kg'),
                  trailing: Text('TZS ${rebale.totalAmount.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold))));
        })),
        Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: theme.cardColor, border: Border(top: BorderSide(color: Colors.grey.shade200))),
            child: Column(children: [
              _buildSummaryRow(context,'Total Mass:', '${transport.totalMass.toStringAsFixed(2)} kg'),
              const SizedBox(height: 8),
              _buildSummaryRow(context,'Total Value:', 'TZS ${transport.totalAmount.toStringAsFixed(0)}', highlight: true),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: OutlinedButton.icon(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close), label: const Text('Close'))),
                const SizedBox(width: 12),
                Expanded(child: ElevatedButton.icon(onPressed: () => _printA4Receipt(context), icon: const Icon(Icons.print), label: const Text('Print'))),
              ]),
            ])),
      ]),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
      Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
    ]));
  }

  Widget _buildSummaryRow(BuildContext context,String label, String value, {bool highlight = false}) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: TextStyle(fontSize: highlight ? 16 : 14, fontWeight: highlight ? FontWeight.bold : FontWeight.normal)),
      Text(value, style: TextStyle(fontSize: highlight ? 20 : 14, fontWeight: FontWeight.bold, color: highlight ? Theme.of(context).colorScheme.primary : null)),
    ]);
  }
}