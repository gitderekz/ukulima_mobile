class DbConstants {
  // Table names
  static const String usersTable = 'users';
  static const String farmersTable = 'farmers';
  static const String cropsTable = 'crops';
  static const String gradesTable = 'grades';
  static const String cropGradePricesTable = 'crop_grade_prices';
  static const String loansTable = 'loans';
  static const String farmerLoansTable = 'farmer_loans';
  static const String purchasesTable = 'purchases';
  static const String balesTable = 'bales';
  static const String rebalesTable = 'rebales';
  static const String transportsTable = 'transports';
  static const String loanDeductionsTable = 'loan_deductions';
  static const String errorLogsTable = 'error_logs';
  static const String syncQueueTable = 'sync_queue';

  // Column names
  static const String idColumn = 'id';
  static const String syncedColumn = 'synced';
  static const String createdAtColumn = 'createdAt';
  static const String updatedAtColumn = 'updatedAt';
}
