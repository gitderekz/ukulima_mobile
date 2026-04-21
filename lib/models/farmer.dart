// lib/models/farmer.dart
import 'package:ukulima_mobile_v1/models/loan.dart';

class Farmer {
  final int id;
  final String firstName;
  final String lastName;
  final String code;
  final String phone;
  final int locationId;
  final double totalDebt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? syncStatus;
  final String? deviceId;
  final String? syncError;

  Location? location;
  List<FarmerLoan>? farmerLoans;

  Farmer({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.code,
    required this.phone,
    required this.locationId,
    required this.totalDebt,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus,
    this.deviceId,
    this.syncError,
    this.location,
    this.farmerLoans,
  });

  factory Farmer.fromJson(Map<String, dynamic> json) {
    return Farmer(
      // id: json['id'] as int,
      id: (json['id'] as num).toInt(),
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      code: json['code'] as String,
      phone: json['phone'] as String,
      // locationId: json['locationId'] as int,
      locationId: (json['locationId'] as num).toInt(),
      totalDebt: (json['totalDebt'] as num).toDouble(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      syncStatus: json['syncStatus'] as String?,
      deviceId: json['deviceId'] as String?,
      syncError: json['syncError'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'code': code,
      'phone': phone,
      'locationId': locationId,
      'totalDebt': totalDebt,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'syncStatus': syncStatus,
      'deviceId': deviceId,
      'syncError': syncError,
    };
  }

  String get fullName => '$firstName $lastName';
}

class Location {
  final int id;
  final String name;
  final String code;
  final String type;
  final int? parentId;

  Location({
    required this.id,
    required this.name,
    required this.code,
    required this.type,
    this.parentId,
  });

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      id: json['id'] as int,
      name: json['name'] as String,
      code: json['code'] as String,
      type: json['type'] as String,
      parentId: json['parentId'] as int?,
    );
  }
}