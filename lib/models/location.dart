// lib/models/location.dart
class Location {
  final int? id;
  final String name;
  final String code;
  final String type;
  final int? parentId;
  final DateTime createdAt;
  final DateTime updatedAt;

  Location({
    this.id,
    required this.name,
    required this.code,
    required this.type,
    this.parentId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      id: json['id'] != null
          ? (json['id'] as num).toInt()
          : null,
      name: json['name'] as String,
      code: json['code'] as String,
      type: json['type'] as String,
      parentId: json['parentId'] as int?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    final map =  {
      'name': name,
      'code': code,
      'type': type,
      'parentId': parentId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
    if (id != null) {
      map['id'] = id;
    }

    return map;
  }
}