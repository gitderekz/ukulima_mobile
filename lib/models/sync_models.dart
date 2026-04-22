// lib/models/sync_models.dart
import 'package:ukulima_mobile_v1/models/bale.dart';
import 'package:ukulima_mobile_v1/models/crop.dart';
import 'package:ukulima_mobile_v1/models/farmer.dart';
import 'package:ukulima_mobile_v1/models/grade.dart';
import 'package:ukulima_mobile_v1/models/loan.dart';
import 'package:ukulima_mobile_v1/models/location.dart';

class SyncDownloadResponse {
  final bool success;
  final SyncDownloadData? data;
  final String? message;

  SyncDownloadResponse({
    required this.success,
    this.data,
    this.message,
  });

  factory SyncDownloadResponse.fromJson(Map<String, dynamic> json) {
    return SyncDownloadResponse(
      success: json['success'] as bool,
      data: json['data'] != null
          ? SyncDownloadData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
      message: json['message'] as String?,
    );
  }
}

class SyncDownloadData {
  final List<Location> locations;
  final List<Warehouse> warehouses;
  final List<Farmer> farmers;
  final List<Crop> crops;
  final List<Grade> grades;
  final List<CropGradePrice> crop_grade_prices;
  final List<FarmerLoan> farmerLoans;

  SyncDownloadData({
    required this.locations,
    required this.warehouses,
    required this.farmers,
    required this.crops,
    required this.grades,
    required this.crop_grade_prices,
    required this.farmerLoans,
  });

  factory SyncDownloadData.fromJson(Map<String, dynamic> json) {
    return SyncDownloadData(
      locations: (json['locations'] as List)
          .map((e) => Location.fromJson(e))
          .toList(),
      warehouses: (json['warehouses'] as List)
          .map((e) => Warehouse.fromJson(e))
          .toList(),
      farmers: (json['farmers'] as List)
          .map((e) => Farmer.fromJson(e))
          .toList(),
      crops: (json['crops'] as List)
          .map((e) => Crop.fromJson(e))
          .toList(),
      grades: (json['grades'] as List)
          .map((e) => Grade.fromJson(e))
          .toList(),
      crop_grade_prices: (json['crop_grade_prices'] as List)
          .map((e) => CropGradePrice.fromJson(e))
          .toList(),
      farmerLoans: (json['farmerLoans'] as List)
          .map((e) => FarmerLoan.fromJson(e))
          .toList(),
    );
  }
}

class SyncUploadResponse {
  final bool success;
  final SyncUploadSummary? summary;
  final String? message;
  final List<SyncError>? errors;

  SyncUploadResponse({
    required this.success,
    this.summary,
    this.message,
    this.errors,
  });

  factory SyncUploadResponse.fromJson(Map<String, dynamic> json) {
    return SyncUploadResponse(
      success: json['success'] as bool,
      summary: json['summary'] != null
          ? SyncUploadSummary.fromJson(json['summary'] as Map<String, dynamic>)
          : null,
      message: json['message'] as String?,
      errors: json['errors'] != null
          ? (json['errors'] as List)
          .map((e) => SyncError.fromJson(e as Map<String, dynamic>))
          .toList()
          : null,
    );
  }
}

class SyncUploadSummary {
  final int purchases;
  final int bales;
  final int rebales;
  final int transports;
  final int farmerLoans;
  final int loanDeductions;
  final int total;

  SyncUploadSummary({
    required this.purchases,
    required this.bales,
    required this.rebales,
    required this.transports,
    required this.farmerLoans,
    required this.loanDeductions,
    required this.total,
  });

  factory SyncUploadSummary.fromJson(Map<String, dynamic> json) {
    return SyncUploadSummary(
      purchases: json['purchases'] as int? ?? 0,
      bales: json['bales'] as int? ?? 0,
      rebales: json['rebales'] as int? ?? 0,
      transports: json['transports'] as int? ?? 0,
      farmerLoans: json['farmerLoans'] as int? ?? 0,
      loanDeductions: json['loanDeductions'] as int? ?? 0,
      total: json['total'] as int? ?? 0,
    );
  }
}

class SyncError {
  final String entity;
  final String error;

  SyncError({
    required this.entity,
    required this.error,
  });

  factory SyncError.fromJson(Map<String, dynamic> json) {
    return SyncError(
      entity: json['entity'] as String,
      error: json['error'] as String,
    );
  }
}

class Warehouse {
  final int id;
  final String name;
  final String code;
  final int locationId;
  final double capacity;
  final double currentStock;

  Warehouse({
    required this.id,
    required this.name,
    required this.code,
    required this.locationId,
    required this.capacity,
    required this.currentStock,
  });

  factory Warehouse.fromJson(Map<String, dynamic> json) {
    return Warehouse(
      id: json['id'] as int,
      name: json['name'] as String,
      code: json['code'] as String,
      locationId: json['locationId'] as int,
      capacity: (json['capacity'] as num).toDouble(),
      currentStock: (json['currentStock'] as num).toDouble(),
    );
  }
}

class CropGradePrice {
  final int id;
  final int cropId;
  final int gradeId;
  final double price;
  final DateTime effectiveDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  CropGradePrice({
    required this.id,
    required this.cropId,
    required this.gradeId,
    required this.price,
    required this.effectiveDate,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CropGradePrice.fromJson(Map<String, dynamic> json) {
    return CropGradePrice(
      id: json['id'] as int,
      cropId: json['cropId'] as int,
      gradeId: json['gradeId'] as int,
      price: (json['price'] as num).toDouble(),
      effectiveDate: DateTime.parse(json['effectiveDate'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
}