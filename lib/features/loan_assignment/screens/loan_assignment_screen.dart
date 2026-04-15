// import 'package:flutter/material.dart';
//
// class LoanAssignmentScreen extends StatelessWidget {
//   const LoanAssignmentScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Loan Assignment'),
//       ),
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.attach_money, size: 64, color: Colors.green),
//             SizedBox(height: 16),
//             Text('Loan Assignment Screen', style: Theme.of(context).textTheme.headlineSmall),
//             SizedBox(height: 8),
//             Text('Complete loan assignment implementation coming soon'),
//           ],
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
import '../../../shared/widgets/stat_card.dart';

class LoanAssignmentScreen extends StatefulWidget {
  @override
  _LoanAssignmentScreenState createState() => _LoanAssignmentScreenState();
}

class _LoanAssignmentScreenState extends State<LoanAssignmentScreen> {
  final _uuid = Uuid();
  final _searchController = TextEditingController();

  Map<String, dynamic>? selectedFarmer;
  List<Map<String, dynamic>> loans = [];
  Map<String, int> loanQuantities = {};
  Map<String, dynamic>? currentUser;

  int todayFarmers = 0;
  int todayAssignments = 0;
  double todayTotal = 0;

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

      final loansData = await db.query('loans');

      // Get today's statistics
      final today = DateTime.now().toIso8601String().split('T')[0];
      final todayLoans = await db.query(
        'farmer_loans',
        where: 'issuedDate LIKE ?',
        whereArgs: ['$today%'],
      );

      final uniqueFarmers = todayLoans.map((l) => l['farmerId']).toSet().length;
      final totalAmount = todayLoans.fold<double>(0, (sum, l) => sum + (l['totalAmount'] as double));

      setState(() {
        currentUser = user;
        loans = loansData;
        loanQuantities = {for (var loan in loansData) loan['id'] as String: 0};
        todayFarmers = uniqueFarmers;
        todayAssignments = todayLoans.length;
        todayTotal = totalAmount;
        isLoading = false;
      });
    } catch (e, stack) {
      ErrorLogger.logError('Error loading loan assignment data: $e', stack);
      setState(() => isLoading = false);
    }
  }

  Future<void> _assignLoans() async {
    if (selectedFarmer == null) return;

    final selectedLoans = loanQuantities.entries
        .where((e) => e.value > 0)
        .toList();

    if (selectedLoans.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select at least one loan')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final db = await DatabaseHelper.instance.database;
      double totalAmount = 0;

      for (final entry in selectedLoans) {
        final loan = loans.firstWhere((l) => l['id'] == entry.key);
        final amount = (loan['price'] as double) * entry.value;
        totalAmount += amount;

        await db.insert('farmer_loans', {
          'id': _uuid.v4(),
          'farmerId': selectedFarmer!['id'],
          'loanId': entry.key,
          'quantity': entry.value,
          'totalAmount': amount,
          'remainingDebt': amount,
          'issuedDate': DateTime.now().toIso8601String(),
          'createdAt': DateTime.now().toIso8601String(),
          'updatedAt': DateTime.now().toIso8601String(),
          'synced': 0,
        });
      }

      // Update farmer debt
      final currentDebt = selectedFarmer!['totalDebt'] as double;
      await db.update(
        'farmers',
        {'totalDebt': currentDebt + totalAmount},
        where: 'id = ?',
        whereArgs: [selectedFarmer!['id']],
      );

      setState(() {
        selectedFarmer = null;
        loanQuantities = {for (var loan in loans) loan['id'] as String: 0};
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Loans assigned successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      _loadData();

    } catch (e, stack) {
      ErrorLogger.logError('Error assigning loans: $e', stack);
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Loan Assignment')),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Statistics
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                StatCard(
                  title: 'Farmers',
                  value: '$todayFarmers',
                  icon: Icons.people,
                  color: Colors.blue,
                ),
                StatCard(
                  title: 'Assignments',
                  value: '$todayAssignments',
                  icon: Icons.assignment,
                  color: Colors.purple,
                ),
                StatCard(
                  title: 'Total',
                  value: '\$${todayTotal.toStringAsFixed(0)}',
                  icon: Icons.attach_money,
                  color: Colors.green,
                ),
              ],
            ),
            SizedBox(height: 24),

            // Farmer search (simplified)
            AppTextField(
              label: 'Search Farmer',
              hint: 'Name or code',
              controller: _searchController,
              prefixIcon: Icon(Icons.search),
            ),

            if (selectedFarmer != null) ...[
              SizedBox(height: 16),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Selected Farmer'),
                    Text('${selectedFarmer!['firstName']} ${selectedFarmer!['lastName']}'),
                    Text('Debt: \$${selectedFarmer!['totalDebt']}'),
                  ],
                ),
              ),
              SizedBox(height: 24),

              // Loan selection
              Text('Select Loans', style: Theme.of(context).textTheme.titleLarge),
              SizedBox(height: 12),
              ...loans.map((loan) {
                final loanId = loan['id'] as String;
                return AppCard(
                  padding: EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(loan['name'] as String, style: TextStyle(fontWeight: FontWeight.bold)),
                            Text('\$${loan['price']} per ${loan['unit']}'),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 100,
                        child: TextField(
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Qty',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (value) {
                            setState(() {
                              loanQuantities[loanId] = int.tryParse(value) ?? 0;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              SizedBox(height: 24),
              AppButton(
                text: 'Assign Loans',
                onPressed: _assignLoans,
                icon: Icons.check,
                backgroundColor: Colors.green,
                width: double.infinity,
              ),
            ],
          ],
        ),
      ),
    );
  }
}