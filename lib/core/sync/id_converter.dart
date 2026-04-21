// lib/core/sync/id_converter.dart
class IdConverter {
  static Map<String, dynamic> toGlobalId(
      Map<String, dynamic> localRecord,
      String tableName,
      String deviceId,
      ) {
    final converted = Map<String, dynamic>.from(localRecord);

    // Convert primary key
    if (converted.containsKey('id')) {
      converted['id'] = '${deviceId}-${converted['id']}';
    }

    // Convert foreign keys based on table
    switch (tableName) {
      case 'purchases':
        if (converted.containsKey('farmerId')) {
          converted['farmerId'] = '${deviceId}-${converted['farmerId']}';
        }
        break;

      case 'bales':
        if (converted.containsKey('purchaseId')) {
          converted['purchaseId'] = '${deviceId}-${converted['purchaseId']}';
        }
        break;

      case 'rebales':
      // No FK conversion needed
        break;

      case 'rebale_bales':
        if (converted.containsKey('rebaleId')) {
          converted['rebaleId'] = '${deviceId}-${converted['rebaleId']}';
        }
        if (converted.containsKey('baleId')) {
          converted['baleId'] = '${deviceId}-${converted['baleId']}';
        }
        break;

      case 'transports':
        if (converted.containsKey('rebaleId') && converted['rebaleId'] != null) {
          converted['rebaleId'] = '${deviceId}-${converted['rebaleId']}';
        }
        break;

      case 'transport_rebales':
        if (converted.containsKey('transportId')) {
          converted['transportId'] = '${deviceId}-${converted['transportId']}';
        }
        if (converted.containsKey('rebaleId')) {
          converted['rebaleId'] = '${deviceId}-${converted['rebaleId']}';
        }
        break;

      case 'farmer_loans':
        if (converted.containsKey('farmerId')) {
          converted['farmerId'] = '${deviceId}-${converted['farmerId']}';
        }
        break;

      case 'loan_deductions':
        if (converted.containsKey('purchaseId')) {
          converted['purchaseId'] = '${deviceId}-${converted['purchaseId']}';
        }
        if (converted.containsKey('farmerLoanId')) {
          converted['farmerLoanId'] = '${deviceId}-${converted['farmerLoanId']}';
        }
        break;
    }

    // Add sync metadata
    converted['originalDeviceId'] = deviceId;
    converted['originalLocalId'] = localRecord['id'];
    converted['syncSource'] = 'mobile';

    return converted;
  }

  static Map<String, dynamic> fromGlobalId(
      Map<String, dynamic> serverRecord,
      String deviceId,
      ) {
    final converted = Map<String, dynamic>.from(serverRecord);

    // Extract local ID from global ID
    if (converted.containsKey('id') && converted['id'] is String) {
      final globalId = converted['id'] as String;
      if (globalId.contains('-')) {
        converted['id'] = int.parse(globalId.split('-').last);
      }
    }

    return converted;
  }
}