import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart' show SingleChildWidget;
import 'app.dart';
import 'core/database/database_helper.dart';
import 'core/services/storage_service.dart';
import 'core/utils/logger.dart';
import 'dart:io';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize logger
  AppLogger.init();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // ✅ ADD THIS (Linux/Desktop fix)
  if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  // // Manual reset
  // await DatabaseHelper.instance.resetDatabase();
  // Initialize database
  await DatabaseHelper.instance.database;

  // Initialize storage
  await StorageService.instance.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final providers = <SingleChildWidget>[
      Provider<StorageService>(
        create: (_) => StorageService.instance,
      ),
      // Add providers here later, example:
      // ChangeNotifierProvider(create: (_) => AuthProvider()),
      // ChangeNotifierProvider(create: (_) => UserProvider()),
    ];
    // return MultiProvider(
    //   providers: [
    //     // Add all providers here
    //   ],
    //   child: const UkulimaApp(),
    // );
    return providers.isEmpty
        ? const UkulimaApp()
        : MultiProvider(
      providers: providers,
      child: const UkulimaApp(),
    );
  }
}
