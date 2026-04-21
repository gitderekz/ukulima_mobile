// lib/models/user.dart
class User {
  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String username;
  final String phone;
  final String role;
  final int roleId;
  final String code;
  final int? locationId;
  final int? warehouseId;
  final bool isActive;
  final bool isLoggedIn;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.username,
    required this.phone,
    required this.role,
    required this.roleId,
    required this.code,
    this.locationId,
    this.warehouseId,
    required this.isActive,
    this.isLoggedIn = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      email: json['email'] as String,
      username: json['username'] as String,
      phone: json['phone'] as String,
      role: json['role'] as String,
      roleId: json['roleId'] as int,
      code: json['code'] as String,
      locationId: json['locationId'] as int?,
      warehouseId: json['warehouseId'] as int?,
      isActive: json['isActive'] == 1 || json['isActive'] == true,
      isLoggedIn: json['isLoggedIn'] == 1 || json['isLoggedIn'] == true,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'username': username,
      'phone': phone,
      'role': role,
      'roleId': roleId,
      'code': code,
      'locationId': locationId,
      'warehouseId': warehouseId,
      'isActive': isActive ? 1 : 0,
      'isLoggedIn': isLoggedIn ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  User copyWith({
    int? id,
    String? firstName,
    String? lastName,
    String? email,
    String? username,
    String? phone,
    String? role,
    int? roleId,
    String? code,
    int? locationId,
    int? warehouseId,
    bool? isActive,
    bool? isLoggedIn,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      username: username ?? this.username,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      roleId: roleId ?? this.roleId,
      code: code ?? this.code,
      locationId: locationId ?? this.locationId,
      warehouseId: warehouseId ?? this.warehouseId,
      isActive: isActive ?? this.isActive,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get fullName => '$firstName $lastName';
}