// // import 'package:flutter/material.dart';
// //
// // class BuyingScreen extends StatelessWidget {
// //   const BuyingScreen({super.key});
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(
// //         title: Text('Buying'),
// //       ),
// //       body: Center(
// //         child: Column(
// //           mainAxisAlignment: MainAxisAlignment.center,
// //           children: [
// //             Icon(Icons.shopping_cart, size: 64, color: Colors.blue),
// //             SizedBox(height: 16),
// //             Text('Buying Screen', style: Theme.of(context).textTheme.headlineSmall),
// //             SizedBox(height: 8),
// //             Text('Complete buying implementation coming soon'),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/error_logger.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/loading_overlay.dart';

class BuyingScreen extends StatefulWidget {
  @override
  _BuyingScreenState createState() => _BuyingScreenState();
}

class _BuyingScreenState extends State<BuyingScreen> {
  final _uuid = Uuid();
  final _searchController = TextEditingController();
  final _baleTagController = TextEditingController();
  final _massController = TextEditingController();

  List<Map<String, dynamic>> searchResults = [];
  Map<String, dynamic>? selectedFarmer;
  List<Map<String, dynamic>> crops = [];
  List<Map<String, dynamic>> grades = [];
  List<Map<String, dynamic>> bales = [];

  String? selectedCropId;
  String? selectedGradeId;
  double currentPrice = 0;
  int balesCount = 0;

  Map<String, dynamic>? currentUser;
  Map<String, dynamic>? warehouse;
  double deductionPercentage = 30;

  bool isLoading = false;
  bool isSearching = false;

  @override
  void initState() {
    super.initState();
    print('KUVUTA WAKULIMA');
    _loadInitialData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _baleTagController.dispose();
    _massController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    print('KUVUTA WAKULIMA2');
    setState(() => isLoading = true);
    print('KUVUTA WAKULIMA3');

    try {
      final db = await DatabaseHelper.instance.database;
      print('KUVUTA WAKULIMA4');
      final storageService = context.read<StorageService>();
      // final storageService = StorageService.instance;
      print('KUVUTA WAKULIMA5');

      final user = await storageService.getUser();
      print('user: ${user}');

      final cropsData = await db.query('crops');
      final gradesData = await db.query('grades');

      // Get user's warehouse
      final warehouseData = await db.query(
        'warehouses',
        where: 'id = ?',
        whereArgs: [user!['warehouseId']],
      );

      // Get settings
      final settingsData = await db.query('settings', limit: 1);
      final settings = settingsData.isNotEmpty ? settingsData.first : null;

      setState(() {
        print('KUVUTA WAKULIMA14');
        currentUser = user;
        crops = cropsData;
        grades = gradesData;
        warehouse = warehouseData.isNotEmpty ? warehouseData.first : null;
        deductionPercentage = 70;//settings?['deductionPercentage'] ?? 30;
        isLoading = false;
      });
    } catch (e, stack) {
      ErrorLogger.logError('Error loading buying data: $e', stack);
      setState(() => isLoading = false);
    }
  }

  Future<void> _searchFarmerZamani(String query) async {
    print('query: ${query}');
    print('locationId: ${currentUser}');
    print('locationId: ${currentUser!['locationId']}');
    if (query.isEmpty) {
      setState(() => searchResults = []);
      return;
    }

    setState(() => isSearching = true);

    try {
      final db = await DatabaseHelper.instance.database;

      // Location-based filtering
      final locationId = currentUser!['locationId'];
      print('locationId: ${locationId}');
      final allLocationIds = await _getAllChildLocationIds(locationId);
      final placeholders = allLocationIds.map((_) => '?').join(',');

      final results = await db.rawQuery('''
        SELECT * FROM farmers
        WHERE (firstName LIKE ? OR lastName LIKE ? OR code LIKE ?)
        AND locationId IN ($placeholders)
        LIMIT 20
      ''', ['%$query%', '%$query%', '%$query%', ...allLocationIds]);

      setState(() {
        searchResults = results;
        isSearching = false;
      });
    } catch (e, stack) {
      ErrorLogger.logError('Error searching farmers: $e', stack);
      setState(() => isSearching = false);
    }
  }
  Future<void> _searchFarmer(String query) async {
    if (currentUser == null) {
      print('User not loaded yet');
      return;
    }

    if (query.isEmpty) {
      setState(() => searchResults = []);
      return;
    }

    setState(() => isSearching = true);

    try {
      final db = await DatabaseHelper.instance.database;

      final locationId = currentUser!['locationId'];

      final allLocationIds = await _getAllChildLocationIds(locationId);
      final placeholders = allLocationIds.map((_) => '?').join(',');

      final results = await db.rawQuery('''
      SELECT * FROM farmers
      WHERE (firstName LIKE ? OR lastName LIKE ? OR code LIKE ?)
      AND locationId IN ($placeholders)
      LIMIT 20
    ''', ['%$query%', '%$query%', '%$query%', ...allLocationIds]);

      setState(() {
        searchResults = results;
        isSearching = false;
      });
    } catch (e, stack) {
      ErrorLogger.logError('Error searching farmers: $e', stack);
      setState(() => isSearching = false);
    }
  }

  Future<List<String>> _getAllChildLocationIds(String locationId) async {
    print('locationId: ${locationId}');
    final db = await DatabaseHelper.instance.database;
    final result = [locationId];

    final children = await db.query(
      'locations',
      where: 'parentId = ?',
      whereArgs: [locationId],
    );

    for (final child in children) {
      result.addAll(await _getAllChildLocationIds(child['id'] as String));
    }

    return result;
  }

  void _selectFarmer(Map<String, dynamic> farmer) {
    setState(() {
      selectedFarmer = farmer;
      searchResults = [];
      _searchController.clear();
    });
  }

  Future<void> _updatePrice() async {
    if (selectedCropId == null || selectedGradeId == null) {
      setState(() => currentPrice = 0);
      return;
    }

    try {
      final db = await DatabaseHelper.instance.database;
      final priceData = await db.query(
        'prices',
        where: 'cropId = ? AND gradeId = ?',
        whereArgs: [selectedCropId, selectedGradeId],
        orderBy: 'effectiveDate DESC',
        limit: 1,
      );

      if (priceData.isNotEmpty) {
        setState(() => currentPrice = priceData.first['price'] as double);
      }
    } catch (e, stack) {
      ErrorLogger.logError('Error updating price: $e', stack);
    }
  }

  void _addBale() {
    final mass = double.tryParse(_massController.text);

    if (_baleTagController.text.isEmpty || mass == null || mass <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter valid bale tag and mass')),
      );
      return;
    }

    if (selectedCropId == null || selectedGradeId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select crop and grade')),
      );
      return;
    }

    final totalAmount = mass * currentPrice;

    setState(() {
      bales.add({
        'id': _uuid.v4(),
        'baleTag': _baleTagController.text,
        'cropId': selectedCropId,
        'gradeId': selectedGradeId,
        'mass': mass,
        'price': currentPrice,
        'totalAmount': totalAmount,
        'cropName': crops.firstWhere((c) => c['id'] == selectedCropId)['name'],
        'gradeName': grades.firstWhere((g) => g['id'] == selectedGradeId)['name'],
      });

      _baleTagController.clear();
      _massController.clear();
    });
  }

  void _removeBale(int index) {
    setState(() => bales.removeAt(index));
  }

  Future<void> _completePurchase() async {
    if (selectedFarmer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select a farmer')),
      );
      return;
    }

    if (bales.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please add at least one bale')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final db = await DatabaseHelper.instance.database;
      final purchaseId = _uuid.v4();
      final receiptNumber = 'BUY-${DateTime.now().millisecondsSinceEpoch}';

      print('selectedFarmer: ${selectedFarmer}');
      print("selectedFarmer!: ${selectedFarmer!['totalDebt']}");
      print("selectedFarmer!: ${selectedFarmer!['id']}");
      print("currentUser!: ${currentUser!['id']}");
      print("warehouse!: ${warehouse!['id']}");
      final totalMass = bales.fold<double>(0, (sum, b) => sum + (b['mass'] as double));
      final totalAmount = bales.fold<double>(0, (sum, b) => sum + (b['totalAmount'] as double));
      final farmerDebt = selectedFarmer!['totalDebt'] as double;

      double loanDeducted = 0;
      double amountPaid = 0;

      if (totalAmount >= farmerDebt && farmerDebt > 0) {
        loanDeducted = farmerDebt;
        amountPaid = totalAmount - farmerDebt;
      } else if (farmerDebt > 0) {
        loanDeducted = totalAmount * (deductionPercentage / 100);
        amountPaid = totalAmount - loanDeducted;
      } else {
        amountPaid = totalAmount;
      }

      // Insert purchase
      await db.insert('purchases', {
        'id': purchaseId,
        'receiptNumber': receiptNumber,
        'farmerId': selectedFarmer!['id'],
        'buyerId': currentUser!['id'],
        'warehouseId': warehouse!['id'],
        'totalMass': totalMass,
        'totalAmount': totalAmount,
        'loanDeducted': loanDeducted,
        'amountPaid': amountPaid,
        'purchaseDate': DateTime.now().toIso8601String(),
        'createdAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
        'synced': 0,
      });

      // Insert bales
      for (final bale in bales) {
        await db.insert('bales', {
          'id': bale['id'],
          'baleTag': bale['baleTag'],
          'purchaseId': purchaseId,
          'cropId': bale['cropId'],
          'gradeId': bale['gradeId'],
          'mass': bale['mass'],
          'price': bale['price'],
          'totalAmount': bale['totalAmount'],
          'warehouseId': warehouse!['id'],
          'status': 'purchased',
          'createdAt': DateTime.now().toIso8601String(),
          'updatedAt': DateTime.now().toIso8601String(),
          'synced': 0,
        });
      }

      // Update farmer debt
      if (loanDeducted > 0) {
        final newDebt = farmerDebt - loanDeducted;
        await db.update(
          'farmers',
          {'totalDebt': newDebt},
          where: 'id = ?',
          whereArgs: [selectedFarmer!['id']],
        );
      }

      final farmer = selectedFarmer;
      balesCount = bales.length;
      setState(() {
        selectedFarmer = null;
        bales.clear();
        selectedCropId = null;
        selectedGradeId = null;
        currentPrice = 0;
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Purchase completed! Receipt: $receiptNumber'),
          backgroundColor: Colors.green,
        ),
      );

      // Show receipt dialog
      _showReceiptDialog(farmer!,receiptNumber, totalMass, totalAmount, loanDeducted, amountPaid, balesCount);

    } catch (e, stack) {
      ErrorLogger.logError('Error completing purchase: $e', stack);
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _showReceiptDialog(Map<String, dynamic> farmer, String receiptNumber, double totalMass, double totalAmount, double loanDeducted, double amountPaid, int balesCount) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Purchase Receipt'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Receipt #: $receiptNumber', style: TextStyle(fontWeight: FontWeight.bold)),
              Divider(),
              Text('Farmer: ${farmer!['firstName']} ${farmer!['lastName']}'),
              Text('Total Bales: ${balesCount}'),
              Text('Total Mass: ${totalMass.toStringAsFixed(2)} kg'),
              Text('Total Amount: \$${totalAmount.toStringAsFixed(2)}'),
              if (loanDeducted > 0) Text('Loan Deducted: \$${loanDeducted.toStringAsFixed(2)}'),
              Text('Amount Paid: \$${amountPaid.toStringAsFixed(2)}', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Buying'),
      ),
      body: LoadingOverlay(
        isLoading: isLoading,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Farmer Search
              AppTextField(
                label: 'Search Farmer',
                hint: 'Name or code',
                controller: _searchController,
                prefixIcon: Icon(Icons.search),
                onChanged: (value) => _searchFarmer(value),
              ),

              if (isSearching)
                Center(child: CircularProgressIndicator())
              else if (searchResults.isNotEmpty)
                Container(
                  margin: EdgeInsets.only(top: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: searchResults.length,
                    itemBuilder: (context, index) {
                      final farmer = searchResults[index];
                      return ListTile(
                        title: Text('${farmer['firstName']} ${farmer['lastName']}'),
                        subtitle: Text('Code: ${farmer['code']} | Debt: \$${farmer['totalDebt']}'),
                        onTap: () => _selectFarmer(farmer),
                      );
                    },
                  ),
                ),

              if (selectedFarmer != null) ...[
                SizedBox(height: 16),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Selected Farmer', style: Theme.of(context).textTheme.titleMedium),
                      Divider(),
                      Text('${selectedFarmer!['firstName']} ${selectedFarmer!['lastName']}'),
                      Text('Code: ${selectedFarmer!['code']}'),
                      Text('Current Debt: \$${selectedFarmer!['totalDebt']}',
                          style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),

                SizedBox(height: 24),
                Text('Add Bales', style: Theme.of(context).textTheme.titleLarge),
                SizedBox(height: 12),

                DropdownButtonFormField<String>(
                  value: selectedCropId,
                  decoration: InputDecoration(
                    labelText: 'Crop',
                    border: OutlineInputBorder(),
                  ),
                  items: crops.map((crop) {
                    return DropdownMenuItem(
                      value: crop['id'] as String,
                      child: Text(crop['name'] as String),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => selectedCropId = value);
                    _updatePrice();
                  },
                ),
                SizedBox(height: 12),

                DropdownButtonFormField<String>(
                  value: selectedGradeId,
                  decoration: InputDecoration(
                    labelText: 'Grade',
                    border: OutlineInputBorder(),
                  ),
                  items: grades.map((grade) {
                    return DropdownMenuItem(
                      value: grade['id'] as String,
                      child: Text(grade['name'] as String),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => selectedGradeId = value);
                    _updatePrice();
                  },
                ),
                SizedBox(height: 12),

                if (currentPrice > 0)
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green),
                    ),
                    child: Text(
                      'Current Price: \$${currentPrice.toStringAsFixed(2)}/kg',
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green[900]),
                    ),
                  ),
                SizedBox(height: 12),

                AppTextField(
                  label: 'Bale Tag',
                  hint: 'Enter bale tag',
                  controller: _baleTagController,
                ),
                SizedBox(height: 12),

                AppTextField(
                  label: 'Mass (kg)',
                  hint: 'Enter mass',
                  controller: _massController,
                  keyboardType: TextInputType.number,
                ),
                SizedBox(height: 12),

                AppButton(
                  text: 'Add Bale',
                  onPressed: _addBale,
                  icon: Icons.add,
                ),

                if (bales.isNotEmpty) ...[
                  SizedBox(height: 24),
                  Text('Bales (${bales.length})', style: Theme.of(context).textTheme.titleLarge),
                  SizedBox(height: 12),
                  AppButton(
                    text: 'Complete Purchase',
                    onPressed: _completePurchase,
                    icon: Icons.check,
                    backgroundColor: Colors.green,
                    width: double.infinity,
                  ),
                  SizedBox(height: 24),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: bales.length,
                    itemBuilder: (context, index) {
                      final bale = bales[index];
                      return AppCard(
                        padding: EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(bale['baleTag'], style: TextStyle(fontWeight: FontWeight.bold)),
                                      Text('${bale['cropName']} - ${bale['gradeName']}'),
                                      Text('${bale['mass']} kg × \UGX${bale['price']} = \UGX${bale['totalAmount'].toStringAsFixed(2)}'),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _removeBale(index),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:uuid/uuid.dart';
// import 'package:intl/intl.dart';
// import '../../../core/database/database_helper.dart';
// import '../../../core/services/storage_service.dart';
// import '../../../core/services/error_logger.dart';
// import '../../../shared/widgets/app_text_field.dart';
// import '../../../shared/widgets/app_button.dart';
// import '../../../shared/widgets/app_card.dart';
// import '../../../shared/widgets/loading_overlay.dart';
//
// class BuyingScreen extends StatefulWidget {
//   @override
//   _BuyingScreenState createState() => _BuyingScreenState();
// }
//
// class _BuyingScreenState extends State<BuyingScreen> {
//   final _uuid = Uuid();
//   final _searchController = TextEditingController();
//   final _baleTagController = TextEditingController();
//   final _massController = TextEditingController();
//
//   List<Map<String, dynamic>> searchResults = [];
//   Map<String, dynamic>? selectedFarmer;
//   List<Map<String, dynamic>> crops = [];
//   List<Map<String, dynamic>> grades = [];
//   List<Map<String, dynamic>> bales = [];
//
//   String? selectedCropId;
//   String? selectedGradeId;
//   double currentPrice = 0;
//
//   Map<String, dynamic>? currentUser;
//   Map<String, dynamic>? warehouse;
//   double deductionPercentage = 30;
//
//   bool isLoading = false;
//   bool isSearching = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _loadInitialData();
//   }
//
//   @override
//   void dispose() {
//     _searchController.dispose();
//     _baleTagController.dispose();
//     _massController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _loadInitialData() async {
//     setState(() => isLoading = true);
//
//     try {
//       final db = await DatabaseHelper.instance.database;
//       final storageService = context.read<StorageService>();
//
//       final user = await storageService.getUser();
//
//       final cropsData = await db.query('crops');
//       final gradesData = await db.query('grades');
//
//       // Get user's warehouse
//       final warehouseData = await db.query(
//         'warehouses',
//         where: 'id = ?',
//         whereArgs: [user!['warehouseId']],
//       );
//
//       // Get settings
//       final settingsData = await db.query('settings', limit: 1);
//       final settings = settingsData.isNotEmpty ? settingsData.first : null;
//
//       setState(() {
//         currentUser = user;
//         crops = cropsData;
//         grades = gradesData;
//         warehouse = warehouseData.isNotEmpty ? warehouseData.first : null;
//         deductionPercentage = 70;//settings?['deductionPercentage'] ?? 30;
//         isLoading = false;
//       });
//     } catch (e, stack) {
//       ErrorLogger.logError('Error loading buying data: $e', stack);
//       setState(() => isLoading = false);
//     }
//   }
//
//   Future<void> _searchFarmer(String query) async {
//     if (query.isEmpty) {
//       setState(() => searchResults = []);
//       return;
//     }
//
//     setState(() => isSearching = true);
//
//     try {
//       final db = await DatabaseHelper.instance.database;
//
//       // Location-based filtering
//       final locationId = currentUser!['locationId'];
//       final allLocationIds = await _getAllChildLocationIds(locationId);
//       final placeholders = allLocationIds.map((_) => '?').join(',');
//
//       final results = await db.rawQuery('''
//         SELECT * FROM farmers
//         WHERE (firstName LIKE ? OR lastName LIKE ? OR code LIKE ?)
//         AND locationId IN ($placeholders)
//         LIMIT 20
//       ''', ['%$query%', '%$query%', '%$query%', ...allLocationIds]);
//
//       setState(() {
//         searchResults = results;
//         isSearching = false;
//       });
//     } catch (e, stack) {
//       ErrorLogger.logError('Error searching farmers: $e', stack);
//       setState(() => isSearching = false);
//     }
//   }
//
//   Future<List<String>> _getAllChildLocationIds(String locationId) async {
//     final db = await DatabaseHelper.instance.database;
//     final result = [locationId];
//
//     final children = await db.query(
//       'locations',
//       where: 'parentId = ?',
//       whereArgs: [locationId],
//     );
//
//     for (final child in children) {
//       result.addAll(await _getAllChildLocationIds(child['id'] as String));
//     }
//
//     return result;
//   }
//
//   void _selectFarmer(Map<String, dynamic> farmer) {
//     setState(() {
//       selectedFarmer = farmer;
//       searchResults = [];
//       _searchController.clear();
//     });
//   }
//
//   Future<void> _updatePrice() async {
//     if (selectedCropId == null || selectedGradeId == null) {
//       setState(() => currentPrice = 0);
//       return;
//     }
//
//     try {
//       final db = await DatabaseHelper.instance.database;
//       final priceData = await db.query(
//         'crop_grade_prices',
//         where: 'cropId = ? AND gradeId = ?',
//         whereArgs: [selectedCropId, selectedGradeId],
//         orderBy: 'effectiveDate DESC',
//         limit: 1,
//       );
//
//       if (priceData.isNotEmpty) {
//         setState(() => currentPrice = priceData.first['price'] as double);
//       }
//     } catch (e, stack) {
//       ErrorLogger.logError('Error updating price: $e', stack);
//     }
//   }
//
//   void _addBale() {
//     final mass = double.tryParse(_massController.text);
//
//     if (_baleTagController.text.isEmpty || mass == null || mass <= 0) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Please enter valid bale tag and mass')),
//       );
//       return;
//     }
//
//     if (selectedCropId == null || selectedGradeId == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Please select crop and grade')),
//       );
//       return;
//     }
//
//     final totalAmount = mass * currentPrice;
//
//     setState(() {
//       bales.add({
//         'id': _uuid.v4(),
//         'baleTag': _baleTagController.text,
//         'cropId': selectedCropId,
//         'gradeId': selectedGradeId,
//         'mass': mass,
//         'price': currentPrice,
//         'totalAmount': totalAmount,
//         'cropName': crops.firstWhere((c) => c['id'] == selectedCropId)['name'],
//         'gradeName': grades.firstWhere((g) => g['id'] == selectedGradeId)['name'],
//       });
//
//       _baleTagController.clear();
//       _massController.clear();
//     });
//   }
//
//   void _removeBale(int index) {
//     setState(() => bales.removeAt(index));
//   }
//
//   Future<void> _completePurchase() async {
//     if (selectedFarmer == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Please select a farmer')),
//       );
//       return;
//     }
//
//     if (bales.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Please add at least one bale')),
//       );
//       return;
//     }
//
//     setState(() => isLoading = true);
//
//     try {
//       final db = await DatabaseHelper.instance.database;
//       final purchaseId = _uuid.v4();
//       final receiptNumber = 'BUY-${DateTime.now().millisecondsSinceEpoch}';
//
//       final totalMass = bales.fold<double>(0, (sum, b) => sum + (b['mass'] as double));
//       final totalAmount = bales.fold<double>(0, (sum, b) => sum + (b['totalAmount'] as double));
//       final farmerDebt = selectedFarmer!['totalDebt'] as double;
//
//       double loanDeducted = 0;
//       double amountPaid = 0;
//
//       if (totalAmount >= farmerDebt && farmerDebt > 0) {
//         loanDeducted = farmerDebt;
//         amountPaid = totalAmount - farmerDebt;
//       } else if (farmerDebt > 0) {
//         loanDeducted = totalAmount * (deductionPercentage / 100);
//         amountPaid = totalAmount - loanDeducted;
//       } else {
//         amountPaid = totalAmount;
//       }
//
//       // Insert purchase
//       await db.insert('purchases', {
//         'id': purchaseId,
//         'receiptNumber': receiptNumber,
//         'farmerId': selectedFarmer!['id'],
//         'buyerId': currentUser!['id'],
//         'warehouseId': warehouse!['id'],
//         'totalMass': totalMass,
//         'totalAmount': totalAmount,
//         'loanDeducted': loanDeducted,
//         'amountPaid': amountPaid,
//         'purchaseDate': DateTime.now().toIso8601String(),
//         'createdAt': DateTime.now().toIso8601String(),
//         'updatedAt': DateTime.now().toIso8601String(),
//         'synced': 0,
//       });
//
//       // Insert bales
//       for (final bale in bales) {
//         await db.insert('bales', {
//           'id': bale['id'],
//           'baleTag': bale['baleTag'],
//           'purchaseId': purchaseId,
//           'cropId': bale['cropId'],
//           'gradeId': bale['gradeId'],
//           'mass': bale['mass'],
//           'price': bale['price'],
//           'totalAmount': bale['totalAmount'],
//           'warehouseId': warehouse!['id'],
//           'status': 'purchased',
//           'createdAt': DateTime.now().toIso8601String(),
//           'updatedAt': DateTime.now().toIso8601String(),
//           'synced': 0,
//         });
//       }
//
//       // Update farmer debt
//       if (loanDeducted > 0) {
//         final newDebt = farmerDebt - loanDeducted;
//         await db.update(
//           'farmers',
//           {'totalDebt': newDebt},
//           where: 'id = ?',
//           whereArgs: [selectedFarmer!['id']],
//         );
//       }
//
//       setState(() {
//         selectedFarmer = null;
//         bales.clear();
//         selectedCropId = null;
//         selectedGradeId = null;
//         currentPrice = 0;
//         isLoading = false;
//       });
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Purchase completed! Receipt: $receiptNumber'),
//           backgroundColor: Colors.green,
//         ),
//       );
//
//       // Show receipt dialog
//       _showReceiptDialog(receiptNumber, totalMass, totalAmount, loanDeducted, amountPaid);
//
//     } catch (e, stack) {
//       ErrorLogger.logError('Error completing purchase: $e', stack);
//       setState(() => isLoading = false);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
//       );
//     }
//   }
//
//   void _showReceiptDialog(String receiptNumber, double totalMass, double totalAmount, double loanDeducted, double amountPaid) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text('Purchase Receipt'),
//         content: SingleChildScrollView(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Text('Receipt #: $receiptNumber', style: TextStyle(fontWeight: FontWeight.bold)),
//               Divider(),
//               Text('Farmer: ${selectedFarmer!['firstName']} ${selectedFarmer!['lastName']}'),
//               Text('Total Bales: ${bales.length}'),
//               Text('Total Mass: ${totalMass.toStringAsFixed(2)} kg'),
//               Text('Total Amount: \$${totalAmount.toStringAsFixed(2)}'),
//               if (loanDeducted > 0) Text('Loan Deducted: \$${loanDeducted.toStringAsFixed(2)}'),
//               Text('Amount Paid: \$${amountPaid.toStringAsFixed(2)}', style: TextStyle(fontWeight: FontWeight.bold)),
//             ],
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text('Close'),
//           ),
//         ],
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Buying'),
//       ),
//       body: LoadingOverlay(
//         isLoading: isLoading,
//         child: SingleChildScrollView(
//           padding: EdgeInsets.all(16),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Farmer Search
//               AppTextField(
//                 label: 'Search Farmer',
//                 hint: 'Name or code',
//                 controller: _searchController,
//                 prefixIcon: Icon(Icons.search),
//                 onChanged: (value) => _searchFarmer(value),
//               ),
//
//               if (isSearching)
//                 Center(child: CircularProgressIndicator())
//               else if (searchResults.isNotEmpty)
//                 Container(
//                   margin: EdgeInsets.only(top: 8),
//                   decoration: BoxDecoration(
//                     border: Border.all(color: Colors.grey[300]!),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: ListView.builder(
//                     shrinkWrap: true,
//                     itemCount: searchResults.length,
//                     itemBuilder: (context, index) {
//                       final farmer = searchResults[index];
//                       return ListTile(
//                         title: Text('${farmer['firstName']} ${farmer['lastName']}'),
//                         subtitle: Text('Code: ${farmer['code']} | Debt: \$${farmer['totalDebt']}'),
//                         onTap: () => _selectFarmer(farmer),
//                       );
//                     },
//                   ),
//                 ),
//
//               if (selectedFarmer != null) ...[
//                 SizedBox(height: 16),
//                 AppCard(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text('Selected Farmer', style: Theme.of(context).textTheme.titleMedium),
//                       Divider(),
//                       Text('${selectedFarmer!['firstName']} ${selectedFarmer!['lastName']}'),
//                       Text('Code: ${selectedFarmer!['code']}'),
//                       Text('Current Debt: \$${selectedFarmer!['totalDebt']}',
//                           style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
//                     ],
//                   ),
//                 ),
//
//                 SizedBox(height: 24),
//                 Text('Add Bales', style: Theme.of(context).textTheme.titleLarge),
//                 SizedBox(height: 12),
//
//                 DropdownButtonFormField<String>(
//                   value: selectedCropId,
//                   decoration: InputDecoration(
//                     labelText: 'Crop',
//                     border: OutlineInputBorder(),
//                   ),
//                   items: crops.map((crop) {
//                     return DropdownMenuItem(
//                       value: crop['id'] as String,
//                       child: Text(crop['name'] as String),
//                     );
//                   }).toList(),
//                   onChanged: (value) {
//                     setState(() => selectedCropId = value);
//                     _updatePrice();
//                   },
//                 ),
//                 SizedBox(height: 12),
//
//                 DropdownButtonFormField<String>(
//                   value: selectedGradeId,
//                   decoration: InputDecoration(
//                     labelText: 'Grade',
//                     border: OutlineInputBorder(),
//                   ),
//                   items: grades.map((grade) {
//                     return DropdownMenuItem(
//                       value: grade['id'] as String,
//                       child: Text(grade['name'] as String),
//                     );
//                   }).toList(),
//                   onChanged: (value) {
//                     setState(() => selectedGradeId = value);
//                     _updatePrice();
//                   },
//                 ),
//                 SizedBox(height: 12),
//
//                 if (currentPrice > 0)
//                   Container(
//                     padding: EdgeInsets.all(12),
//                     decoration: BoxDecoration(
//                       color: Colors.green[50],
//                       borderRadius: BorderRadius.circular(8),
//                       border: Border.all(color: Colors.green),
//                     ),
//                     child: Text(
//                       'Current Price: \$${currentPrice.toStringAsFixed(2)}/kg',
//                       style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green[900]),
//                     ),
//                   ),
//                 SizedBox(height: 12),
//
//                 AppTextField(
//                   label: 'Bale Tag',
//                   hint: 'Enter bale tag',
//                   controller: _baleTagController,
//                 ),
//                 SizedBox(height: 12),
//
//                 AppTextField(
//                   label: 'Mass (kg)',
//                   hint: 'Enter mass',
//                   controller: _massController,
//                   keyboardType: TextInputType.number,
//                 ),
//                 SizedBox(height: 12),
//
//                 AppButton(
//                   text: 'Add Bale',
//                   onPressed: _addBale,
//                   icon: Icons.add,
//                 ),
//
//                 if (bales.isNotEmpty) ...[
//                   SizedBox(height: 24),
//                   Text('Bales (${bales.length})', style: Theme.of(context).textTheme.titleLarge),
//                   SizedBox(height: 12),
//                   ListView.builder(
//                     shrinkWrap: true,
//                     physics: NeverScrollableScrollPhysics(),
//                     itemCount: bales.length,
//                     itemBuilder: (context, index) {
//                       final bale = bales[index];
//                       return AppCard(
//                         padding: EdgeInsets.all(12),
//                         child: Row(
//                           children: [
//                             Expanded(
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text(bale['baleTag'], style: TextStyle(fontWeight: FontWeight.bold)),
//                                   Text('${bale['cropName']} - ${bale['gradeName']}'),
//                                   Text('${bale['mass']} kg × \$${bale['price']} = \$${bale['totalAmount'].toStringAsFixed(2)}'),
//                                 ],
//                               ),
//                             ),
//                             IconButton(
//                               icon: Icon(Icons.delete, color: Colors.red),
//                               onPressed: () => _removeBale(index),
//                             ),
//                           ],
//                         ),
//                       );
//                     },
//                   ),
//                   SizedBox(height: 24),
//                   AppButton(
//                     text: 'Complete Purchase',
//                     onPressed: _completePurchase,
//                     icon: Icons.check,
//                     backgroundColor: Colors.green,
//                     width: double.infinity,
//                   ),
//                 ],
//               ],
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }