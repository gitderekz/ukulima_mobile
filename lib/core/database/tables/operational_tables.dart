// lib/core/database/tables/operational_tables.dart
class OperationalTables {
  static const String createFarmers = '''
    CREATE TABLE farmers (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      firstName TEXT NOT NULL,
      lastName TEXT NOT NULL,
      code TEXT NOT NULL UNIQUE,
      phone TEXT NOT NULL,
      locationId INTEGER NOT NULL,
      cppId INTEGER,
      extensionId INTEGER,
      totalDebt REAL NOT NULL DEFAULT 0,

      originalDeviceId TEXT,
      originalLocalId INTEGER,
      syncSource TEXT,
      syncedAt TEXT,
      
      createdAt TEXT NOT NULL,
      updatedAt TEXT NOT NULL,
      syncStatus TEXT DEFAULT 'pending',
      deviceId TEXT,
      syncError TEXT,
      FOREIGN KEY (locationId) REFERENCES locations(id),
      FOREIGN KEY (cppId) REFERENCES locations(id),
      FOREIGN KEY (extensionId) REFERENCES locations(id)
    )
  ''';

  static const String createFarmerLoans = '''
    CREATE TABLE farmer_loans (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      farmerId INTEGER NOT NULL,
      officerId INTEGER NOT NULL,
      loanId INTEGER NOT NULL,
      quantity REAL NOT NULL,
      totalAmount REAL NOT NULL,
      remainingDebt REAL NOT NULL,
      issuedDate TEXT NOT NULL,
      status TEXT NOT NULL DEFAULT 'active',
      createdAt TEXT NOT NULL,
      updatedAt TEXT NOT NULL,
      syncStatus TEXT DEFAULT 'pending',
      deviceId TEXT NOT NULL,
      originalDeviceId TEXT,
      originalLocalId INTEGER,
      syncError TEXT,
      FOREIGN KEY (farmerId) REFERENCES farmers(id),
      FOREIGN KEY (loanId) REFERENCES loans(id)
    )
  ''';

  static const String createPurchases = '''
    CREATE TABLE purchases (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      receiptNumber TEXT NOT NULL UNIQUE,
      farmerId INTEGER NOT NULL,
      buyerId INTEGER NOT NULL,
      clerkId INTEGER NOT NULL,
      warehouseId INTEGER NOT NULL,
      totalMass REAL NOT NULL,
      totalAmount REAL NOT NULL,
      loanDeducted REAL NOT NULL DEFAULT 0,
      amountPaid REAL NOT NULL,
      purchaseDate TEXT NOT NULL,
      createdAt TEXT NOT NULL,
      updatedAt TEXT NOT NULL,
      syncStatus TEXT DEFAULT 'pending',
      deviceId TEXT NOT NULL,
      syncError TEXT,
      FOREIGN KEY (farmerId) REFERENCES farmers(id),
      FOREIGN KEY (buyerId) REFERENCES users(id),
      FOREIGN KEY (clerkId) REFERENCES users(id),
      FOREIGN KEY (warehouseId) REFERENCES warehouses(id)
    )
  ''';

  static const String createBales = '''
    CREATE TABLE bales (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      baleTag TEXT NOT NULL UNIQUE,
      purchaseId INTEGER NOT NULL,
      cropId INTEGER NOT NULL,
      gradeId INTEGER NOT NULL,
      mass REAL NOT NULL,
      price REAL NOT NULL,
      totalAmount REAL NOT NULL,
      warehouseId INTEGER NOT NULL,
      status TEXT NOT NULL DEFAULT 'purchased',
      createdAt TEXT NOT NULL,
      updatedAt TEXT NOT NULL,
      syncStatus TEXT DEFAULT 'pending',
      deviceId TEXT NOT NULL,
      syncError TEXT,
      FOREIGN KEY (purchaseId) REFERENCES purchases(id),
      FOREIGN KEY (cropId) REFERENCES crops(id),
      FOREIGN KEY (gradeId) REFERENCES grades(id),
      FOREIGN KEY (warehouseId) REFERENCES warehouses(id)
    )
  ''';

