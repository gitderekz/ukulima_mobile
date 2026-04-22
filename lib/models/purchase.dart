// lib/models/purchase.dart
import 'package:ukulima_mobile_v1/models/bale.dart';
import 'package:ukulima_mobile_v1/models/farmer.dart';

class Purchase {
  final int? id;
  final String receiptNumber;
  final int farmerId;
  final int buyerId;
  final int clerkId;
  final int warehouseId;
  final double totalMass;
  final double totalAmount;
  final double loanDeducted;
  final double amountPaid;
  final DateTime purchaseDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? syncStatus;
  final String deviceId;
  final String? syncError;

  List<Bale>? bales;
  Farmer? farmer;

  Purchase({
    this.id,
    required this.receiptNumber,
    required this.farmerId,
    required this.buyerId,
    required this.clerkId,
    required this.warehouseId,
    required this.totalMass,
    required this.totalAmount,
    required this.loanDeducted,
    required this.amountPaid,
    required this.purchaseDate,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus,
    required this.deviceId,
    this.syncError,
    this.bales,
    this.farmer,
  });

  factory Purchase.fromJson(Map<String, dynamic> json) {
    return Purchase(
      id: json['id'] != null
          ? (json['id'] as num).toInt()
          : null,
      receiptNumber: json['receiptNumber'] as String,
      farmerId: json['farmerId'] as int,
      buyerId: json['buyerId'] as int,
      clerkId: json['clerkId'] as int,
      warehouseId: json['warehouseId'] as int,
      totalMass: (json['totalMass'] as num).toDouble(),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      loanDeducted: (json['loanDeducted'] as num?)?.toDouble() ?? 0,
      amountPaid: (json['amountPaid'] as num).toDouble(),
      purchaseDate: DateTime.parse(json['purchaseDate'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      syncStatus: json['syncStatus'] as String?,
      deviceId: json['deviceId'] as String,
      syncError: json['syncError'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    final map =  {
      'receiptNumber': receiptNumber,
      'farmerId': farmerId,
      'buyerId': buyerId,
      'clerkId': clerkId,
      'warehouseId': warehouseId,
      'totalMass': totalMass,
      'totalAmount': totalAmount,
      'loanDeducted': loanDeducted,
      'amountPaid': amountPaid,
      'purchaseDate': purchaseDate.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'syncStatus': syncStatus,
      'deviceId': deviceId,
      'syncError': syncError,
    };
    if (id != null) {
      map['id'] = id;
    }

    return map;
  }
}