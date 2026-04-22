// lib/core/database/app_database.dart
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:ukulima_mobile_v1/config/app_config.dart';
import 'tables/reference_tables.dart';
import 'tables/operational_tables.dart';

class AppDatabase {
  static final AppDatabase _instance = AppDatabase._internal();
  factory AppDatabase() => _instance;
  AppDatabase._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    SharedPreferences sp = await SharedPreferences.getInstance();
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConfig.databaseName);
    print('Database path: $path');
    // SET DATABASE PATH TO SHARED PREFERENCES
    await sp.setString(AppConfig.DB_PATH, path);
    // Instructions on how to access the database path from other parts of the app:
    // 1. Import SharedPreferences and AppConfig:
    //    import 'package:shared_preferences/shared_preferences.dart';
    //    import 'package:ukulima_mobile_v1/config/app_config.dart';
    // 2. Create a method to retrieve the database path:
    //    Future<String?> getDatabasePath() async {
    //      SharedPreferences sp = await SharedPreferences.getInstance();
    //      return sp.getString(AppConfig.DB_PATH);
    //    }

    return await openDatabase(
      path,
      version: AppConfig.databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      singleInstance: true,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('PRAGMA foreign_keys = ON');

    // Create reference tables
    await db.execute(ReferenceTables.createLocations);
    await db.execute(ReferenceTables.createWarehouses);
    await db.execute(ReferenceTables.createRoles);
    await db.execute(ReferenceTables.createUsers);
    await db.execute(ReferenceTables.createCrops);
    await db.execute(ReferenceTables.createGrades);
    await db.execute(ReferenceTables.createCropGradePrices);
    await db.execute(ReferenceTables.createLoans);
    await db.execute(ReferenceTables.createSettings);

    // Create operational tables with sync tracking
    await db.execute(OperationalTables.createFarmers);
    await db.execute(OperationalTables.createFarmerLoans);
    await db.execute(OperationalTables.createPurchases);
    await db.execute(OperationalTables.createBales);
    await db.execute(OperationalTables.createRebales);
    await db.execute(OperationalTables.createRebaleBales);
    await db.execute(OperationalTables.createTransports);
    await db.execute(OperationalTables.createTransportRebales);
    await db.execute(OperationalTables.createLoanDeductions);
    await db.execute(OperationalTables.createErrorLogs);

    // Create sync queue table
    await db.execute('''
      CREATE TABLE sync_queue (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        table_name TEXT NOT NULL,
        record_id TEXT NOT NULL,
        operation TEXT NOT NULL,
        data TEXT NOT NULL,
        status TEXT DEFAULT 'pending',
        attempts INTEGER DEFAULT 0,
        error TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Create indexes
    await _createIndexes(db);
  }

  Future<void> _createIndexes(Database db) async {
    final indexes = [
      'CREATE INDEX idx_purchases_sync ON purchases(syncStatus)',
      'CREATE INDEX idx_bales_sync ON bales(syncStatus)',
      'CREATE INDEX idx_rebales_sync ON rebales(syncStatus)',
      'CREATE INDEX idx_transports_sync ON transports(syncStatus)',
      'CREATE INDEX idx_farmers_sync ON farmers(syncStatus)',
      'CREATE INDEX idx_sync_queue_status ON sync_queue(status)',
    ];

    for (final index in indexes) {
      await db.execute(index);
    }
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle migrations
  }

  // Database management methods
  Future<void> clearAllTables() async {
    final db = await database;
    final tables = [
      'purchases', 'bales', 'rebales', 'rebale_bales',
      'transports', 'transport_rebales', 'farmer_loans',
      'loan_deductions', 'sync_queue'
    ];

    for (final table in tables) {
      await db.delete(table);
    }
  }

  Future<void> deleteDatabase(String path) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConfig.databaseName);
    await deleteDatabase(path);
    _database = null;
  }

  Future<Map<String, int>> getTableStats() async {
    final db = await database;
    final stats = <String, int>{};

    final tables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table'"
    );

    for (final table in tables) {
      final tableName = table['name'] as String;
      final count = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM $tableName')
      ) ?? 0;
      stats[tableName] = count;
    }

    return stats;
  }
}