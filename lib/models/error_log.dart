// lib/models/error_log.dart
class ErrorLog {
  final int? id;
  final String error;
  final String stackTrace;
  final String screen;
  final String action;
  final DateTime timestamp;
  final String deviceId;
  final String appVersion;

  ErrorLog({
    this.id,
    required this.error,
    required this.stackTrace,
    required this.screen,
    required this.action,
    required this.timestamp,
    required this.deviceId,
    required this.appVersion,
  });

  factory ErrorLog.fromJson(Map<String, dynamic> json) {
    return ErrorLog(
      id: json['id'] != null
          ? (json['id'] as num).toInt()
          : null,
      error: json['error'] as String,
      stackTrace: json['stackTrace'] as String? ?? '',
      screen: json['screen'] as String? ?? 'Unknown',
      action: json['action'] as String? ?? 'Unknown',
      timestamp: DateTime.parse(json['timestamp'] as String),
      deviceId: json['deviceId'] as String? ?? '',
      appVersion: json['appVersion'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'error': error,
      'stackTrace': stackTrace,
      'screen': screen,
      'action': action,
      'timestamp': timestamp.toIso8601String(),
      'deviceId': deviceId,
      'appVersion': appVersion,
    };
  }

  String get formattedTime {
    return '${timestamp.day}/${timestamp.month}/${timestamp.year} ${timestamp.hour}:${timestamp.minute}:${timestamp.second}';
  }
}