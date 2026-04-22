// lib/models/transport.dart
import 'package:ukulima_mobile_v1/models/rebale.dart';

class Transport {
  final int? id;
  final String receiptNumber;
  final int? rebaleId;
  final String driverName;
  final String driverPhone;
  final String truckPlate1;
  final String? truckPlate2;
  final double totalMass;
  final double totalAmount;
  final int buyerId;
  final int warehouseId;
  final int originLocationId;
  final int destinationLocationId;
  final String status;
  final DateTime transportDate;
  final DateTime? arrivalDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? syncStatus;
  final String deviceId;
  final String? syncError;

  List<Rebale>? rebales;

  Transport({
    this.id,
    required this.receiptNumber,
    this.rebaleId,
    required this.driverName,
    required this.driverPhone,
    required this.truckPlate1,
    this.truckPlate2,
    required this.totalMass,
    required this.totalAmount,
    required this.buyerId,
    required this.warehouseId,
    required this.originLocationId,
    required this.destinationLocationId,
    required this.status,
    required this.transportDate,
    this.arrivalDate,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus,
    required this.deviceId,
    this.syncError,
    this.rebales,
  });

  factory Transport.fromJson(Map<String, dynamic> json) {
    return Transport(
      id: json['id'] != null
          ? (json['id'] as num).toInt()
          : null,
      receiptNumber: json['receiptNumber'] as String,
      rebaleId: json['rebaleId'] as int?,
      driverName: json['driverName'] as String,
      driverPhone: json['driverPhone'] as String,
      truckPlate1: json['truckPlate1'] as String,
      truckPlate2: json['truckPlate2'] as String?,
      totalMass: (json['totalMass'] as num).toDouble(),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      buyerId: json['buyerId'] as int,
      warehouseId: json['warehouseId'] as int,
      originLocationId: json['originLocationId'] as int,
      destinationLocationId: json['destinationLocationId'] as int,
      status: json['status'] as String,
      transportDate: DateTime.parse(json['transportDate'] as String),
      arrivalDate: json['arrivalDate'] != null
          ? DateTime.parse(json['arrivalDate'] as String)
          : null,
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
      'rebaleId': rebaleId,
      'driverName': driverName,
      'driverPhone': driverPhone,
      'truckPlate1': truckPlate1,
      'truckPlate2': truckPlate2,
      'totalMass': totalMass,
      'totalAmount': totalAmount,
      'buyerId': buyerId,
      'warehouseId': warehouseId,
      'originLocationId': originLocationId,
      'destinationLocationId': destinationLocationId,
      'status': status,
      'transportDate': transportDate.toIso8601String(),
      'arrivalDate': arrivalDate?.toIso8601String(),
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