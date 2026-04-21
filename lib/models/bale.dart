// lib/models/bale.dart
import 'package:ukulima_mobile_v1/config/app_config.dart';

class Bale {
  final int id;
  final String baleTag;
  final int purchaseId;
  final int cropId;
  final int gradeId;
  final double mass;
  final double price;
  final double totalAmount;
  final int warehouseId;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? syncStatus;
  final String deviceId;
  final String? syncError;

  Crop? crop;
  Grade? grade;

  Bale({
    required this.id,
    required this.baleTag,
    required this.purchaseId,
    required this.cropId,
    required this.gradeId,
    required this.mass,
    required this.price,
    required this.totalAmount,
    required this.warehouseId,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus,
    required this.deviceId,
    this.syncError,
    this.crop,
    this.grade,
  });

  factory Bale.fromJson(Map<String, dynamic> json) {
    return Bale(
      id: json['id'] as int? ?? 0,
      baleTag: json['baleTag'] as String,
      purchaseId: json['purchaseId'] as int,
      cropId: json['cropId'] as int,
      gradeId: json['gradeId'] as int,
      mass: (json['mass'] as num).toDouble(),
      price: (json['price'] as num).toDouble(),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      warehouseId: json['warehouseId'] as int,
      status: json['status'] as String,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : DateTime.now(),
      syncStatus: json['syncStatus'] as String?,
      deviceId: json['deviceId'] as String? ?? AppConfig.deviceId,
      syncError: json['syncError'] as String?,
    );
  }


  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'baleTag': baleTag,
      'purchaseId': purchaseId,
      'cropId': cropId,
      'gradeId': gradeId,
      'mass': mass,
      'price': price,
      'totalAmount': totalAmount,
      'warehouseId': warehouseId,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'syncStatus': syncStatus,
      'deviceId': deviceId,
      'syncError': syncError,
    };
  }
}

class Crop {
  final int id;
  final String name;
  final String code;
  final String? description;

  Crop({
    required this.id,
    required this.name,
    required this.code,
    this.description,
  });

  factory Crop.fromJson(Map<String, dynamic> json) {
    return Crop(
      id: json['id'] as int,
      name: json['name'] as String,
      code: json['code'] as String,
      description: json['description'] as String?,
    );
  }
}

class Grade {
  final int id;
  final String name;
  final String code;
  final String? description;

  Grade({
    required this.id,
    required this.name,
    required this.code,
    this.description,
  });

  factory Grade.fromJson(Map<String, dynamic> json) {
    return Grade(
      id: json['id'] as int,
      name: json['name'] as String,
      code: json['code'] as String,
      description: json['description'] as String?,
    );
  }
}