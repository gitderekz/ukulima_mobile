import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/error_logger.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/loading_overlay.dart';

class TransportScreen extends StatefulWidget {
  @override
  _TransportScreenState createState() => _TransportScreenState();
}

class _TransportScreenState extends State<TransportScreen> {
  final _uuid = Uuid();
  final _driverNameController = TextEditingController();
  final _driverPhoneController = TextEditingController();
  final _truckPlate1Controller = TextEditingController();
  final _truckPlate2Controller = TextEditingController();

  List<Map<String, dynamic>> rebales = [];
  List<String> selectedRebaleIds = [];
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
      final user = StorageService.instance.getUser();

      final rebalesData = await db.query(
        'rebales',
        where: 'status = ? AND warehouseId = ?',
        whereArgs: ['completed', user!['warehouseId']],
      );

      final warehouseData = await db.query(
        'warehouses',
        where: 'id = ?',
        whereArgs: [user['warehouseId']],
      );

      setState(() {
        currentUser = user;
        rebales = rebalesData;
        warehouse = warehouseData.isNotEmpty ? warehouseData.first : null;
        isLoading = false;
      });
    } catch (e, stack) {
      ErrorLogger.logError('Error loading transport data: $e', stack);
      setState(() => isLoading = false);
    }
  }

  Future<void> _createTransport() async {
    if (_driverNameController.text.isEmpty || _driverPhoneController.text.isEmpty || _truckPlate1Controller.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill all driver and truck information')),
      );
      return;
    }

    if (selectedRebaleIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select at least one rebale')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final db = await DatabaseHelper.instance.database;
      final receiptNumber = 'TRN-${DateTime.now().millisecondsSinceEpoch}';

      final selectedRebales = rebales.where((r) => selectedRebaleIds.contains(r['id'])).toList();
      final totalMass = selectedRebales.fold<double>(0, (sum, r) => sum + (r['totalMass'] as double));
      final totalAmount = selectedRebales.fold<double>(0, (sum, r) => sum + (r['totalAmount'] as double));

      await db.insert('transports', {
        'id': _uuid.v4(),
        'receiptNumber': receiptNumber,
        'rebaleIds': selectedRebaleIds.join(','),
        'driverName': _driverNameController.text,
        'driverPhone': _driverPhoneController.text,
        'truckPlate1': _truckPlate1Controller.text,
        'truckPlate2': _truckPlate2Controller.text,
        'totalMass': totalMass,
        'totalAmount': totalAmount,
        'buyerId': currentUser!['id'],
        'warehouseId': warehouse!['id'],
        'transportDate': DateTime.now().toIso8601String(),
        'createdAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
        'synced': 0,
      });

      // Update rebale status
      for (final id in selectedRebaleIds) {
        await db.update(
          'rebales',
          {'status': 'transported'},
          where: 'id = ?',
          whereArgs: [id],
        );
      }

      setState(() {
        selectedRebaleIds.clear();
        _driverNameController.clear();
        _driverPhoneController.clear();
        _truckPlate1Controller.clear();
        _truckPlate2Controller.clear();
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Transport created! Receipt: $receiptNumber'),
          backgroundColor: Colors.green,
        ),
      );

      _loadData();

    } catch (e, stack) {
      ErrorLogger.logError('Error creating transport: $e', stack);
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Transport')),
      body: LoadingOverlay(
        isLoading: isLoading,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Driver Information', style: Theme.of(context).textTheme.titleLarge),
              SizedBox(height: 12),

              AppTextField(
                label: 'Driver Name',
                hint: 'Enter driver name',
                controller: _driverNameController,
              ),
              SizedBox(height: 12),

              AppTextField(
                label: 'Driver Phone',
                hint: 'Enter phone number',
                controller: _driverPhoneController,
                keyboardType: TextInputType.phone,
              ),
              SizedBox(height: 24),

              Text('Truck Information', style: Theme.of(context).textTheme.titleLarge),
              SizedBox(height: 12),

              AppTextField(
                label: 'Truck Plate 1',
                hint: 'Main truck plate',
                controller: _truckPlate1Controller,
              ),
              SizedBox(height: 12),

              AppTextField(
                label: 'Truck Plate 2 (Optional)',
                hint: 'Trailer plate',
                controller: _truckPlate2Controller,
              ),
              SizedBox(height: 24),

              Text('Select Rebales', style: Theme.of(context).textTheme.titleLarge),
              SizedBox(height: 12),

              if (selectedRebaleIds.isNotEmpty) ...[
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Selected: ${selectedRebaleIds.length} rebales', style: TextStyle(fontWeight: FontWeight.bold)),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total Mass: ${rebales.where((r) => selectedRebaleIds.contains(r['id'])).fold<double>(0, (sum, r) => sum + (r['totalMass'] as double)).toStringAsFixed(2)} kg'),
                          Text('Total Amount: \UGX${rebales.where((r) => selectedRebaleIds.contains(r['id'])).fold<double>(0, (sum, r) => sum + (r['totalAmount'] as double)).toStringAsFixed(2)}'),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              SizedBox(height: 24),

              if (rebales.isEmpty)
                AppCard(
                  child: Center(
                    child: Text('No rebales available for transport'),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: rebales.length,
                  itemBuilder: (context, index) {
                    final rebale = rebales[index];
                    final isSelected = selectedRebaleIds.contains(rebale['id']);

                    return AppCard(
                      padding: EdgeInsets.all(12),
                      color: isSelected ? Colors.blue[50] : null,
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            selectedRebaleIds.remove(rebale['id']);
                          } else {
                            selectedRebaleIds.add(rebale['id'] as String);
                          }
                        });
                      },
                      child: Row(
                        children: [
                          Checkbox(
                            value: isSelected,
                            onChanged: (value) {
                              setState(() {
                                if (value == true) {
                                  selectedRebaleIds.add(rebale['id'] as String);
                                } else {
                                  selectedRebaleIds.remove(rebale['id']);
                                }
                              });
                            },
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(rebale['rebaleTag'] as String, style: TextStyle(fontWeight: FontWeight.bold)),
                                    Text('Mass: ${rebale['totalMass']} kg'),
                                    Text('Amount: \UGX${rebale['totalAmount']}'),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

              SizedBox(height: 24),
              if (selectedRebaleIds.isNotEmpty)
                AppButton(
                  text: 'Create Transport',
                  onPressed: _createTransport,
                  icon: Icons.local_shipping,
                  backgroundColor: Colors.green,
                  width: double.infinity,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
