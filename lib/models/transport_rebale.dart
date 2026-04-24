// lib/models/transport_rebale.dart
class TransportRebale {
  final int? id;
  final int transportId;
  final int rebaleId;
  final DateTime loadedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? syncStatus;
  final String deviceId;
  final String? syncError;

  TransportRebale({
    this.id,
    required this.transportId,
    required this.rebaleId,
    required this.loadedAt,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus,
    required this.deviceId,
    this.syncError,
  });

  factory TransportRebale.fromJson(Map<String, dynamic> json) {
    return TransportRebale(
      id: json['id'] != null
          ? (json['id'] as num).toInt()
          : null,
      transportId: json['transportId'] as int,
      rebaleId: json['rebaleId'] as int,
      loadedAt: json['loadedAt'] != null
          ? DateTime.parse(json['loadedAt'] as String)
          : DateTime.now(),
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
      'transportId': transportId,
      'rebaleId': rebaleId,
      'loadedAt': loadedAt.toIso8601String(),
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