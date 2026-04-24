// // lib/core/sync/id_converter.dart
// class IdConverter {
//   static Map<String, dynamic> toGlobalId(
//       Map<String, dynamic> localRecord,
//       String tableName,
//       String deviceId,
//       ) {
//     final converted = Map<String, dynamic>.from(localRecord);
//
//     // Convert primary key
//     if (converted.containsKey('id')) {
//       converted['id'] = '${deviceId}-${converted['id']}';
//     }
//     // Add sync metadata
//     converted['originalDeviceId'] = deviceId;
//     converted['originalLocalId'] = localRecord['id'];
//     converted['syncSource'] = 'mobile';
//
//     // Convert foreign keys based on table
//     switch (tableName) {
//       case 'purchases':
//         // if (converted.containsKey('farmerId')) {
//         //   converted['farmerId'] = '${deviceId}-${converted['farmerId']}';
//         // }
//         break;
//
//       case 'bales':
//         if (converted.containsKey('purchaseId')) {
//           converted['purchaseId'] = '${deviceId}-${converted['purchaseId']}';
//         }
//         break;
//
//       case 'rebales':
//       // No FK conversion needed
//         break;
//
//       case 'rebale_bales':
//       // Format: "rebaleId-baleId" as composite ID
//         if (!converted.containsKey('id') || converted['id'] == null) {
//           converted['id'] = '${deviceId}-${converted['rebaleId']}-${converted['baleId']}';
//         }
//         if (converted.containsKey('rebaleId')) {
//           converted['rebaleId'] = '${deviceId}-${converted['rebaleId']}';
//         }
//         if (converted.containsKey('baleId')) {
//           converted['baleId'] = '${deviceId}-${converted['baleId']}';
//         }
//         break;
//
//       case 'transports':
//         if (converted.containsKey('rebaleId') && converted['rebaleId'] != null) {
//           converted['rebaleId'] = '${deviceId}-${converted['rebaleId']}';
//         }
//         break;
//
//       case 'transport_rebales':
//       // Format: "rebaleId-baleId" as composite ID
//         if (!converted.containsKey('id') || converted['id'] == null) {
//           converted['id'] = '${deviceId}-${converted['rebaleId']}-${converted['baleId']}';
//         }
//         if (converted.containsKey('transportId')) {
//           converted['transportId'] = '${deviceId}-${converted['transportId']}';
//         }
//         if (converted.containsKey('rebaleId')) {
//           converted['rebaleId'] = '${deviceId}-${converted['rebaleId']}';
//         }
//         break;
//
//       case 'farmer_loans':
//       // 🔥 FIX: farmerId should remain as INTEGER (server reference)
//       // Only the loan's own ID gets prefixed
//         if (converted.containsKey('farmerId')) {
//           // Extract the local farmer ID if it was stored as a global ID
//           final farmerId = converted['farmerId'];
//           if (farmerId is String && farmerId.contains('-')) {
//             // This was incorrectly prefixed - extract the local part
//             final parts = farmerId.split('-');
//             converted['farmerId'] = int.tryParse(parts.last) ?? farmerId;
//           }
//           // If it's already an int, leave it as is
//         }
//         break;
//
//       case 'loan_deductions':
//         if (converted.containsKey('purchaseId')) {
//           converted['purchaseId'] = '${deviceId}-${converted['purchaseId']}';
//         }
//         if (converted.containsKey('farmerLoanId')) {
//           converted['farmerLoanId'] = '${deviceId}-${converted['farmerLoanId']}';
//         }
//         break;
//     }
//
//     // Add sync metadata
//     converted['originalDeviceId'] = deviceId;
//     converted['originalLocalId'] = localRecord['id'];
//     converted['syncSource'] = 'mobile';
//
//     return converted;
//   }
//
//   static Map<String, dynamic> fromGlobalId(
//       Map<String, dynamic> serverRecord,
//       String deviceId,
//       ) {
//     final converted = Map<String, dynamic>.from(serverRecord);
//
//     // Extract local ID from global ID
//     if (converted.containsKey('id') && converted['id'] is String) {
//       final globalId = converted['id'] as String;
//       if (globalId.contains('-')) {
//         converted['id'] = int.parse(globalId.split('-').last);
//       }
//     }
//
//     return converted;
//   }
// }
// lib/core/sync/id_converter.dart
class IdConverter {
  static Map<String, dynamic> toGlobalId(
      Map<String, dynamic> localRecord,
      String tableName,
      String deviceId,
      ) {
    final converted = Map<String, dynamic>.from(localRecord);

    // 🔥 FIX: Only convert ID if it exists and is not null
    if (converted.containsKey('id') && converted['id'] != null) {
      converted['id'] = '${deviceId}-${converted['id']}';
    }

    // Convert foreign keys based on table
    switch (tableName) {
      case 'purchases':
      // farmerId stays as-is (server reference)
        break;

      case 'bales':
        if (converted.containsKey('purchaseId') && converted['purchaseId'] != null) {
          converted['purchaseId'] = '${deviceId}-${converted['purchaseId']}';
        }
        break;

      case 'rebales':
      // No FK conversion needed
        break;

      case 'rebale_bales':
        if (converted.containsKey('rebaleId') && converted['rebaleId'] != null) {
          converted['rebaleId'] = '${deviceId}-${converted['rebaleId']}';
        }
        if (converted.containsKey('baleId') && converted['baleId'] != null) {
          converted['baleId'] = '${deviceId}-${converted['baleId']}';
        }
        break;

      case 'transports':
        if (converted.containsKey('rebaleId') && converted['rebaleId'] != null) {
          converted['rebaleId'] = '${deviceId}-${converted['rebaleId']}';
        }
        break;

      case 'transport_rebales':
        if (converted.containsKey('transportId') && converted['transportId'] != null) {
          converted['transportId'] = '${deviceId}-${converted['transportId']}';
        }
        if (converted.containsKey('rebaleId') && converted['rebaleId'] != null) {
          converted['rebaleId'] = '${deviceId}-${converted['rebaleId']}';
        }
        break;

      case 'farmer_loans':
      // farmerId stays as-is (server reference)
        break;

      case 'loan_deductions':
        if (converted.containsKey('purchaseId') && converted['purchaseId'] != null) {
          converted['purchaseId'] = '${deviceId}-${converted['purchaseId']}';
        }
        if (converted.containsKey('farmerLoanId') && converted['farmerLoanId'] != null) {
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
        final parts = globalId.split('-');
        converted['id'] = int.tryParse(parts.last) ?? converted['id'];
      }
    }

    return converted;
  }
}