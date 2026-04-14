import 'package:flutter/material.dart';

class BuyingScreen extends StatelessWidget {
  const BuyingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Buying'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_cart, size: 64, color: Colors.blue),
            SizedBox(height: 16),
            Text('Buying Screen', style: Theme.of(context).textTheme.headlineSmall),
            SizedBox(height: 8),
            Text('Complete buying implementation coming soon'),
          ],
        ),
      ),
    );
  }
}
