// import 'dart:async';
// import 'package:sqflite/sqflite.dart';
// import 'package:path/path.dart';
// import '../utils/logger.dart';
//
// class DatabaseHelper {
//   static final DatabaseHelper instance = DatabaseHelper._init();
//   static Database? _database;
//
//   DatabaseHelper._init();
//
//   Future<Database> get database async {
//     if (_database != null) return _database!;
//     _database = await _initDB('ukulima.db');
//     return _database!;
//   }
//
//   Future<Database> _initDB(String filePath) async {
//     final dbPath = await getDatabasesPath();
//     final path = join(dbPath, filePath);
//
//     return await openDatabase(
//       path,
//       version: 1,
//       onCreate: _createDB,
//       onUpgrade: _upgradeDB,
//     );
//   }
//
//   Future<void> _createDB(Database db, int version) async {
//     // Users table
//     await db.execute('''
//       CREATE TABLE users (
//         id TEXT PRIMARY KEY,
//         firstName TEXT NOT NULL,
//         lastName TEXT NOT NULL,
//         email TEXT NOT NULL UNIQUE,
//         phone TEXT NOT NULL,
//         password TEXT NOT NULL,
//         role TEXT NOT NULL,
//         code TEXT NOT NULL,
//         locationId TEXT NOT NULL,
//         warehouseId TEXT,
//         isActive INTEGER NOT NULL DEFAULT 1,
//         createdAt TEXT NOT NULL,
//         updatedAt TEXT NOT NULL
//       )
//     ''');
//
//     // locations table
//     await db.execute('''
//       CREATE TABLE locations (
//         id TEXT PRIMARY KEY,
//         name TEXT NOT NULL,
//         code TEXT NOT NULL,
//         type TEXT NOT NULL,
//         parentId TEXT,
//         isActive INTEGER DEFAULT 1,
//         createdAt TEXT NOT NULL,
//         updatedAt TEXT NOT NULL,
//         synced INTEGER DEFAULT 0
//       )
//     ''');
//
//     // Warehouses table
//     await db.execute('''
//       CREATE TABLE warehouses (
//         id TEXT PRIMARY KEY,
//         name TEXT NOT NULL,
//         code TEXT NOT NULL UNIQUE,
//         locationId TEXT NOT NULL,
//         capacity REAL NOT NULL,
//         currentStock REAL NOT NULL DEFAULT 0,
//         createdAt TEXT NOT NULL,
//         updatedAt TEXT NOT NULL
//       )
//     ''');
//
//     // Settings table
//     await db.execute('''
//       CREATE TABLE settings (
//         id TEXT PRIMARY KEY,
//         deductionPercentage REAL NOT NULL DEFAULT 30,
//         primaryColor TEXT NOT NULL DEFAULT '#22c55e',
//         secondaryColor TEXT NOT NULL DEFAULT '#3b82f6',
//         language TEXT NOT NULL DEFAULT 'en',
//         currency TEXT NOT NULL DEFAULT 'TZS',
//         updatedAt TEXT NOT NULL
//       )
//     ''');
//
//     // Farmers table
//     await db.execute('''
//       CREATE TABLE farmers (
//         id TEXT PRIMARY KEY,
//         firstName TEXT NOT NULL,
//         lastName TEXT NOT NULL,
//         code TEXT NOT NULL UNIQUE,
//         phone TEXT NOT NULL,
//         locationId TEXT NOT NULL,
//         totalDebt REAL NOT NULL DEFAULT 0,
//         createdAt TEXT NOT NULL,
//         updatedAt TEXT NOT NULL
//       )
//     ''');
//
//     // Crops table
//     await db.execute('''
//       CREATE TABLE crops (
//         id TEXT PRIMARY KEY,
//         name TEXT NOT NULL,
//         code TEXT NOT NULL UNIQUE,
//         description TEXT,
//         createdAt TEXT NOT NULL,
//         updatedAt TEXT NOT NULL
//       )
//     ''');
//
//     // Grades table
//     await db.execute('''
//       CREATE TABLE grades (
//         id TEXT PRIMARY KEY,
//         name TEXT NOT NULL,
//         code TEXT NOT NULL UNIQUE,
//         description TEXT,
//         createdAt TEXT NOT NULL,
//         updatedAt TEXT NOT NULL
//       )
//     ''');
//
//     // Crop Grade Prices table
//     await db.execute('''
//       CREATE TABLE prices (
//         id TEXT PRIMARY KEY,
//         cropId TEXT NOT NULL,
//         gradeId TEXT NOT NULL,
//         price REAL NOT NULL,
//         effectiveDate TEXT NOT NULL,
//         createdAt TEXT NOT NULL,
//         updatedAt TEXT NOT NULL,
//         FOREIGN KEY (cropId) REFERENCES crops (id),
//         FOREIGN KEY (gradeId) REFERENCES grades (id)
//       )
//     ''');
//
//     // Loans table
//     await db.execute('''
//       CREATE TABLE loans (
//         id TEXT PRIMARY KEY,
//         name TEXT NOT NULL,
//         type TEXT NOT NULL,
//         price REAL NOT NULL,
//         unit TEXT NOT NULL,
//         description TEXT,
//         createdAt TEXT NOT NULL,
//         updatedAt TEXT NOT NULL
//       )
//     ''');
//
//     // Farmer Loans table
//     await db.execute('''
//       CREATE TABLE farmer_loans (
//         id TEXT PRIMARY KEY,
//         farmerId TEXT NOT NULL,
//         loanId TEXT NOT NULL,
//         quantity INTEGER NOT NULL,
//         totalAmount REAL NOT NULL,
//         remainingDebt REAL NOT NULL,
//         issuedDate TEXT NOT NULL,
//         createdAt TEXT NOT NULL,
//         updatedAt TEXT NOT NULL,
//         synced INTEGER NOT NULL DEFAULT 0,
//         FOREIGN KEY (farmerId) REFERENCES farmers (id),
//         FOREIGN KEY (loanId) REFERENCES loans (id)
//       )
//     ''');
//
//     // Purchases table
//     await db.execute('''
//       CREATE TABLE purchases (
//         id TEXT PRIMARY KEY,
//         receiptNumber TEXT NOT NULL UNIQUE,
//         farmerId TEXT NOT NULL,
//         buyerId TEXT NOT NULL,
//         clerkId TEXT,
//         warehouseId TEXT NOT NULL,
//         totalMass REAL NOT NULL,
//         totalAmount REAL NOT NULL,
//         loanDeducted REAL NOT NULL DEFAULT 0,
//         amountPaid REAL NOT NULL,
//         purchaseDate TEXT NOT NULL,
//         createdAt TEXT NOT NULL,
//         updatedAt TEXT NOT NULL,
//         synced INTEGER NOT NULL DEFAULT 0,
//         FOREIGN KEY (farmerId) REFERENCES farmers (id)
//       )
//     ''');
//
//     // Bales table
//     await db.execute('''
//       CREATE TABLE bales (
//         id TEXT PRIMARY KEY,
//         baleTag TEXT NOT NULL UNIQUE,
//         purchaseId TEXT,
//         cropId TEXT NOT NULL,
//         gradeId TEXT NOT NULL,
//         mass REAL NOT NULL,
//         price REAL NOT NULL,
//         totalAmount REAL NOT NULL,
//         warehouseId TEXT NOT NULL,
//         status TEXT NOT NULL,
//         createdAt TEXT NOT NULL,
//         updatedAt TEXT NOT NULL,
//         synced INTEGER NOT NULL DEFAULT 0,
//         FOREIGN KEY (purchaseId) REFERENCES purchases (id),
//         FOREIGN KEY (cropId) REFERENCES crops (id),
//         FOREIGN KEY (gradeId) REFERENCES grades (id)
//       )
//     ''');
//
//     // Rebales table
//     await db.execute('''
//       CREATE TABLE rebales (
//         id TEXT PRIMARY KEY,
//         rebaleTag TEXT NOT NULL UNIQUE,
//         sourceBaleIds TEXT,
//         cropId TEXT NOT NULL,
//         gradeId TEXT NOT NULL,
//         totalMass REAL NOT NULL,
//         price REAL NOT NULL,
//         totalAmount REAL NOT NULL,
//         warehouseId TEXT NOT NULL,
//         buyerId TEXT NOT NULL,
//         rebaleDate TEXT NOT NULL,
//         status TEXT NOT NULL,
//         createdAt TEXT NOT NULL,
//         updatedAt TEXT NOT NULL,
//         synced INTEGER NOT NULL DEFAULT 0,
//         FOREIGN KEY (cropId) REFERENCES crops (id),
//         FOREIGN KEY (gradeId) REFERENCES grades (id)
//       )
//     ''');
//
//     // Transports table
//     await db.execute('''
//       CREATE TABLE transports (
//         id TEXT PRIMARY KEY,
//         receiptNumber TEXT NOT NULL UNIQUE,
//         rebaleIds TEXT NOT NULL,
//         driverName TEXT NOT NULL,
//         driverPhone TEXT NOT NULL,
//         truckPlate1 TEXT NOT NULL,
//         truckPlate2 TEXT,
//         totalMass REAL NOT NULL,
//         totalAmount REAL NOT NULL,
//         buyerId TEXT NOT NULL,
//         warehouseId TEXT NOT NULL,
//         transportDate TEXT NOT NULL,
//         createdAt TEXT NOT NULL,
//         updatedAt TEXT NOT NULL,
//         synced INTEGER NOT NULL DEFAULT 0
//       )
//     ''');
//
//     // Loan Deductions table
//     await db.execute('''
//       CREATE TABLE loan_deductions (
//         id TEXT PRIMARY KEY,
//         purchaseId TEXT NOT NULL,
//         farmerLoanId TEXT NOT NULL,
//         deductedAmount REAL NOT NULL,
//         deductionDate TEXT NOT NULL,
//         createdAt TEXT NOT NULL,
//         updatedAt TEXT NOT NULL,
//         synced INTEGER NOT NULL DEFAULT 0,
//         FOREIGN KEY (purchaseId) REFERENCES purchases (id),
//         FOREIGN KEY (farmerLoanId) REFERENCES farmer_loans (id)
//       )
//     ''');
//
//     // Error Logs table
//     await db.execute('''
//       CREATE TABLE error_logs (
//         id INTEGER PRIMARY KEY AUTOINCREMENT,
//         message TEXT NOT NULL,
//         stackTrace TEXT,
//         timestamp TEXT NOT NULL,
//         userId TEXT,
//         synced INTEGER NOT NULL DEFAULT 0
//       )
//     ''');
//
//     // Sync Queue table
//     await db.execute('''
//       CREATE TABLE sync_queue (
//         id INTEGER PRIMARY KEY AUTOINCREMENT,
//         tableName TEXT NOT NULL,
//         operation TEXT NOT NULL,
//         recordId TEXT NOT NULL,
//         data TEXT NOT NULL,
//         timestamp TEXT NOT NULL,
//         attempts INTEGER NOT NULL DEFAULT 0,
//         synced INTEGER NOT NULL DEFAULT 0
//       )
//     ''');
//
//     AppLogger.info('Database created successfully');
//   }
//
//   Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
//     // Handle database upgrades
//     AppLogger.info('Upgrading database from version $oldVersion to $newVersion');
//   }
//
//   Future<void> close() async {
//     final db = await instance.database;
//     db.close();
//   }
//
//   // Clear all data (for testing)
//   Future<void> clearAll() async {
//     final db = await instance.database;
//     await db.delete('users');
//     await db.delete('locations');
//     await db.delete('warehouses');
//     await db.delete('settings');
//     await db.delete('farmers');
//     await db.delete('crops');
//     await db.delete('grades');
//     await db.delete('prices');
//     await db.delete('loans');
//     await db.delete('farmer_loans');
//     await db.delete('purchases');
//     await db.delete('bales');
//     await db.delete('rebales');
//     await db.delete('transports');
//     await db.delete('loan_deductions');
//     await db.delete('error_logs');
//     await db.delete('sync_queue');
//   }
// }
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

  Future<void> resetDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'ukulima.db');

    await deleteDatabase(path);
    _database = null;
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
    // USERS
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
        updatedAt TEXT NOT NULL,
        synced INTEGER DEFAULT 0,
        syncAction TEXT
      )
    ''');

    // LOCATIONS
    await db.execute('''
      CREATE TABLE locations (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        code TEXT NOT NULL,
        type TEXT NOT NULL,
        parentId TEXT,
        isActive INTEGER DEFAULT 1,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        synced INTEGER DEFAULT 0
      )
    ''');

    // WAREHOUSES
    await db.execute('''
      CREATE TABLE warehouses (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        code TEXT NOT NULL UNIQUE,
        locationId TEXT NOT NULL,
        capacity REAL,
        currentStock REAL DEFAULT 0,
        isActive INTEGER DEFAULT 1,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        synced INTEGER DEFAULT 0
      )
    ''');

    // SETTINGS
    await db.execute('''
      CREATE TABLE settings (
        id TEXT PRIMARY KEY,
        deductionPercentage REAL DEFAULT 30,
        primaryColor TEXT DEFAULT '#22c55e',
        secondaryColor TEXT DEFAULT '#3b82f6',
        language TEXT DEFAULT 'en',
        currency TEXT DEFAULT 'TZS',
        updatedAt TEXT NOT NULL
      )
    ''');

    // FARMERS (merged)
    await db.execute('''
      CREATE TABLE farmers (
        id TEXT PRIMARY KEY,
        code TEXT NOT NULL UNIQUE,
        firstName TEXT NOT NULL,
        lastName TEXT NOT NULL,
        phone TEXT NOT NULL,
        email TEXT,
        idNumber TEXT,
        locationId TEXT NOT NULL,
        totalDebt REAL DEFAULT 0,
        isActive INTEGER DEFAULT 1,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        synced INTEGER DEFAULT 0,
        syncAction TEXT
      )
    ''');

    // CROPS
    await db.execute('''
      CREATE TABLE crops (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        code TEXT NOT NULL UNIQUE,
        description TEXT,
        isActive INTEGER DEFAULT 1,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        synced INTEGER DEFAULT 0
      )
    ''');

    // GRADES
    await db.execute('''
      CREATE TABLE grades (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        code TEXT NOT NULL UNIQUE,
        description TEXT,
        isActive INTEGER DEFAULT 1,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        synced INTEGER DEFAULT 0
      )
    ''');

    // PRICES (merged naming)
    await db.execute('''
      CREATE TABLE prices (
        id TEXT PRIMARY KEY,
        cropId TEXT NOT NULL,
        gradeId TEXT NOT NULL,
        price REAL NOT NULL,
        effectiveDate TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        synced INTEGER DEFAULT 0,
        FOREIGN KEY (cropId) REFERENCES crops (id),
        FOREIGN KEY (gradeId) REFERENCES grades (id)
      )
    ''');

    // LOANS (kept both meanings)
    await db.execute('''
      CREATE TABLE loans (
        id TEXT PRIMARY KEY,
        name TEXT,
        type TEXT,
        price REAL,
        unit TEXT,
        farmerId TEXT,
        amount REAL,
        balance REAL,
        interestRate REAL DEFAULT 0,
        issueDate TEXT,
        dueDate TEXT,
        status TEXT,
        description TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        synced INTEGER DEFAULT 0,
        syncAction TEXT,
        FOREIGN KEY (farmerId) REFERENCES farmers (id)
      )
    ''');

    // FARMER LOANS
    await db.execute('''
      CREATE TABLE farmer_loans (
        id TEXT PRIMARY KEY,
        farmerId TEXT NOT NULL,
        loanId TEXT NOT NULL,
        quantity INTEGER,
        totalAmount REAL,
        remainingDebt REAL,
        issuedDate TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        synced INTEGER DEFAULT 0,
        FOREIGN KEY (farmerId) REFERENCES farmers (id),
        FOREIGN KEY (loanId) REFERENCES loans (id)
      )
    ''');

    // PURCHASES (merged structure)
    await db.execute('''
      CREATE TABLE purchases (
        id TEXT PRIMARY KEY,
        receiptNumber TEXT UNIQUE,
        farmerId TEXT NOT NULL,
        cropId TEXT,
        gradeId TEXT,
        buyerId TEXT NOT NULL,
        clerkId TEXT,
        warehouseId TEXT,
        quantity REAL,
        unitPrice REAL,
        totalMass REAL,
        totalAmount REAL NOT NULL,
        loanDeducted REAL DEFAULT 0,
        amountPaid REAL,
        netAmount REAL,
        locationId TEXT,
        purchaseDate TEXT NOT NULL,
        notes TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        synced INTEGER DEFAULT 0,
        syncAction TEXT,
        FOREIGN KEY (farmerId) REFERENCES farmers (id)
      )
    ''');

    // BALES
    await db.execute('''
      CREATE TABLE bales (
        id TEXT PRIMARY KEY,
        baleTag TEXT UNIQUE,
        purchaseId TEXT,
        cropId TEXT NOT NULL,
        gradeId TEXT NOT NULL,
        mass REAL NOT NULL,
        price REAL,
        totalAmount REAL,
        warehouseId TEXT,
        status TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        synced INTEGER DEFAULT 0
      )
    ''');

    // REBALES
    await db.execute('''
      CREATE TABLE rebales (
        id TEXT PRIMARY KEY,
        rebaleTag TEXT UNIQUE,
        sourceBaleIds TEXT,
        cropId TEXT NOT NULL,
        gradeId TEXT NOT NULL,
        totalMass REAL,
        price REAL,
        totalAmount REAL,
        warehouseId TEXT NOT NULL,
        buyerId TEXT,
        rebaleDate TEXT,
        status TEXT NOT NULL,
        notes TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        synced INTEGER DEFAULT 0,
        syncAction TEXT
      )
    ''');

    // TRANSPORTS
    await db.execute('''
      CREATE TABLE transports (
        id TEXT PRIMARY KEY,
        receiptNumber TEXT,
        transportNumber TEXT,
        rebaleIds TEXT,
        driverName TEXT,
        driverPhone TEXT,
        truckPlate1 TEXT,
        vehicleNumber TEXT,
        warehouseId TEXT,
        destination TEXT,
        totalMass REAL,
        totalAmount REAL,
        numberOfBales INTEGER,
        dispatchDate TEXT,
        transportDate TEXT,
        status TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        synced INTEGER DEFAULT 0,
        syncAction TEXT
      )
    ''');

    // TRANSPORT ITEMS
    await db.execute('''
      CREATE TABLE transport_items (
        id TEXT PRIMARY KEY,
        transportId TEXT NOT NULL,
        rebaleId TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        synced INTEGER DEFAULT 0,
        FOREIGN KEY (transportId) REFERENCES transports (id),
        FOREIGN KEY (rebaleId) REFERENCES rebales (id)
      )
    ''');

    // LOAN DEDUCTIONS
    await db.execute('''
      CREATE TABLE loan_deductions (
        id TEXT PRIMARY KEY,
        purchaseId TEXT NOT NULL,
        farmerLoanId TEXT NOT NULL,
        deductedAmount REAL NOT NULL,
        deductionDate TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        synced INTEGER DEFAULT 0
      )
    ''');

    // ERROR LOGS
    await db.execute('''
      CREATE TABLE error_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        message TEXT NOT NULL,
        stackTrace TEXT,
        timestamp TEXT NOT NULL,
        userId TEXT,
        synced INTEGER DEFAULT 0
      )
    ''');

    // SYNC QUEUE (merged)
    await db.execute('''
      CREATE TABLE sync_queue (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tableName TEXT NOT NULL,
        operation TEXT,
        recordId TEXT NOT NULL,
        data TEXT NOT NULL,
        timestamp TEXT,
        attempts INTEGER DEFAULT 0,
        synced INTEGER DEFAULT 0
      )
    ''');

    // INDEXES (from File 2)
    await db.execute('CREATE INDEX idx_farmers_location ON farmers(locationId)');
    await db.execute('CREATE INDEX idx_purchases_farmer ON purchases(farmerId)');
    await db.execute('CREATE INDEX idx_loans_farmer ON loans(farmerId)');
    await db.execute('CREATE INDEX idx_rebales_warehouse ON rebales(warehouseId)');

    AppLogger.info('Database created successfully');
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    // Handle database upgrades
    AppLogger.info('Upgrading database from version $oldVersion to $newVersion');
    AppLogger.info('Upgrading DB: $oldVersion → $newVersion');

    if (oldVersion < 2) {
      // Create only missing tables safely

      await db.execute('''
      CREATE TABLE IF NOT EXISTS locations (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        code TEXT NOT NULL,
        type TEXT NOT NULL,
        parentId TEXT,
        isActive INTEGER DEFAULT 1,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        synced INTEGER DEFAULT 0
      )
    ''');

      await db.execute('''
      CREATE TABLE IF NOT EXISTS warehouses (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        code TEXT NOT NULL UNIQUE,
        locationId TEXT NOT NULL,
        capacity REAL,
        currentStock REAL DEFAULT 0,
        isActive INTEGER DEFAULT 1,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        synced INTEGER DEFAULT 0
      )
    ''');

      // Add others the same way...
    }
  }

  // -------------------------
  // GENERIC CRUD (from File 2)
  // -------------------------

  Future<int> insert(String table, Map<String, dynamic> data) async {
    final db = await database;
    return db.insert(table, data, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> query(String table,
      {String? where, List<dynamic>? whereArgs, String? orderBy, int? limit}) async {
    final db = await database;
    return db.query(table,
        where: where, whereArgs: whereArgs, orderBy: orderBy, limit: limit);
  }

  Future<int> update(String table, Map<String, dynamic> data, String id) async {
    final db = await database;
    return db.update(table, data, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> delete(String table, String id) async {
    final db = await database;
    return db.delete(table, where: 'id = ?', whereArgs: [id]);
  }

  // CLEAR ALL
  Future<void> clearAll() async {
    final db = await database;
    final tables = [
      'users','locations','warehouses','settings','farmers','crops','grades',
      'prices','loans','farmer_loans','purchases','bales',
      'rebales','transports','transport_items','loan_deductions',
      'error_logs','sync_queue'
    ];

    for (final table in tables) {
      await db.delete(table);
    }
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}

// Delete the database completely:
// rm -rf .dart_tool/sqflite_common_ffi/databases/ukulima.db
// OR in code (temporary):
// await deleteDatabase(path);