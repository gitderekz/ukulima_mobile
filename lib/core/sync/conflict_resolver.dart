// lib/core/sync/conflict_resolver.dart
class ConflictResolver {
  static ConflictResolution resolve({
    required Map<String, dynamic> localRecord,
    required Map<String, dynamic> serverRecord,
    ConflictStrategy strategy = ConflictStrategy.serverWins,
  }) {
    switch (strategy) {
      case ConflictStrategy.serverWins:
        return ConflictResolution(
          resolvedData: serverRecord,
          strategy: strategy,
          reason: 'Server version takes precedence',
        );

      case ConflictStrategy.clientWins:
        return ConflictResolution(
          resolvedData: localRecord,
          strategy: strategy,
          reason: 'Client version takes precedence',
        );

      case ConflictStrategy.newestWins:
        final localUpdated = DateTime.parse(localRecord['updatedAt'] as String);
        final serverUpdated = DateTime.parse(serverRecord['updatedAt'] as String);

        if (localUpdated.isAfter(serverUpdated)) {
          return ConflictResolution(
            resolvedData: localRecord,
            strategy: strategy,
            reason: 'Local version is newer',
          );
        } else {
          return ConflictResolution(
            resolvedData: serverRecord,
            strategy: strategy,
            reason: 'Server version is newer',
          );
        }

      case ConflictStrategy.merge:
        final merged = _mergeRecords(localRecord, serverRecord);
        return ConflictResolution(
          resolvedData: merged,
          strategy: strategy,
          reason: 'Records merged',
        );

      case ConflictStrategy.manual:
        return ConflictResolution(
          resolvedData: null,
          strategy: strategy,
          reason: 'Manual resolution required',
          requiresManualResolution: true,
          localRecord: localRecord,
          serverRecord: serverRecord,
        );
    }
  }

  static Map<String, dynamic> _mergeRecords(
      Map<String, dynamic> local,
      Map<String, dynamic> server,
      ) {
    final merged = <String, dynamic>{};

    // Start with server data
    merged.addAll(server);

    // Override with local non-null values
    local.forEach((key, value) {
      if (value != null && !_isSystemField(key)) {
        merged[key] = value;
      }
    });

    // Use the latest updatedAt
    final localUpdated = DateTime.parse(local['updatedAt'] as String);
    final serverUpdated = DateTime.parse(server['updatedAt'] as String);
    merged['updatedAt'] = localUpdated.isAfter(serverUpdated)
        ? local['updatedAt']
        : server['updatedAt'];

    return merged;
  }

  static bool _isSystemField(String field) {
    return ['id', 'createdAt', 'syncStatus', 'deviceId'].contains(field);
  }

  static bool hasConflict(
      Map<String, dynamic> local,
      Map<String, dynamic> server,
      ) {
    final localHash = _calculateHash(local);
    final serverHash = _calculateHash(server);
    return localHash != serverHash;
  }

  static int _calculateHash(Map<String, dynamic> record) {
    final fieldsToHash = record.keys
        .where((key) => !_isSystemField(key))
        .map((key) => '$key:${record[key]}')
        .join('|');
    return fieldsToHash.hashCode;
  }
}

enum ConflictStrategy {
  serverWins,
  clientWins,
  newestWins,
  merge,
  manual,
}

class ConflictResolution {
  final Map<String, dynamic>? resolvedData;
  final ConflictStrategy strategy;
  final String reason;
  final bool requiresManualResolution;
  final Map<String, dynamic>? localRecord;
  final Map<String, dynamic>? serverRecord;

  ConflictResolution({
    this.resolvedData,
    required this.strategy,
    required this.reason,
    this.requiresManualResolution = false,
    this.localRecord,
    this.serverRecord,
  });
}