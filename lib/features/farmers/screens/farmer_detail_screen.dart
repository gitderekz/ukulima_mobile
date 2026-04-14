import 'package:flutter/material.dart';
import '../../../core/database/database_helper.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/loading_overlay.dart';

class FarmerDetailScreen extends StatefulWidget {
  final Map<String, dynamic> farmer;

  const FarmerDetailScreen({Key? key, required this.farmer}) : super(key: key);

  @override
  _FarmerDetailScreenState createState() => _FarmerDetailScreenState();
}

class _FarmerDetailScreenState extends State<FarmerDetailScreen> {
  List<Map<String, dynamic>> purchases = [];
  List<Map<String, dynamic>> loans = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadFarmerDetails();
  }

  Future<void> _loadFarmerDetails() async {
    setState(() => isLoading = true);

    try {
      final db = await DatabaseHelper.instance.database;

      // Load purchases
      final purchasesData = await db.query(
        'purchases',
        where: 'farmerId = ?',
        whereArgs: [widget.farmer['id']],
        orderBy: 'purchaseDate DESC',
      );

      // Load farmer loans
      final loansData = await db.query(
        'farmer_loans',
        where: 'farmerId = ?',
        whereArgs: [widget.farmer['id']],
        orderBy: 'issuedDate DESC',
      );

      setState(() {
        purchases = purchasesData;
        loans = loansData;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading farmer details: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.farmer['firstName']} ${widget.farmer['lastName']}'),
      ),
      body: LoadingOverlay(
        isLoading: isLoading,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Farmer Info Card
              AppCard(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: Theme.of(context).primaryColor,
                        child: Text(
                          '${widget.farmer['firstName'][0]}${widget.farmer['lastName'][0]}',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SizedBox(height: 16),
                      Text(
                        '${widget.farmer['firstName']} ${widget.farmer['lastName']}',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Code: ${widget.farmer['code']}',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Phone: ${widget.farmer['phone']}',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      SizedBox(height: 8),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: widget.farmer['totalDebt'] > 0 ? Colors.red[50] : Colors.green[50],
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: widget.farmer['totalDebt'] > 0 ? Colors.red : Colors.green,
                          ),
                        ),
                        child: Text(
                          'Total Debt: \$${widget.farmer['totalDebt'].toStringAsFixed(2)}',
                          style: TextStyle(
                            color: widget.farmer['totalDebt'] > 0 ? Colors.red[900] : Colors.green[900],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 24),

              // Purchase History
              Text(
                'Purchase History',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 12),

              if (purchases.isEmpty)
                AppCard(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: Text('No purchases found'),
                    ),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: purchases.length,
                  itemBuilder: (context, index) {
                    final purchase = purchases[index];
                    return AppCard(
                      padding: EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Receipt: ${purchase['receiptNumber']}',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                purchase['purchaseDate'].toString().split('T')[0],
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          Text('Mass: ${purchase['totalMass']} kg'),
                          Text('Amount: \$${purchase['totalAmount']}'),
                          Text('Amount Paid: \$${purchase['amountPaid']}'),
                          if (purchase['loanDeducted'] > 0)
                            Text(
                              'Loan Deducted: \$${purchase['loanDeducted']}',
                              style: TextStyle(color: Colors.orange),
                            ),
                        ],
                      ),
                    );
                  },
                ),

              SizedBox(height: 24),

              // Loan History
              Text(
                'Loan History',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 12),

              if (loans.isEmpty)
                AppCard(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: Text('No loans found'),
                    ),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: loans.length,
                  itemBuilder: (context, index) {
                    final loan = loans[index];
                    return AppCard(
                      padding: EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Loan #${loan['id']}',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                loan['issuedDate'].toString().split('T')[0],
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          Text('Quantity: ${loan['quantity']}'),
                          Text('Total Amount: \$${loan['totalAmount']}'),
                          Text(
                            'Remaining Debt: \$${loan['remainingDebt']}',
                            style: TextStyle(
                              color: loan['remainingDebt'] > 0 ? Colors.red : Colors.green,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
