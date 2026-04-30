// lib/models/loan.dart
class Loan {
  final int? id;
  final String name;
  final String type;
  final double price;
  final String unit;
  final String? description;
  final DateTime createdAt;
  final DateTime updatedAt;

  Loan({
    this.id,
    required this.name,
    required this.type,
    required this.price,
    required this.unit,
    this.description,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Loan.fromJson(Map<String, dynamic> json) {
    return Loan(
      id: json['id'] != null
          ? (json['id'] as num).toInt()
          : null,
      name: json['name'] as String,
      type: json['type'] as String,
      price: (json['price'] as num).toDouble(),
      unit: json['unit'] as String,
      description: json['description'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'price': price,
      'unit': unit,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

class FarmerLoan {
  final int id;
  final int farmerId;
  final int officerId;
  final int loanId;
  final double quantity;
  final double totalAmount;
  final double remainingDebt;
  final DateTime issuedDate;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? syncStatus;
  final String deviceId;
  final String? syncError;

  Loan? loan;

  FarmerLoan({
    required this.id,
    required this.farmerId,
    required this.officerId,
    required this.loanId,
    required this.quantity,
    required this.totalAmount,
    required this.remainingDebt,
    required this.issuedDate,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus,
    required this.deviceId,
    this.syncError,
    this.loan,
  });

  factory FarmerLoan.fromJson(Map<String, dynamic> json) {
    return FarmerLoan(
      id: json['id'] as int,
      farmerId: json['farmerId'] as int,
      officerId: json['officerId'] as int,
      loanId: json['loanId'] as int,
      quantity: (json['quantity'] as num).toDouble(),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      remainingDebt: (json['remainingDebt'] as num).toDouble(),
      issuedDate: DateTime.parse(json['issuedDate'] as String),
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
      'farmerId': farmerId,
      'officerId': officerId,
      'loanId': loanId,
      'quantity': quantity,
      'totalAmount': totalAmount,
      'remainingDebt': remainingDebt,
      'issuedDate': issuedDate.toIso8601String(),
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