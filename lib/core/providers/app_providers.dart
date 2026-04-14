import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../services/sync_service.dart';

class AppProviders {
  static List<SingleChildWidget> get providers => [
    Provider<StorageService>(create: (_) => StorageService.instance),
    Provider<AuthService>(create: (_) => AuthService()),
    Provider<SyncService>(create: (_) => SyncService()),
  ];
}
