// lib/app.dart
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:ukulima_mobile_v1/screens/developer/error_logs_screen.dart';
import 'package:ukulima_mobile_v1/screens/developer/table_content_screen.dart';
import 'package:ukulima_mobile_v1/screens/settings/settings_screen.dart';
import '../l10n/app_localizations.dart';
import 'config/app_config.dart';
import 'config/theme.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/language_provider.dart';
import 'providers/sync_provider.dart';
import 'providers/database_provider.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/dashboard_screen.dart';
import 'screens/home/main_navigation.dart';
import 'screens/operations/buying_screen.dart';
import 'screens/operations/loan_assignment_screen.dart';
import 'screens/operations/rebale_screen.dart';
import 'screens/operations/transport_screen.dart';
import 'screens/reports/receipts_screen.dart';
import 'screens/reports/reports_screen.dart';
import 'screens/sync/sync_screen.dart';
import 'screens/master_data/farmers_screen.dart';
import 'screens/master_data/farmer_loans_screen.dart';
import 'screens/master_data/user_profile_screen.dart';
import 'screens/developer/database_manager_screen.dart';
import 'core/utils/device_id.dart';
import 'core/utils/logger.dart';
//
// class UkulimaERP extends StatelessWidget {
//   const UkulimaERP({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiProvider(
//       providers: [
//         ChangeNotifierProvider(create: (_) => AuthProvider()),
//         ChangeNotifierProvider(create: (_) => ThemeProvider()),
//         ChangeNotifierProvider(create: (_) => LanguageProvider()),
//         ChangeNotifierProvider(create: (_) => SyncProvider()),
//         ChangeNotifierProvider(create: (_) => DatabaseProvider()),
//       ],
//       child: const AppRoot(),
//     );
//   }
// }
//
// class AppRoot extends StatefulWidget {
//   const AppRoot({super.key});
//
//   @override
//   State<AppRoot> createState() => _AppRootState();
// }
//
// class _AppRootState extends State<AppRoot> with WidgetsBindingObserver {
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
//     _initializeApp();
//   }
//
//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
//     super.dispose();
//   }
//
//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     if (state == AppLifecycleState.resumed) {
//       // Check for pending sync when app resumes
//       context.read<SyncProvider>().markPendingSync();
//     }
//   }
//
//   Future<void> _initializeApp() async {
//     await DeviceId.initialize();
//     Logger.info('App initialized with device ID: ${AppConfig.deviceId}');
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final themeProvider = context.watch<ThemeProvider>();
//     final languageProvider = context.watch<LanguageProvider>();
//     final authProvider = context.watch<AuthProvider>();
//
//     return MaterialApp(
//       title: AppConfig.appName,
//       debugShowCheckedModeBanner: false,
//       theme: AppTheme.lightTheme,
//       darkTheme: AppTheme.darkTheme,
//       themeMode: themeProvider.themeMode,
//       locale: languageProvider.locale,
//       localizationsDelegates: const [
//         AppLocalizations.delegate,
//         GlobalMaterialLocalizations.delegate,
//         GlobalWidgetsLocalizations.delegate,
//         GlobalCupertinoLocalizations.delegate,
//       ],
//       supportedLocales: const [
//         Locale('en'),
//         Locale('sw'),
//         Locale('fr'),
//       ],
//       initialRoute: '/',
//       onGenerateRoute: (settings) {
//         // Protect routes that require authentication
//         final protectedRoutes = [
//           '/main',
//           '/dashboard',
//           '/buying',
//           '/loan-assignment',
//           '/rebale',
//           '/transport',
//           '/receipts',
//           '/reports',
//           '/sync',
//           '/farmers',
//           '/farmer-loans',
//           '/profile',
//           '/settings',
//           '/database-manager',
//         ];
//
//         if (protectedRoutes.contains(settings.name) && !authProvider.isAuthenticated) {
//           return MaterialPageRoute(
//             builder: (_) => const LoginScreen(),
//             settings: settings,
//           );
//         }
//
//         return null;
//       },
//       routes: {
//         '/': (context) => const SplashScreen(),
//         '/login': (context) => const LoginScreen(),
//         '/dashboard': (context) => const DashboardScreen(),
//         '/main': (context) => const MainNavigation(),
//         '/buying': (context) => const BuyingScreen(),
//         '/loan-assignment': (context) => const LoanAssignmentScreen(),
//         '/rebale': (context) => const RebaleScreen(),
//         '/transport': (context) => const TransportScreen(),
//         '/receipts': (context) => const ReceiptsScreen(),
//         '/reports': (context) => const ReportsScreen(),
//         '/sync': (context) => const SyncScreen(),
//         '/farmers': (context) => const FarmersScreen(),
//         '/farmer-loans': (context) => const FarmerLoansScreen(),
//         '/profile': (context) => const UserProfileScreen(),
//         '/database-manager': (context) => const DatabaseManagerScreen(),
//       },
//       builder: (context, child) {
//         return Overlay(
//           initialEntries: [
//             OverlayEntry(
//               builder: (context) => GestureDetector(
//                 onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
//                 child: child ?? const SizedBox.shrink(),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
// }
// lib/app.dart
// Ensure the routes are properly set up

