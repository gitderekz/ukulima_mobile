// lib/screens/operations/buying_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ukulima_mobile_v1/config/app_config.dart';
import 'package:ukulima_mobile_v1/models/bale.dart';
import 'package:ukulima_mobile_v1/models/purchase.dart';
import 'package:ukulima_mobile_v1/models/user.dart';
import 'package:ukulima_mobile_v1/repositories/crop_repository.dart';
import 'package:ukulima_mobile_v1/repositories/grade_repository.dart';
import 'package:ukulima_mobile_v1/repositories/price_repository.dart';
import '../../providers/auth_provider.dart';
import '../../providers/sync_provider.dart';
import '../../repositories/purchase_repository.dart';
import '../../models/farmer.dart';
// import '../../models/crop.dart';
// import '../../models/grade.dart';
import '../../models/bale.dart';
import '../../widgets/common/animated_app_bar.dart';
import '../../widgets/forms/searchable_dropdown.dart';
import '../../repositories/farmer_repository.dart';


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

  Farmer? _selectedFarmer;
  final List<BaleFormData> _accumulatedBales = [];
  final _formKey = GlobalKey<FormState>();

  // Form controllers
  final _baleTagController = TextEditingController();
  final _massController = TextEditingController();

  Crop? _selectedCrop;
  Grade? _selectedGrade;
  double? _currentPrice;

  bool _isLoading = false;
  double _totalAmount = 0;
  double _totalMass = 0;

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

    _massController.addListener(() {
      setState(() {}); // triggers recalculation UI
    });
  }

  double get _calculatedAmount {
    final mass = double.tryParse(_massController.text);
    if (mass == null || _currentPrice == null) return 0;
    return mass * _currentPrice!;
  }

  @override
  void dispose() {
    _animationController.dispose();
    _baleTagController.dispose();
    _massController.dispose();
    super.dispose();
  }

