// lib/core/network/api_endpoints.dart
class ApiEndpoints {
  // Auth
  static const String login = '/auth/login';
  static const String signup = '/auth/signup';
  static const String me = '/auth/me';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';

  // Sync
  static const String syncDownload = '/sync/download';
  static const String syncUpload = '/sync/upload';

  // Farmers
  static const String farmers = '/farmers';
  static const String farmersSearch = '/farmers/search';

  // Crops & Grades
  static const String crops = '/crops';
  static const String grades = '/grades';
  static const String prices = '/prices';
  static const String currentPrice = '/prices/current';

  // Locations & Warehouses
  static const String locations = '/locations';
  static const String locationPath = '/locations/%s/path';
  static const String warehouses = '/warehouses';

  // Loans
  static const String loans = '/loans';
  static const String farmerLoans = '/farmer-loans';

  // Purchases & Bales
  static const String purchases = '/purchases';
  static const String bales = '/bales';
  static const String availableBales = '/bales/available';

  // Rebales
  static const String rebales = '/rebales';
  static const String rebalesBatch = '/rebales/batch';

  // Transports
  static const String transports = '/transports';

  // Reports
  static const String reportsDashboard = '/reports/dashboard';
  static const String reportsPurchases = '/reports/purchases';
  static const String reportsLoans = '/reports/loans';

  // Users & Roles
  static const String users = '/users';
  static const String roles = '/roles';
}