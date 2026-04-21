// lib/core/database/migrations/schema_migrations.dart
import 'package:ukulima_mobile_v1/core/database/tables/operational_tables.dart';
import 'package:ukulima_mobile_v1/core/database/tables/reference_tables.dart';

class SchemaMigrations {
  static final List<Migration> migrations = [
    Migration(
      version: 1,
      description: 'Initial schema with sync support',
      up: [
        ReferenceTables.createLocations,
        ReferenceTables.createWarehouses,
        ReferenceTables.createRoles,
        ReferenceTables.createUsers,
        ReferenceTables.createCrops,
        ReferenceTables.createGrades,
        ReferenceTables.createCropGradePrices,
        ReferenceTables.createLoans,
        ReferenceTables.createSettings,
        OperationalTables.createFarmers,
        OperationalTables.createFarmerLoans,
        OperationalTables.createPurchases,
        OperationalTables.createBales,
        OperationalTables.createRebales,
        OperationalTables.createRebaleBales,
        OperationalTables.createTransports,
        OperationalTables.createTransportRebales,
        OperationalTables.createLoanDeductions,
      ],
      down: [
        'DROP TABLE IF EXISTS loan_deductions',
        'DROP TABLE IF EXISTS transport_rebales',
        'DROP TABLE IF EXISTS transports',
        'DROP TABLE IF EXISTS rebale_bales',
        'DROP TABLE IF EXISTS rebales',
        'DROP TABLE IF EXISTS bales',
        'DROP TABLE IF EXISTS purchases',
        'DROP TABLE IF EXISTS farmer_loans',
        'DROP TABLE IF EXISTS farmers',
        'DROP TABLE IF EXISTS settings',
        'DROP TABLE IF EXISTS loans',
        'DROP TABLE IF EXISTS crop_grade_prices',
        'DROP TABLE IF EXISTS grades',
        'DROP TABLE IF EXISTS crops',
        'DROP TABLE IF EXISTS users',
        'DROP TABLE IF EXISTS roles',
        'DROP TABLE IF EXISTS warehouses',
        'DROP TABLE IF EXISTS locations',
      ],
    ),
  ];
}

class Migration {
  final int version;
  final String description;
  final List<String> up;
  final List<String> down;

  Migration({
    required this.version,
    required this.description,
    required this.up,
    required this.down,
  });
}