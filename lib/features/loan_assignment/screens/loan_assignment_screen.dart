import 'package:flutter/material.dart';

class LoanAssignmentScreen extends StatelessWidget {
  const LoanAssignmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Loan Assignment'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.attach_money, size: 64, color: Colors.green),
            SizedBox(height: 16),
            Text('Loan Assignment Screen', style: Theme.of(context).textTheme.headlineSmall),
            SizedBox(height: 8),
            Text('Complete loan assignment implementation coming soon'),
          ],
        ),
      ),
    );
  }
}
