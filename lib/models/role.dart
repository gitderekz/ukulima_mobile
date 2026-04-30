import 'dart:convert';

class Role {
  final int id;
  final String name;
  final String code;
  final String? description;
  final String permissions;
  final int isActive;
  final String createdAt;
  final String updatedAt;

  Role.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        name = json['name'],
        code = json['code'],
        description = json['description'],
        permissions = json['permissions'] is String
            ? json['permissions']
            : jsonEncode(json['permissions'] ?? []),
        isActive = json['isActive'] == true ? 1 : 0,
        createdAt = json['createdAt'],
        updatedAt = json['updatedAt'];

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'code': code,
    'description': description,
    'permissions': permissions,
    'isActive': isActive,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
  };
}