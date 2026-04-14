import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../utils/logger.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('ukulima.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        firstName TEXT NOT NULL,
        lastName TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        phone TEXT NOT NULL,
        password TEXT NOT NULL,
        role TEXT NOT NULL,
        code TEXT NOT NULL,
        locationId TEXT NOT NULL,
        warehouseId TEXT,
        isActive INTEGER NOT NULL DEFAULT 1,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    // Warehouses table
    await db.execute('''
      CREATE TABLE warehouses (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        code TEXT NOT NULL UNIQUE,
        locationId TEXT NOT NULL,
        capacity REAL NOT NULL,
        currentStock REAL NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    // Settings table
    await db.execute('''
      CREATE TABLE settings (
        id TEXT PRIMARY KEY,
        deductionPercentage REAL NOT NULL DEFAULT 30,
        primaryColor TEXT NOT NULL DEFAULT '#22c55e',
        secondaryColor TEXT NOT NULL DEFAULT '#3b82f6',
        language TEXT NOT NULL DEFAULT 'en',
        currency TEXT NOT NULL DEFAULT 'TZS',
        updatedAt TEXT NOT NULL
      )
    ''');

    // Farmers table
    await db.execute('''
      CREATE TABLE farmers (
        id TEXT PRIMARY KEY,
        firstName TEXT NOT NULL,
        lastName TEXT NOT NULL,
        code TEXT NOT NULL UNIQUE,
        phone TEXT NOT NULL,
        locationId TEXT NOT NULL,
        totalDebt REAL NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    // Crops table
    await db.execute('''
      CREATE TABLE crops (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        code TEXT NOT NULL UNIQUE,
        description TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    // Grades table
    await db.execute('''
      CREATE TABLE grades (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        code TEXT NOT NULL UNIQUE,
        description TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    // Crop Grade Prices table
    await db.execute('''
      CREATE TABLE crop_grade_prices (
        id TEXT PRIMARY KEY,
        cropId TEXT NOT NULL,
        gradeId TEXT NOT NULL,
        price REAL NOT NULL,
        effectiveDate TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        FOREIGN KEY (cropId) REFERENCES crops (id),
        FOREIGN KEY (gradeId) REFERENCES grades (id)
      )
    ''');

    // Loans table
    await db.execute('''
      CREATE TABLE loans (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        price REAL NOT NULL,
        unit TEXT NOT NULL,
        description TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    // Farmer Loans table
    await db.execute('''
      CREATE TABLE farmer_loans (
        id TEXT PRIMARY KEY,
        farmerId TEXT NOT NULL,
        loanId TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        totalAmount REAL NOT NULL,
        remainingDebt REAL NOT NULL,
        issuedDate TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        synced INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (farmerId) REFERENCES farmers (id),
        FOREIGN KEY (loanId) REFERENCES loans (id)
      )
    ''');

    // Purchases table
    await db.execute('''
      CREATE TABLE purchases (
        id TEXT PRIMARY KEY,
        receiptNumber TEXT NOT NULL UNIQUE,
        farmerId TEXT NOT NULL,
        buyerId TEXT NOT NULL,
        clerkId TEXT,
        warehouseId TEXT NOT NULL,
        totalMass REAL NOT NULL,
        totalAmount REAL NOT NULL,
        loanDeducted REAL NOT NULL DEFAULT 0,
        amountPaid REAL NOT NULL,
        purchaseDate TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        synced INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (farmerId) REFERENCES farmers (id)
      )
    ''');

    // Bales table
    await db.execute('''
      CREATE TABLE bales (
        id TEXT PRIMARY KEY,
        baleTag TEXT NOT NULL UNIQUE,
        purchaseId TEXT,
        cropId TEXT NOT NULL,
        gradeId TEXT NOT NULL,
        mass REAL NOT NULL,
        price REAL NOT NULL,
        totalAmount REAL NOT NULL,
        warehouseId TEXT NOT NULL,
        status TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        synced INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (purchaseId) REFERENCES purchases (id),
        FOREIGN KEY (cropId) REFERENCES crops (id),
        FOREIGN KEY (gradeId) REFERENCES grades (id)
      )
    ''');

    // Rebales table
    await db.execute('''
      CREATE TABLE rebales (
        id TEXT PRIMARY KEY,
        rebaleTag TEXT NOT NULL UNIQUE,
        sourceBaleIds TEXT,
        cropId TEXT NOT NULL,
        gradeId TEXT NOT NULL,
        totalMass REAL NOT NULL,
        price REAL NOT NULL,
        totalAmount REAL NOT NULL,
        warehouseId TEXT NOT NULL,
        buyerId TEXT NOT NULL,
        rebaleDate TEXT NOT NULL,
        status TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        synced INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (cropId) REFERENCES crops (id),
        FOREIGN KEY (gradeId) REFERENCES grades (id)
      )
    ''');

    // Transports table
    await db.execute('''
      CREATE TABLE transports (
        id TEXT PRIMARY KEY,
        receiptNumber TEXT NOT NULL UNIQUE,
        rebaleIds TEXT NOT NULL,
        driverName TEXT NOT NULL,
        driverPhone TEXT NOT NULL,
        truckPlate1 TEXT NOT NULL,
        truckPlate2 TEXT,
        totalMass REAL NOT NULL,
        totalAmount REAL NOT NULL,
        buyerId TEXT NOT NULL,
        warehouseId TEXT NOT NULL,
        transportDate TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        synced INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Loan Deductions table
    await db.execute('''
      CREATE TABLE loan_deductions (
        id TEXT PRIMARY KEY,
        purchaseId TEXT NOT NULL,
        farmerLoanId TEXT NOT NULL,
        deductedAmount REAL NOT NULL,
        deductionDate TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        synced INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (purchaseId) REFERENCES purchases (id),
        FOREIGN KEY (farmerLoanId) REFERENCES farmer_loans (id)
      )
    ''');

    // Error Logs table
    await db.execute('''
      CREATE TABLE error_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        message TEXT NOT NULL,
        stackTrace TEXT,
        timestamp TEXT NOT NULL,
        userId TEXT,
        synced INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Sync Queue table
    await db.execute('''
      CREATE TABLE sync_queue (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tableName TEXT NOT NULL,
        operation TEXT NOT NULL,
        recordId TEXT NOT NULL,
        data TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        attempts INTEGER NOT NULL DEFAULT 0,
        synced INTEGER NOT NULL DEFAULT 0
      )
    ''');

    AppLogger.info('Database created successfully');
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    // Handle database upgrades
    AppLogger.info('Upgrading database from version $oldVersion to $newVersion');
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }

  // Clear all data (for testing)
  Future<void> clearAll() async {
    final db = await instance.database;
    await db.delete('users');
    await db.delete('warehouses');
    await db.delete('settings');
    await db.delete('farmers');
    await db.delete('crops');
    await db.delete('grades');
    await db.delete('crop_grade_prices');
    await db.delete('loans');
    await db.delete('farmer_loans');
    await db.delete('purchases');
    await db.delete('bales');
    await db.delete('rebales');
    await db.delete('transports');
    await db.delete('loan_deductions');
    await db.delete('error_logs');
    await db.delete('sync_queue');
  }
}
