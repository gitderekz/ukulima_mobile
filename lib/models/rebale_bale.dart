// lib/models/rebale_bale.dart
class RebaleBale {
  final int? id;
  final int rebaleId;
  final int baleId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? syncStatus;
  final String deviceId;
  final String? syncError;

  RebaleBale({
    this.id,
    required this.rebaleId,
    required this.baleId,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus,
    required this.deviceId,
    this.syncError,
  });

  factory RebaleBale.fromJson(Map<String, dynamic> json) {
    return RebaleBale(
      id: json['id'] != null
          ? (json['id'] as num).toInt()
          : null,
      rebaleId: json['rebaleId'] as int,
      baleId: json['baleId'] as int,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : DateTime.now(),
      syncStatus: json['syncStatus'] as String?,
      deviceId: json['deviceId'] as String? ?? '',
      syncError: json['syncError'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    final map = {
      'rebaleId': rebaleId,
      'baleId': baleId,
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