  static const String createRebales = '''
    CREATE TABLE rebales (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      rebaleTag TEXT NOT NULL UNIQUE,
      receiptNumber TEXT NOT NULL,
      cropId INTEGER NOT NULL,
      gradeId INTEGER NOT NULL,
      totalMass REAL NOT NULL,
      price REAL NOT NULL,
      totalAmount REAL NOT NULL,
      warehouseId INTEGER NOT NULL,
      buyerId INTEGER NOT NULL,
      sourceBaleIds TEXT,
      rebaleDate TEXT NOT NULL,
      status TEXT NOT NULL DEFAULT 'stored',
      createdAt TEXT NOT NULL,
      updatedAt TEXT NOT NULL,
      syncStatus TEXT DEFAULT 'pending',
      deviceId TEXT NOT NULL,
      syncError TEXT,
      FOREIGN KEY (cropId) REFERENCES crops(id),
      FOREIGN KEY (gradeId) REFERENCES grades(id),
      FOREIGN KEY (warehouseId) REFERENCES warehouses(id),
      FOREIGN KEY (buyerId) REFERENCES users(id)
    )
  ''';

  static const String createRebaleBales = '''
    CREATE TABLE rebale_bales (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      rebaleId INTEGER NOT NULL,
      baleId INTEGER NOT NULL,
      sourceBaleIds TEXT,
      createdAt TEXT NOT NULL,
      updatedAt TEXT NOT NULL,
      syncStatus TEXT DEFAULT 'pending',
      deviceId TEXT NOT NULL,
      syncError TEXT,
      FOREIGN KEY (rebaleId) REFERENCES rebales(id),
      FOREIGN KEY (baleId) REFERENCES bales(id)
    )
  ''';

  static const String createTransports = '''
    CREATE TABLE transports (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      receiptNumber TEXT NOT NULL UNIQUE,
      rebaleId INTEGER,
      driverName TEXT NOT NULL,
      driverPhone TEXT NOT NULL,
      truckPlate1 TEXT NOT NULL,
      truckPlate2 TEXT,
      totalMass REAL NOT NULL,
      totalAmount REAL NOT NULL,
      buyerId INTEGER NOT NULL,
      warehouseId INTEGER NOT NULL,
      originLocationId INTEGER NOT NULL,
      destinationLocationId INTEGER NOT NULL,
      status TEXT NOT NULL DEFAULT 'in_transit',
      transportDate TEXT NOT NULL,
      arrivalDate TEXT,
      createdAt TEXT NOT NULL,
      updatedAt TEXT NOT NULL,
      syncStatus TEXT DEFAULT 'pending',
      deviceId TEXT NOT NULL,
      syncError TEXT,
      FOREIGN KEY (rebaleId) REFERENCES rebales(id),
      FOREIGN KEY (buyerId) REFERENCES users(id),
      FOREIGN KEY (warehouseId) REFERENCES warehouses(id),
      FOREIGN KEY (originLocationId) REFERENCES locations(id),
      FOREIGN KEY (destinationLocationId) REFERENCES locations(id)
    )
  ''';

  static const String createTransportRebales = '''
    CREATE TABLE transport_rebales (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      transportId INTEGER NOT NULL,
      rebaleId INTEGER NOT NULL,
      loadedAt TEXT NOT NULL,
      createdAt TEXT NOT NULL,
      updatedAt TEXT NOT NULL,
      syncStatus TEXT DEFAULT 'pending',
      deviceId TEXT NOT NULL,
      syncError TEXT,
      FOREIGN KEY (transportId) REFERENCES transports(id),
      FOREIGN KEY (rebaleId) REFERENCES rebales(id)
    )
  ''';

  static const String createLoanDeductions = '''
    CREATE TABLE loan_deductions (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      purchaseId INTEGER NOT NULL,
      farmerLoanId INTEGER NOT NULL,
      deductedAmount REAL NOT NULL,
      deductionDate TEXT NOT NULL,
      createdAt TEXT NOT NULL,
      updatedAt TEXT NOT NULL,
      syncStatus TEXT DEFAULT 'pending',
      deviceId TEXT NOT NULL,
      syncError TEXT,
      FOREIGN KEY (purchaseId) REFERENCES purchases(id),
      FOREIGN KEY (farmerLoanId) REFERENCES farmer_loans(id)
    )
  ''';

  static const String createErrorLogs = '''
  CREATE TABLE IF NOT EXISTS error_logs (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    error TEXT NOT NULL,
    stackTrace TEXT,
    screen TEXT,
    action TEXT,
    timestamp TEXT NOT NULL,
    deviceId TEXT NOT NULL,
    appVersion TEXT NOT NULL
  )
''';
}