// Update the _searchFarmer method in BuyingScreen
  Future<List<Farmer>> _searchFarmer(String query) async {
    if (query.length < 2) return [];

    try {
      final authProvider = context.read<AuthProvider>();
      final locationId = authProvider.currentUser?.locationId;
      print('locationId: ${locationId}');

      return await _farmerRepository.searchFarmers(query, locationId: locationId);
    } catch (e) {
      _showSnackBar('Search failed: $e', isError: true);
      return [];
    }
  }

  Future<void> _addBale() async {
    if (!_formKey.currentState!.validate()) return;
    if (_currentPrice == null) {
      _showSnackBar('Price not set for selected crop & grade', isError: true);
      return;
    }
    setState(() {
      _accumulatedBales.add(BaleFormData(
        baleTag: _baleTagController.text,
        mass: double.parse(_massController.text),
        cropId: _selectedCrop!.id,
        gradeId: _selectedGrade!.id,
        price: _currentPrice!,
      ));

      _calculateTotals();
      _clearForm();
    });
  }

  void _calculateTotals() {
    _totalMass = _accumulatedBales.fold(0, (sum, b) => sum + b.mass);
    _totalAmount = _accumulatedBales.fold(0, (sum, b) => sum + b.totalAmount);
  }

  void _clearForm() {
    _baleTagController.clear();
    _massController.clear();
    _selectedCrop = null;
    _selectedGrade = null;
    _currentPrice = null;
  }

  // Future<void> _completePurchase() async {
  //   if (_selectedFarmer == null || _accumulatedBales.isEmpty) {
  //     _showSnackBar('Please select a farmer and add at least one bale');
  //     return;
  //   }
  //
  //   setState(() => _isLoading = true);
  //
  //   try {
  //     final purchase = Purchase(
  //       farmerId: _selectedFarmer!.id,
  //       totalMass: _totalMass,
  //       totalAmount: _totalAmount,
  //       bales: _accumulatedBales,
  //       purchaseDate: DateTime.now(),
  //     );
  //
  //     await _purchaseRepository.createPurchase(purchase);
  //
  //     // Trigger sync
  //     if (mounted) {
  //       context.read<SyncProvider>().markPendingSync();
  //     }
  //
  //     _showReceipt(purchase);
  //
  //     setState(() {
  //       _selectedFarmer = null;
  //       _accumulatedBales.clear();
  //       _totalAmount = 0;
  //       _totalMass = 0;
  //     });
  //   } catch (e) {
  //     _showSnackBar('Error: ${e.toString()}', isError: true);
  //   } finally {
  //     setState(() => _isLoading = false);
  //   }
  // }
  // Update the _completePurchase method in BuyingScreen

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

      // Convert BaleFormData to Bale objects
      final bales = _accumulatedBales.map((baleForm) => Bale(
        id: 0,
        baleTag: baleForm.baleTag,
        purchaseId: 0, // Will be set after purchase creation
        cropId: baleForm.cropId,
        gradeId: baleForm.gradeId,
        mass: baleForm.mass,
        price: baleForm.price,
        totalAmount: baleForm.totalAmount,
        warehouseId: user?.warehouseId ?? 1,
        status: 'purchased',
        createdAt: now,
        updatedAt: now,
        deviceId: AppConfig.deviceId,
      )).toList();

      final purchase = Purchase(
        id: 0,
        receiptNumber: 'PUR-${now.millisecondsSinceEpoch}',
        farmerId: _selectedFarmer!.id,
        buyerId: user?.id ?? 1,
        clerkId: user?.id ?? 1,
        warehouseId: user?.warehouseId ?? 1,
        totalMass: _totalMass,
        totalAmount: _totalAmount,
        loanDeducted: 0,
        amountPaid: _totalAmount,
        purchaseDate: now,
        createdAt: now,
        updatedAt: now,
        deviceId: AppConfig.deviceId,
        bales: bales,
        farmer: _selectedFarmer,
      );

      await _purchaseRepository.createPurchase(purchase, bales);

      // Trigger sync
      if (mounted) {
        context.read<SyncProvider>().markPendingSync();
      }

      _showReceipt(purchase);

      setState(() {
        _selectedFarmer = null;
        _accumulatedBales.clear();
        _totalAmount = 0;
        _totalMass = 0;
      });

      _clearForm();
    } catch (e) {
      _showSnackBar('Error: ${e.toString()}', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showReceipt(Purchase purchase) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ReceiptBottomSheet(purchase: purchase),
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
    final authProvider = context.watch<AuthProvider>();

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Scaffold(
        appBar: AnimatedAppBar(
          title: 'Buying Form',
          actions: [
            IconButton(
              icon: const Icon(Icons.receipt_outlined),
              onPressed: () => Navigator.pushNamed(context, '/receipts'),
            ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: Column(
            children: [
              // Buyer Info Card
              _buildBuyerInfoCard(authProvider.currentUser),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Farmer Selection
                      _buildFarmerSection(),
                      const SizedBox(height: 24),

                      // Bale Entry Form
                      _buildBaleEntryForm(theme),
                      const SizedBox(height: 24),

                      // Accumulated Bales List
                      if (_accumulatedBales.isNotEmpty)
                        _buildAccumulatedBalesList(theme),
                    ],
                  ),
                ),
              ),

              // Bottom Action Bar
              _buildBottomBar(theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBuyerInfoCard(User? user) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary.withOpacity(0.1),
            Theme.of(context).colorScheme.secondary.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: Theme.of(context).colorScheme.primary,
            child: Text(
              user?.firstName[0] ?? 'U',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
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
                  '${user?.firstName} ${user?.lastName}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  user?.code ?? '',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              user?.role ?? '',
              style: const TextStyle(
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

  Widget _buildFarmerSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Farmer',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 12),
        SearchableDropdown<Farmer>(
          hintText: 'Search farmer by name or code',
          onSearch: _searchFarmer,
          onSelected: (farmer) {
            setState(() => _selectedFarmer = farmer);
          },
          itemBuilder: (farmer) => ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Text(farmer.firstName[0]),
            ),
            title: Text('${farmer.firstName} ${farmer.lastName}'),
            subtitle: Text('${farmer.code} • Debt: TZS ${farmer.totalDebt}'),
          ),
        ),
        if (_selectedFarmer != null) ...[
          const SizedBox(height: 12),
          _buildSelectedFarmerCard(),
        ],
      ],
    );
  }

  Widget _buildSelectedFarmerCard() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.check_circle,
            color: Theme.of(context).colorScheme.primary,
          ),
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
                  'Total Debt: TZS ${_selectedFarmer!.totalDebt}',
                  style: TextStyle(
                    color: _selectedFarmer!.totalDebt > 0
                        ? Colors.orange.shade700
                        : Colors.green.shade700,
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

  Widget _buildBaleEntryForm(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bale Details',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              TextFormField(
                controller: _baleTagController,
                decoration: const InputDecoration(
                  labelText: 'Bale Tag',
                  hintText: 'BL-2026-0001',
                  prefixIcon: Icon(Icons.qr_code_scanner),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Bale tag is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: SearchableDropdown<Crop>(
                      hintText: 'Select Crop',
                      displayValue: (crop) => crop.name, // 🔥 THIS FIXES IT
                      onSearch: (query) async {
                        // Search crops
                        return await _cropRepository.searchCrops(query);
                      },
                      onSelected: (crop) {
                        setState(() {
                          _selectedCrop = crop;
                          _selectedGrade = null;   // 🔥 reset
                          _currentPrice = null;    // 🔥 reset
                        });
                      },
                      itemBuilder: (crop) => ListTile(
                        title: Text(crop.name),
                        subtitle: Text(crop.code),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SearchableDropdown<Grade>(
                      hintText: 'Select Grade',
                      displayValue: (grade) => grade.name, // 🔥 ADD THIS
                      onSearch: (query) async {
                        // Search grades
                        if (_selectedCrop == null) return [];
                        return await _gradeRepository.searchGrades(
                          query,
                          cropId: _selectedCrop!.id,
                        );
                      },
                      onSelected: (grade) async {
                        setState(() => _selectedGrade = grade);

                        if (_selectedCrop != null) {
                          final price = await _priceRepository.getCurrentPrice(
                            _selectedCrop!.id,
                            grade.id,
                          );

                          setState(() => _currentPrice = price);
                        }
                      },
                      itemBuilder: (grade) => ListTile(
                        title: Text(grade.name),
                        subtitle: Text(grade.code),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _massController,
                      decoration: const InputDecoration(
                        labelText: 'Mass (kg)',
                        hintText: '50.00',
                        prefixIcon: Icon(Icons.scale),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Mass is required';
                        }
                        final mass = double.tryParse(value);
                        if (mass == null || mass <= 0) {
                          return 'Invalid mass';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Price',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          Text(
                            _currentPrice != null && _massController.text.isNotEmpty
                                ? 'Total: TZS ${_calculatedAmount.toStringAsFixed(0)}'
                                : 'Total: -',
                            // _currentPrice != null
                            //     ? 'TZS ${_currentPrice}/kg'
                            //     : 'Not set',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _addBale,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Bale'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAccumulatedBalesList(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Accumulated Bales (${_accumulatedBales.length})',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
            TextButton.icon(
              onPressed: () {
                setState(() => _accumulatedBales.clear());
                _calculateTotals();
              },
              icon: const Icon(Icons.delete_outline, size: 18),
              label: const Text('Clear All'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _accumulatedBales.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final bale = _accumulatedBales[index];
            return Dismissible(
              key: Key(bale.baleTag),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.delete, color: Colors.white),
              ),
              onDismissed: (_) {
                setState(() {
                  _accumulatedBales.removeAt(index);
                  _calculateTotals();
                });
              },
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.inventory_2_outlined,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bale.baleTag,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '${bale.mass} kg • TZS ${bale.totalAmount}',
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'TZS ${bale.totalAmount}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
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
      ],
    );
  }

  Widget _buildBottomBar(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Mass',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    Text(
                      '${_totalMass.toStringAsFixed(2)} kg',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Total Amount',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    Text(
                      'TZS ${_totalAmount.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _completePurchase,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: Colors.white,
                ),
                child: _isLoading
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Text(
                  'Complete Purchase',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Add conversion method to BaleFormData class

class BaleFormData {
  final String baleTag;
  final double mass;
  final int cropId;
  final int gradeId;
  final double price;

  BaleFormData({
    required this.baleTag,
    required this.mass,
    required this.cropId,
    required this.gradeId,
    required this.price,
  });

  double get totalAmount => mass * price;

  // Convert to Bale model
  Bale toBale({
    required int purchaseId,
    required int warehouseId,
    required String deviceId,
  }) {
    final now = DateTime.now();
    return Bale(
      id: 0,
      baleTag: baleTag,
      purchaseId: purchaseId,
      cropId: cropId,
      gradeId: gradeId,
      mass: mass,
      price: price,
      totalAmount: totalAmount,
      warehouseId: warehouseId,
      status: 'purchased',
      createdAt: now,
      updatedAt: now,
      deviceId: deviceId,
    );
  }
}

// Add this class at the end of lib/screens/operations/buying_screen.dart

class ReceiptBottomSheet extends StatelessWidget {
  final Purchase purchase;

  const ReceiptBottomSheet({super.key, required this.purchase});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle,
                    size: 40,
                    color: Colors.green.shade700,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Purchase Completed!',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  purchase.receiptNumber,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                _buildInfoRow('Farmer', purchase.farmer?.fullName ?? 'N/A'),
                _buildInfoRow('Date', _formatDate(purchase.purchaseDate)),
                _buildInfoRow('Total Mass', '${purchase.totalMass.toStringAsFixed(2)} kg'),
              ],
            ),
          ),

          const Divider(height: 24),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: purchase.bales?.length ?? 0,
              itemBuilder: (context, index) {
                final bale = purchase.bales![index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: theme.colorScheme.primaryContainer,
                      child: Text('${index + 1}'),
                    ),
                    title: Text(bale.baleTag),
                    subtitle: Text(
                        '${bale.mass.toStringAsFixed(2)} kg @ TZS ${bale.price}/kg'
                    ),
                    trailing: Text(
                      'TZS ${bale.totalAmount.toStringAsFixed(0)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                );
              },
            ),
          ),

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
                    const Text('Total Amount:', style: TextStyle(fontSize: 16)),
                    Text(
                      'TZS ${purchase.totalAmount.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                if (purchase.loanDeducted > 0) ...[
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Loan Deducted:', style: TextStyle(color: Colors.grey.shade600)),
                      Text('TZS ${purchase.loanDeducted.toStringAsFixed(0)}'),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Amount Paid:', style: TextStyle(fontWeight: FontWeight.w500)),
                      Text(
                        'TZS ${purchase.amountPaid.toStringAsFixed(0)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                Row(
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
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.print),
                        label: const Text('Print'),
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

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}