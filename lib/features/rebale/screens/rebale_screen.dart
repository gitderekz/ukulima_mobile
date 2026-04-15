// import 'package:flutter/material.dart';
// import 'package:uuid/uuid.dart';
// import '../../../core/database/database_helper.dart';
// import '../../../core/services/storage_service.dart';
// import '../../../core/services/error_logger.dart';
// import '../../../shared/widgets/app_text_field.dart';
// import '../../../shared/widgets/app_button.dart';
// import '../../../shared/widgets/app_card.dart';
// import '../../../shared/widgets/loading_overlay.dart';
//
// class RebaleScreen extends StatefulWidget {
//   @override
//   _RebaleScreenState createState() => _RebaleScreenState();
// }
//
// class _RebaleScreenState extends State<RebaleScreen> {
//   final _uuid = Uuid();
//   String mode = 'manual'; // 'manual' or 'track'
//
//   // Manual mode
//   final _rebaleTagController = TextEditingController();
//   final _massController = TextEditingController();
//
//   // Common
//   List<Map<String, dynamic>> crops = [];
//   List<Map<String, dynamic>> grades = [];
//   String? selectedCropId;
//   String? selectedGradeId;
//   double currentPrice = 0;
//
//   List<Map<String, dynamic>> rebales = [];
//   Map<String, dynamic>? currentUser;
//   Map<String, dynamic>? warehouse;
//
//   bool isLoading = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _loadData();
//   }
//
//   Future<void> _loadData() async {
//     setState(() => isLoading = true);
//
//     try {
//       final db = await DatabaseHelper.instance.database;
//       final user = StorageService.instance.getUser();
//
//       final cropsData = await db.query('crops');
//       final gradesData = await db.query('grades');
//       final warehouseData = await db.query(
//         'warehouses',
//         where: 'id = ?',
//         whereArgs: [user!['warehouseId']],
//       );
//
//       setState(() {
//         currentUser = user;
//         crops = cropsData;
//         grades = gradesData;
//         warehouse = warehouseData.isNotEmpty ? warehouseData.first : null;
//         isLoading = false;
//       });
//     } catch (e, stack) {
//       ErrorLogger.logError('Error loading rebale data: $e', stack);
//       setState(() => isLoading = false);
//     }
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
//         'prices',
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
//   void _addRebale() {
//     final mass = double.tryParse(_massController.text);
//
//     if (_rebaleTagController.text.isEmpty || mass == null || mass <= 0) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Please enter valid rebale tag and mass')),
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
//       rebales.add({
//         'id': _uuid.v4(),
//         'rebaleTag': _rebaleTagController.text,
//         'cropId': selectedCropId,
//         'gradeId': selectedGradeId,
//         'totalMass': mass,
//         'price': currentPrice,
//         'totalAmount': totalAmount,
//         'cropName': crops.firstWhere((c) => c['id'] == selectedCropId)['name'],
//         'gradeName': grades.firstWhere((g) => g['id'] == selectedGradeId)['name'],
//       });
//
//       _rebaleTagController.clear();
//       _massController.clear();
//     });
//   }
//
//   void _removeRebale(int index) {
//     setState(() => rebales.removeAt(index));
//   }
//
//   Future<void> _completeRebale() async {
//     if (rebales.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Please add at least one rebale')),
//       );
//       return;
//     }
//
//     setState(() => isLoading = true);
//
//     try {
//       final db = await DatabaseHelper.instance.database;
//       final receiptNumber = 'RB-${DateTime.now().millisecondsSinceEpoch}';
//
//       for (final rebale in rebales) {
//         await db.insert('rebales', {
//           'id': rebale['id'],
//           'rebaleTag': rebale['rebaleTag'],
//           'sourceBaleIds': null,
//           'cropId': rebale['cropId'],
//           'gradeId': rebale['gradeId'],
//           'totalMass': rebale['totalMass'],
//           'price': rebale['price'],
//           'totalAmount': rebale['totalAmount'],
//           'warehouseId': warehouse!['id'],
//           'buyerId': currentUser!['id'],
//           'rebaleDate': DateTime.now().toIso8601String(),
//           'status': 'completed',
//           'createdAt': DateTime.now().toIso8601String(),
//           'updatedAt': DateTime.now().toIso8601String(),
//           'synced': 0,
//         });
//       }
//
//       final totalMass = rebales.fold<double>(0, (sum, r) => sum + (r['totalMass'] as double));
//       final totalAmount = rebales.fold<double>(0, (sum, r) => sum + (r['totalAmount'] as double));
//
//       setState(() {
//         rebales.clear();
//         selectedCropId = null;
//         selectedGradeId = null;
//         currentPrice = 0;
//         isLoading = false;
//       });
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Rebale completed! Receipt: $receiptNumber'),
//           backgroundColor: Colors.green,
//         ),
//       );
//
//       _showReceiptDialog(receiptNumber, totalMass, totalAmount);
//
//     } catch (e, stack) {
//       ErrorLogger.logError('Error completing rebale: $e', stack);
//       setState(() => isLoading = false);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
//       );
//     }
//   }
//
//   void _showReceiptDialog(String receiptNumber, double totalMass, double totalAmount) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text('Rebale Receipt'),
//         content: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Text('Receipt #: $receiptNumber', style: TextStyle(fontWeight: FontWeight.bold)),
//             Divider(),
//             Text('Total Rebales: ${rebales.length}'),
//             Text('Total Mass: ${totalMass.toStringAsFixed(2)} kg'),
//             Text('Total Amount: \$${totalAmount.toStringAsFixed(2)}', style: TextStyle(fontWeight: FontWeight.bold)),
//           ],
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
//       appBar: AppBar(title: Text('Rebale')),
//       body: LoadingOverlay(
//         isLoading: isLoading,
//         child: SingleChildScrollView(
//           padding: EdgeInsets.all(16),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Mode selector
//               Row(
//                 children: [
//                   Expanded(
//                     child: ElevatedButton(
//                       onPressed: () => setState(() => mode = 'manual'),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: mode == 'manual' ? Theme.of(context).primaryColor : Colors.grey[300],
//                       ),
//                       child: Text('Manual Entry'),
//                     ),
//                   ),
//                   SizedBox(width: 12),
//                   Expanded(
//                     child: ElevatedButton(
//                       onPressed: () => setState(() => mode = 'track'),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: mode == 'track' ? Theme.of(context).primaryColor : Colors.grey[300],
//                       ),
//                       child: Text('Track Bales'),
//                     ),
//                   ),
//                 ],
//               ),
//               SizedBox(height: 24),
//
//               if (mode == 'manual') ...[
//                 Text('Add Rebales', style: Theme.of(context).textTheme.titleLarge),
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
//                   label: 'Rebale Tag',
//                   hint: 'Enter rebale tag',
//                   controller: _rebaleTagController,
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
//                   text: 'Add Rebale',
//                   onPressed: _addRebale,
//                   icon: Icons.add,
//                 ),
//               ],
//
//               if (rebales.isNotEmpty) ...[
//                 SizedBox(height: 24),
//                 Text('Rebales (${rebales.length})', style: Theme.of(context).textTheme.titleLarge),
//                 SizedBox(height: 12),
//                 ListView.builder(
//                   shrinkWrap: true,
//                   physics: NeverScrollableScrollPhysics(),
//                   itemCount: rebales.length,
//                   itemBuilder: (context, index) {
//                     final rebale = rebales[index];
//                     return AppCard(
//                       padding: EdgeInsets.all(12),
//                       child: Row(
//                         children: [
//                           Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(rebale['rebaleTag'], style: TextStyle(fontWeight: FontWeight.bold)),
//                                 Text('${rebale['cropName']} - ${rebale['gradeName']}'),
//                                 Text('${rebale['totalMass']} kg × \$${rebale['price']} = \$${rebale['totalAmount'].toStringAsFixed(2)}'),
//                               ],
//                             ),
//                           ),
//                           IconButton(
//                             icon: Icon(Icons.delete, color: Colors.red),
//                             onPressed: () => _removeRebale(index),
//                           ),
//                         ],
//                       ),
//                     );
//                   },
//                 ),
//                 SizedBox(height: 24),
//                 AppButton(
//                   text: 'Complete Rebale',
//                   onPressed: _completeRebale,
//                   icon: Icons.check,
//                   backgroundColor: Colors.green,
//                   width: double.infinity,
//                 ),
//               ],
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/error_logger.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/loading_overlay.dart';

