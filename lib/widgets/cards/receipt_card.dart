// // lib/widgets/cards/receipt_card.dart
// import 'package:flutter/material.dart';
//
// class ReceiptCard extends StatelessWidget {
//   final String receiptNumber;
//   final String type;
//   final String date;
//   final double amount;
//   final String? farmerName;
//   final VoidCallback onTap;
//
//   const ReceiptCard({
//     super.key,
//     required this.receiptNumber,
//     required this.type,
//     required this.date,
//     required this.amount,
//     this.farmerName,
//     required this.onTap,
//   });
//
//   Color get _typeColor {
//     switch (type.toLowerCase()) {
//       case 'buying':
//         return Colors.green;
//       case 'rebale':
//         return Colors.purple;
//       case 'transport':
//         return Colors.indigo;
//       case 'loan':
//         return Colors.orange;
//       default:
//         return Colors.grey;
//     }
//   }
//
//   IconData get _typeIcon {
//     switch (type.toLowerCase()) {
//       case 'buying':
//         return Icons.shopping_cart;
//       case 'rebale':
//         return Icons.inventory;
//       case 'transport':
//         return Icons.local_shipping;
//       case 'loan':
//         return Icons.account_balance;
//       default:
//         return Icons.receipt;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       elevation: 0,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//         side: BorderSide(color: Colors.grey.shade200),
//       ),
//       child: InkWell(
//         onTap: onTap,
//         borderRadius: BorderRadius.circular(12),
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Row(
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(10),
//                 decoration: BoxDecoration(
//                   color: _typeColor.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: Icon(_typeIcon, color: _typeColor),
//               ),
//               const SizedBox(width: 16),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       receiptNumber,
//                       style: const TextStyle(
//                         fontWeight: FontWeight.bold,
//                         fontSize: 16,
//                       ),
//                     ),
//                     if (farmerName != null)
//                       Text(
//                         farmerName!,
//                         style: TextStyle(
//                           color: Colors.grey.shade600,
//                           fontSize: 14,
//                         ),
//                       ),
//                     Text(
//                       date,
//                       style: TextStyle(
//                         color: Colors.grey.shade500,
//                         fontSize: 12,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.end,
//                 children: [
//                   Text(
//                     'TZS ${amount.toStringAsFixed(0)}',
//                     style: TextStyle(
//                       fontWeight: FontWeight.bold,
//                       color: _typeColor,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 8,
//                       vertical: 2,
//                     ),
//                     decoration: BoxDecoration(
//                       color: _typeColor.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Text(
//                       type,
//                       style: TextStyle(
//                         fontSize: 10,
//                         fontWeight: FontWeight.w500,
//                         color: _typeColor,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
// lib/widgets/cards/receipt_card.dart
// Updated with itemCount parameter

import 'package:flutter/material.dart';

class ReceiptCard extends StatelessWidget {
  final String receiptNumber;
  final String type;
  final String date;
  final double amount;
  final String? farmerName;
  final int? itemCount;
  final VoidCallback onTap;

  const ReceiptCard({
    super.key,
    required this.receiptNumber,
    required this.type,
    required this.date,
    required this.amount,
    this.farmerName,
    this.itemCount,
    required this.onTap,
  });

  Color get _typeColor {
    switch (type.toLowerCase()) {
      case 'buying':
        return Colors.green;
      case 'rebale':
        return Colors.purple;
      case 'transport':
        return Colors.indigo;
      case 'loan':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData get _typeIcon {
    switch (type.toLowerCase()) {
      case 'buying':
        return Icons.shopping_cart;
      case 'rebale':
        return Icons.inventory;
      case 'transport':
        return Icons.local_shipping;
      case 'loan':
        return Icons.account_balance;
      default:
        return Icons.receipt;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _typeColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(_typeIcon, color: _typeColor),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      receiptNumber,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    if (farmerName != null)
                      Text(
                        farmerName!,
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                      ),
                    Row(
                      children: [
                        Text(
                          date,
                          style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                        ),
                        if (itemCount != null && itemCount! > 0) ...[
                          const SizedBox(width: 8),
                          Container(
                            width: 4, height: 4,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade400,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '$itemCount items',
                            style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'TZS ${amount.toStringAsFixed(0)}',
                    style: TextStyle(fontWeight: FontWeight.bold, color: _typeColor),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: _typeColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      type,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: _typeColor,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}