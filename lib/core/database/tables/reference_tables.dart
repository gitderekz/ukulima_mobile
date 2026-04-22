// lib/core/database/tables/reference_tables.dart
class ReferenceTables {
  static const String createLocations = '''
    CREATE TABLE locations (
      id INTEGER PRIMARY KEY,
      name TEXT NOT NULL,
      code TEXT NOT NULL UNIQUE,
      type TEXT NOT NULL CHECK (type IN ('country', 'region', 'cpp', 'extension', 'zone', 'district', 'ward', 'street')),
      parentId INTEGER,
      createdAt TEXT NOT NULL,
      updatedAt TEXT NOT NULL,
      FOREIGN KEY (parentId) REFERENCES locations(id)
    )
  ''';

  static const String createWarehouses = '''
    CREATE TABLE warehouses (
      id INTEGER PRIMARY KEY,
      name TEXT NOT NULL,
      code TEXT NOT NULL UNIQUE,
      locationId INTEGER NOT NULL,
      capacity REAL NOT NULL DEFAULT 0,
      currentStock REAL NOT NULL DEFAULT 0,
      createdAt TEXT NOT NULL,
      updatedAt TEXT NOT NULL,
      FOREIGN KEY (locationId) REFERENCES locations(id)
    )
  ''';

  static const String createRoles = '''
    CREATE TABLE roles (
      id INTEGER PRIMARY KEY,
      name TEXT NOT NULL,
      code TEXT NOT NULL UNIQUE,
      description TEXT,
      permissions TEXT NOT NULL DEFAULT '[]',
      isActive INTEGER NOT NULL DEFAULT 1,
      createdAt TEXT NOT NULL,
      updatedAt TEXT NOT NULL
    )
  ''';

  static const String createUsers = '''
    CREATE TABLE users (
      id INTEGER PRIMARY KEY,
      firstName TEXT NOT NULL,
      lastName TEXT NOT NULL,
      email TEXT NOT NULL UNIQUE,
      username TEXT NOT NULL UNIQUE,
      phone TEXT NOT NULL,
      password TEXT NOT NULL,
      role TEXT NOT NULL,
      roleId INTEGER NOT NULL,
      code TEXT NOT NULL UNIQUE,
      locationId INTEGER,
      cppId INTEGER,
      extensionId INTEGER,
      warehouseId INTEGER,
      isActive INTEGER NOT NULL DEFAULT 1,
      isLoggedIn INTEGER DEFAULT 0,
      createdAt TEXT NOT NULL,
      updatedAt TEXT NOT NULL,
      FOREIGN KEY (roleId) REFERENCES roles(id),
      FOREIGN KEY (locationId) REFERENCES locations(id),
      FOREIGN KEY (cppId) REFERENCES locations(id),
      FOREIGN KEY (extensionId) REFERENCES locations(id),
      FOREIGN KEY (warehouseId) REFERENCES warehouses(id)
    )
  ''';

  static const String createCrops = '''
    CREATE TABLE crops (
      id INTEGER PRIMARY KEY,
      name TEXT NOT NULL,
      code TEXT NOT NULL UNIQUE,
      description TEXT,
      createdAt TEXT NOT NULL,
      updatedAt TEXT NOT NULL
    )
  ''';

  static const String createGrades = '''
    CREATE TABLE grades (
      id INTEGER PRIMARY KEY,
      name TEXT NOT NULL,
      code TEXT NOT NULL UNIQUE,
      description TEXT,
      createdAt TEXT NOT NULL,
      updatedAt TEXT NOT NULL
    )
  ''';

  static const String createCropGradePrices = '''
    CREATE TABLE crop_grade_prices (
      id INTEGER PRIMARY KEY,
      cropId INTEGER NOT NULL,
      gradeId INTEGER NOT NULL,
      price REAL NOT NULL,
      effectiveDate TEXT NOT NULL,
      createdAt TEXT NOT NULL,
      updatedAt TEXT NOT NULL,
      FOREIGN KEY (cropId) REFERENCES crops(id),
      FOREIGN KEY (gradeId) REFERENCES grades(id)
    )
  ''';

  static const String createLoans = '''
    CREATE TABLE loans (
      id INTEGER PRIMARY KEY,
      name TEXT NOT NULL,
      type TEXT NOT NULL,
      price REAL NOT NULL,
      unit TEXT NOT NULL,
      description TEXT,
      createdAt TEXT NOT NULL,
      updatedAt TEXT NOT NULL
    )
  ''';

  static const String createSettings = '''
    CREATE TABLE settings (
      id INTEGER PRIMARY KEY,
      deductionPercentage INTEGER NOT NULL DEFAULT 30,
      primaryColor TEXT NOT NULL DEFAULT '#22c55e',
      secondaryColor TEXT NOT NULL DEFAULT '#3b82f6',
      language TEXT NOT NULL DEFAULT 'en',
      currency TEXT NOT NULL DEFAULT 'TZS',
      updatedAt TEXT NOT NULL
    )
  ''';
}