// lib/models/farmer.dart
import 'package:ukulima_mobile_v1/models/loan.dart';

// class Farmer {
//   final int id;
//   final String firstName;
//   final String lastName;
//   final String code;
//   final String phone;
//   final int locationId;
//   final double totalDebt;
//   final DateTime createdAt;
//   final DateTime updatedAt;
//   final String? syncStatus;
//   final String? deviceId;
//   final String? syncError;
//
//   Location? location;
//   List<FarmerLoan>? farmerLoans;
//
//   Farmer({
//     required this.id,
//     required this.firstName,
//     required this.lastName,
//     required this.code,
//     required this.phone,
//     required this.locationId,
//     required this.totalDebt,
//     required this.createdAt,
//     required this.updatedAt,
//     this.syncStatus,
//     this.deviceId,
//     this.syncError,
//     this.location,
//     this.farmerLoans,
//   });
//
//   factory Farmer.fromJson(Map<String, dynamic> json) {
//     return Farmer(
//       // id: json['id'] as int,
//       id: (json['id'] as num).toInt(),
//       firstName: json['firstName'] as String,
//       lastName: json['lastName'] as String,
//       code: json['code'] as String,
//       phone: json['phone'] as String,
//       // locationId: json['locationId'] as int,
//       locationId: (json['locationId'] as num).toInt(),
//       totalDebt: (json['totalDebt'] as num).toDouble(),
//       createdAt: DateTime.parse(json['createdAt'] as String),
//       updatedAt: DateTime.parse(json['updatedAt'] as String),
//       syncStatus: json['syncStatus'] as String?,
//       deviceId: json['deviceId'] as String?,
//       syncError: json['syncError'] as String?,
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'firstName': firstName,
//       'lastName': lastName,
//       'code': code,
//       'phone': phone,
//       'locationId': locationId,
//       'totalDebt': totalDebt,
//       'createdAt': createdAt.toIso8601String(),
//       'updatedAt': updatedAt.toIso8601String(),
//       'syncStatus': syncStatus,
//       'deviceId': deviceId,
//       'syncError': syncError,
//     };
//   }
//
//   String get fullName => '$firstName $lastName';
// }
// lib/models/farmer.dart

import 'package:ukulima_mobile_v1/models/loan.dart';
import 'package:ukulima_mobile_v1/models/location.dart';

class Farmer {
  final int? id;
  final String firstName;
  final String lastName;
  final String code;
  final String phone;

  final int locationId;
  final int? cppId;          // NEW
  final int? extensionId;    // NEW

  final double totalDebt;

  final DateTime createdAt;
  final DateTime updatedAt;

  final String? syncStatus;
  final String? deviceId;
  final String? syncError;

  final String? originalDeviceId;   // NEW
  final int? originalLocalId;       // NEW
  final String? syncSource;         // NEW
  final DateTime? syncedAt;         // NEW

  Location? location;
  Location? cpp;            // optional relation
  Location? extension;      // optional relation

  List<FarmerLoan>? farmerLoans;

  Farmer({
    this.id,
    required this.firstName,
    required this.lastName,
    required this.code,
    required this.phone,
    required this.locationId,

    this.cppId,
    this.extensionId,

    required this.totalDebt,
    required this.createdAt,
    required this.updatedAt,

    this.syncStatus,
    this.deviceId,
    this.syncError,

    this.originalDeviceId,
    this.originalLocalId,
    this.syncSource,
    this.syncedAt,

    this.location,
    this.cpp,
    this.extension,
    this.farmerLoans,
  });

  factory Farmer.fromJson(Map<String, dynamic> json) {
    return Farmer(
      id: json['id'] != null
          ? (json['id'] as num).toInt()
          : null,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      code: json['code'] as String,
      phone: json['phone'] as String,

      locationId: (json['locationId'] as num).toInt(),

      cppId: json['cppId'] != null
          ? (json['cppId'] as num).toInt()
          : null,

      extensionId: json['extensionId'] != null
          ? (json['extensionId'] as num).toInt()
          : null,

      totalDebt: (json['totalDebt'] as num).toDouble(),

      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),

      syncStatus: json['syncStatus'] as String?,
      deviceId: json['deviceId'] as String?,
      syncError: json['syncError'] as String?,

      originalDeviceId: json['originalDeviceId'] as String?,
      originalLocalId: json['originalLocalId'] != null
          ? (json['originalLocalId'] as num).toInt()
          : null,

      syncSource: json['syncSource'] as String?,

      syncedAt: json['syncedAt'] != null
          ? DateTime.parse(json['syncedAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final map =  {
      'firstName': firstName,
      'lastName': lastName,
      'code': code,
      'phone': phone,

      'locationId': locationId,
      'cppId': cppId,
      'extensionId': extensionId,

      'totalDebt': totalDebt,

      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),

      'syncStatus': syncStatus,
      'deviceId': deviceId,
      'syncError': syncError,

      'originalDeviceId': originalDeviceId,
      'originalLocalId': originalLocalId,
      'syncSource': syncSource,

      'syncedAt': syncedAt?.toIso8601String(),
    };
    if (id != null) {
      map['id'] = id;
    }

    return map;
  }

  String get fullName => '$firstName $lastName';
}