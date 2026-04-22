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