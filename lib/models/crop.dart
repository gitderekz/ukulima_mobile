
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
