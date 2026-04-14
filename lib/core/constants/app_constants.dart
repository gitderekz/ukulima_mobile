class AppConstants {
  static const String appName = 'Ukulima ERP';
  static const String appVersion = '1.0.0';

  // Database
  static const String databaseName = 'ukulima.db';
  static const int databaseVersion = 1;

  // Storage keys
  static const String userIdKey = 'user_id';
  static const String userNameKey = 'user_name';
  static const String userRoleKey = 'user_role';
  static const String userCodeKey = 'user_code';
  static const String userLocationIdKey = 'user_location_id';
  static const String userWarehouseIdKey = 'user_warehouse_id';
  static const String lastSyncTimeKey = 'last_sync_time';

  // Roles
  static const String roleAdmin = 'admin';
  static const String roleIT = 'IT';
  static const String roleBuyer = 'buyer';
  static const String roleClerk = 'clerk';
  static const String roleOfficer = 'officer';
  static const String roleManager = 'manager';
  static const String roleDeveloper = 'developer';

  // Permissions
  static const Map<String, List<String>> rolePermissions = {
    roleAdmin: ['buying', 'loan_assignment', 'rebale', 'transport', 'reports'],
    roleIT: ['buying', 'loan_assignment', 'rebale', 'transport', 'reports'],
    roleBuyer: ['buying', 'rebale', 'transport'],
    roleClerk: ['buying', 'rebale', 'transport'],
    roleOfficer: ['loan_assignment', 'reports'],
    roleManager: ['reports'],
    roleDeveloper: ['buying', 'loan_assignment', 'rebale', 'transport', 'reports'],
  };
}
