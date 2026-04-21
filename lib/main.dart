// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:ukulima_mobile_v1/core/network/api_client.dart';
import 'package:ukulima_mobile_v1/screens/developer/error_logs_screen.dart';
import 'package:ukulima_mobile_v1/screens/home/main_navigation.dart';
import '../l10n/app_localizations.dart';
import 'package:ukulima_mobile_v1/screens/auth/login_screen.dart';
import 'package:ukulima_mobile_v1/screens/auth/splash_screen.dart';
import 'package:ukulima_mobile_v1/screens/developer/database_manager_screen.dart';
import 'package:ukulima_mobile_v1/screens/home/dashboard_screen.dart';
import 'package:ukulima_mobile_v1/screens/master_data/farmer_loans_screen.dart';
import 'package:ukulima_mobile_v1/screens/master_data/farmers_screen.dart';
import 'package:ukulima_mobile_v1/screens/master_data/user_profile_screen.dart';
import 'package:ukulima_mobile_v1/screens/operations/buying_screen.dart';
import 'package:ukulima_mobile_v1/screens/operations/loan_assignment_screen.dart';
import 'package:ukulima_mobile_v1/screens/operations/rebale_screen.dart';
import 'package:ukulima_mobile_v1/screens/operations/transport_screen.dart';
import 'package:ukulima_mobile_v1/screens/reports/receipts_screen.dart';
import 'package:ukulima_mobile_v1/screens/reports/reports_screen.dart';
import 'package:ukulima_mobile_v1/screens/sync/sync_screen.dart';
import 'app.dart';
import 'config/app_config.dart';
import 'config/theme.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/language_provider.dart';
import 'providers/sync_provider.dart';
import 'core/database/app_database.dart';
import 'core/utils/device_id.dart';
import 'dart:io';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await DeviceService.initDeviceId(); // 🔥 MUST BE BEFORE RUNAPP

  final apiClient = ApiClient();
  await apiClient.init();

  // Initialize device ID
  await DeviceId.initialize();

  // ✅ ADD THIS (Linux/Desktop fix)
  if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  // Manual reset
  // await DatabaseHelper.instance.resetDatabase();

  // Initialize database
  final database = AppDatabase();
  await database.database;

  runApp(const UkulimaERP());
}

class UkulimaERP extends StatelessWidget {
  const UkulimaERP({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => SyncProvider()),
      ],
      child: const AppRoot(),
    );
  }
}

class AppRoot extends StatelessWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final languageProvider = context.watch<LanguageProvider>();

    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      locale: languageProvider.locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('sw'),
        Locale('fr'),
      ],
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/main': (context) => const MainNavigation(),
        '/dashboard': (context) => const DashboardScreen(),
        '/buying': (context) => const BuyingScreen(),
        '/loan-assignment': (context) => const LoanAssignmentScreen(),
        '/rebale': (context) => const RebaleScreen(),
        '/transport': (context) => const TransportScreen(),
        '/receipts': (context) => const ReceiptsScreen(),
        '/reports': (context) => const ReportsScreen(),
        '/sync': (context) => const SyncScreen(),
        '/farmers': (context) => const FarmersScreen(),
        '/farmer-loans': (context) => const FarmerLoansScreen(),
        '/profile': (context) => const UserProfileScreen(),
        '/settings': (context) => const UserProfileScreen(),
        '/database-manager': (context) => const DatabaseManagerScreen(),
        '/error-logs': (context) => const ErrorLogsScreen(),
      },
      onGenerateRoute: (settings) {
        return MaterialPageRoute(
          builder: (context) => const Scaffold(
            body: Center(child: Text('Page not found')),
          ),
        );
      },
    );
  }
}