class RebaleScreen extends StatefulWidget {
  @override
  _RebaleScreenState createState() => _RebaleScreenState();
}

class _RebaleScreenState extends State<RebaleScreen> {
  final _uuid = Uuid();
  String mode = 'manual'; // 'manual' or 'track'

  // Manual mode
  final _rebaleTagController = TextEditingController();
  final _massController = TextEditingController();

  // Common
  List<Map<String, dynamic>> crops = [];
  List<Map<String, dynamic>> grades = [];
  String? selectedCropId;
  String? selectedGradeId;
  double currentPrice = 0;
  int totalRebales = 0;

  List<Map<String, dynamic>> rebales = [];
  Map<String, dynamic>? currentUser;
  Map<String, dynamic>? warehouse;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => isLoading = true);

    try {
      final db = await DatabaseHelper.instance.database;
      final user = await StorageService.instance.getUser();
      print('User ${user!['warehouseId']??user!['locationId']}');

      final cropsData = await db.query('crops');
      final gradesData = await db.query('grades');
      final warehouseData = await db.query(
        'warehouses',
        where: 'id = ?',
        whereArgs: [user!['warehouseId']??user!['locationId']],
      );

      print('warehouseData ${warehouseData}');

      setState(() {
        currentUser = user;
        crops = cropsData;
        grades = gradesData;
        warehouse = warehouseData.isNotEmpty ? warehouseData.first : null;
        isLoading = false;
      });
    } catch (e, stack) {
      ErrorLogger.logError('Error loading rebale data: $e', stack);
      setState(() => isLoading = false);
    }
  }

  Future<void> _updatePrice() async {
    if (selectedCropId == null || selectedGradeId == null) {
      setState(() => currentPrice = 0);
      return;
    }
    print('selectedCropId, selectedGradeId: $selectedCropId, $selectedGradeId');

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

  void _addRebale() {
    final mass = double.tryParse(_massController.text);

    if (_rebaleTagController.text.isEmpty || mass == null || mass <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter valid rebale tag and mass')),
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
      rebales.add({
        'id': _uuid.v4(),
        'rebaleTag': _rebaleTagController.text,
        'cropId': selectedCropId,
        'gradeId': selectedGradeId,
        'totalMass': mass,
        'price': currentPrice,
        'totalAmount': totalAmount,
        'cropName': crops.firstWhere((c) => c['id'] == selectedCropId)['name'],
        'gradeName': grades.firstWhere((g) => g['id'] == selectedGradeId)['name'],
      });

      _rebaleTagController.clear();
      _massController.clear();
    });
  }

  void _removeRebale(int index) {
    setState(() => rebales.removeAt(index));
  }

  Future<void> _completeRebale() async {
    if (rebales.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please add at least one rebale')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final db = await DatabaseHelper.instance.database;
      final receiptNumber = 'RB-${DateTime.now().millisecondsSinceEpoch}';
      print('warehouse, buyer: ');
      print('warehouse, buyer: ${warehouse!['id']}, ${currentUser!['id']}');

      for (final rebale in rebales) {
        await db.insert('rebales', {
          'id': rebale['id'],
          'rebaleTag': rebale['rebaleTag'],
          'sourceBaleIds': null,
          'cropId': rebale['cropId'],
          'gradeId': rebale['gradeId'],
          'totalMass': rebale['totalMass'],
          'price': rebale['price'],
          'totalAmount': rebale['totalAmount'],
          'warehouseId': warehouse!['id'],
          'buyerId': currentUser!['id'],
          'rebaleDate': DateTime.now().toIso8601String(),
          'status': 'completed',
          'createdAt': DateTime.now().toIso8601String(),
          'updatedAt': DateTime.now().toIso8601String(),
          'synced': 0,
        });
      }

      final totalMass = rebales.fold<double>(0, (sum, r) => sum + (r['totalMass'] as double));
      final totalAmount = rebales.fold<double>(0, (sum, r) => sum + (r['totalAmount'] as double));

      setState(() {
        totalRebales = rebales.length;
        rebales.clear();
        selectedCropId = null;
        selectedGradeId = null;
        currentPrice = 0;
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Rebale completed! Receipt: $receiptNumber'),
          backgroundColor: Colors.green,
        ),
      );

      _showReceiptDialog(receiptNumber, totalMass, totalAmount, totalRebales);

    } catch (e, stack) {
      ErrorLogger.logError('Error completing rebale: $e', stack);
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _showReceiptDialog(String receiptNumber, double totalMass, double totalAmount, int totalRebales) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Rebale Receipt'),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Receipt #: $receiptNumber', style: TextStyle(fontWeight: FontWeight.bold)),
            Divider(),
            Text('Total Rebales: ${totalRebales}'),
            Text('Total Mass: ${totalMass.toStringAsFixed(2)} kg'),
            Text('Total Amount: \$${totalAmount.toStringAsFixed(2)}', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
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
      appBar: AppBar(title: Text('Rebale')),
      body: LoadingOverlay(
        isLoading: isLoading,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Mode selector
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => setState(() => mode = 'manual'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: mode == 'manual' ? Theme.of(context).primaryColor : Colors.grey[300],
                      ),
                      child: Text('Manual Entry'),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => setState(() => mode = 'track'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: mode == 'track' ? Theme.of(context).primaryColor : Colors.grey[300],
                      ),
                      child: Text('Track Bales'),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 24),

              if (mode == 'manual') ...[
                Text('Add Rebales', style: Theme.of(context).textTheme.titleLarge),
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
                  label: 'Rebale Tag',
                  hint: 'Enter rebale tag',
                  controller: _rebaleTagController,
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
                  text: 'Add Rebale',
                  onPressed: _addRebale,
                  icon: Icons.add,
                ),
              ],

              if (rebales.isNotEmpty) ...[
                SizedBox(height: 24),
                Text('Rebales (${rebales.length})', style: Theme.of(context).textTheme.titleLarge),
                SizedBox(height: 12),
                AppButton(
                  text: 'Complete Rebale',
                  onPressed: _completeRebale,
                  icon: Icons.check,
                  backgroundColor: Colors.green,
                  width: double.infinity,
                ),
                SizedBox(height: 24),
                ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: rebales.length,
                  itemBuilder: (context, index) {
                    final rebale = rebales[index];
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
                                    Text(rebale['rebaleTag'], style: TextStyle(fontWeight: FontWeight.bold)),
                                    Text('${rebale['cropName']} - ${rebale['gradeName']}'),
                                    Text('${rebale['totalMass']} kg × \UGX${rebale['price']} = \UGX${rebale['totalAmount'].toStringAsFixed(2)}'),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _removeRebale(index),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}