class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeApp();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _initializeApp() async {
    await DeviceId.initialize();
    Logger.info('App initialized with device ID: ${AppConfig.deviceId}');
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final languageProvider = context.watch<LanguageProvider>();
    final authProvider = context.watch<AuthProvider>();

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
      onGenerateRoute: (settings) {
        // Protect routes that require authentication
        final protectedRoutes = [
          '/main',
          '/dashboard',
          '/buying',
          '/loan-assignment',
          '/rebale',
          '/transport',
          '/receipts',
          '/reports',
          '/sync',
          '/farmers',
          '/farmer-loans',
          '/profile',
          '/settings',
          '/database-manager',
          '/table-content'
        ];

        if (protectedRoutes.contains(settings.name) && !authProvider.isAuthenticated) {
          return MaterialPageRoute(
            builder: (_) => const LoginScreen(),
            settings: settings,
          );
        }

        // Default route handling
        switch (settings.name) {
          case '/':
            return MaterialPageRoute(builder: (_) => const SplashScreen());
          case '/login':
            return MaterialPageRoute(builder: (_) => const LoginScreen());
          case '/main':
            return MaterialPageRoute(builder: (_) => const MainNavigation());
          case '/dashboard':
            return MaterialPageRoute(builder: (_) => const DashboardScreen());
          case '/buying':
            return MaterialPageRoute(builder: (_) => const BuyingScreen());
          case '/loan-assignment':
            return MaterialPageRoute(builder: (_) => const LoanAssignmentScreen());
          case '/rebale':
            return MaterialPageRoute(builder: (_) => const RebaleScreen());
          case '/transport':
            return MaterialPageRoute(builder: (_) => const TransportScreen());
          case '/receipts':
            return MaterialPageRoute(builder: (_) => const ReceiptsScreen());
          case '/reports':
            return MaterialPageRoute(builder: (_) => const ReportsScreen());
          case '/sync':
            return MaterialPageRoute(builder: (_) => const SyncScreen());
          case '/farmers':
            return MaterialPageRoute(builder: (_) => const FarmersScreen());
          case '/farmer-loans':
            return MaterialPageRoute(builder: (_) => const FarmerLoansScreen());
          case '/profile':
            return MaterialPageRoute(builder: (_) => const UserProfileScreen());
          case '/settings':
            return MaterialPageRoute(builder: (_) => const SettingsScreen());
          case '/database-manager':
            return MaterialPageRoute(builder: (_) => const DatabaseManagerScreen());
          default:
            return MaterialPageRoute(
              builder: (_) => Scaffold(
                body: Center(
                  child: Text('Route not found: ${settings.name}'),
                ),
              ),
            );
        }
      },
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
        '/settings': (context) => const SettingsScreen(),
        '/database-manager': (context) => const DatabaseManagerScreen(),
        '/error-logs': (context) => const ErrorLogsScreen(),
        '/table-content': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map<String, String>;
          return TableContentScreen(tableName: args['tableName']!);
        },
      },
    );
  }
}