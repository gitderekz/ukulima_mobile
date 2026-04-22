// lib/models/rebale.dart
import 'package:ukulima_mobile_v1/models/bale.dart';

class Rebale {
  final int? id;
  final String rebaleTag;
  final String receiptNumber;
  final int cropId;
  final int gradeId;
  final double totalMass;
  final double price;
  final double totalAmount;
  final int warehouseId;
  final int buyerId;
  final String? sourceBaleIds;
  final DateTime rebaleDate;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? syncStatus;
  final String deviceId;
  final String? syncError;

  List<Bale>? bales;

  Rebale({
    this.id,
    required this.rebaleTag,
    required this.receiptNumber,
    required this.cropId,
    required this.gradeId,
    required this.totalMass,
    required this.price,
    required this.totalAmount,
    required this.warehouseId,
    required this.buyerId,
    this.sourceBaleIds,
    required this.rebaleDate,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus,
    required this.deviceId,
    this.syncError,
    this.bales,
  });

  factory Rebale.fromJson(Map<String, dynamic> json) {
    return Rebale(
      id: json['id'] != null
          ? (json['id'] as num).toInt()
          : null,
      rebaleTag: json['rebaleTag'] as String,
      receiptNumber: json['receiptNumber'] as String,
      cropId: json['cropId'] as int,
      gradeId: json['gradeId'] as int,
      totalMass: (json['totalMass'] as num).toDouble(),
      price: (json['price'] as num).toDouble(),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      warehouseId: json['warehouseId'] as int,
      buyerId: json['buyerId'] as int,
      sourceBaleIds: json['sourceBaleIds'] as String?,
      rebaleDate: DateTime.parse(json['rebaleDate'] as String),
      status: json['status'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      syncStatus: json['syncStatus'] as String?,
      deviceId: json['deviceId'] as String,
      syncError: json['syncError'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    final map =  {
      'rebaleTag': rebaleTag,
      'receiptNumber': receiptNumber,
      'cropId': cropId,
      'gradeId': gradeId,
      'totalMass': totalMass,
      'price': price,
      'totalAmount': totalAmount,
      'warehouseId': warehouseId,
      'buyerId': buyerId,
      'sourceBaleIds': sourceBaleIds,
      'rebaleDate': rebaleDate.toIso8601String(),
      'status': status,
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