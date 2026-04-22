
// lib/models/loan_deduction.dart
import 'package:ukulima_mobile_v1/config/app_config.dart';

class LoanDeduction {
  final int? id;
  final int purchaseId;
  final int farmerLoanId;
  final double deductedAmount;
  final DateTime deductionDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? syncStatus;
  final String deviceId;
  final String? syncError;

  LoanDeduction({
    this.id,
    required this.purchaseId,
    required this.farmerLoanId,
    required this.deductedAmount,
    required this.deductionDate,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus,
    required this.deviceId,
    this.syncError,
  });

  factory LoanDeduction.fromJson(Map<String, dynamic> json) {
    return LoanDeduction(
      id: json['id'] as int?,
      purchaseId: json['purchaseId'] as int,
      farmerLoanId: json['farmerLoanId'] as int,
      deductedAmount: (json['deductedAmount'] as num).toDouble(),
      deductionDate: json['deductionDate'] != null
          ? DateTime.parse(json['deductionDate'] as String)
          : DateTime.now(),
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
      if (id != null) 'id': id,
      'purchaseId': purchaseId,
      'farmerLoanId': farmerLoanId,
      'deductedAmount': deductedAmount,
      'deductionDate': deductionDate.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'syncStatus': syncStatus,
      'deviceId': deviceId,
      'syncError': syncError,
    };
  }
}