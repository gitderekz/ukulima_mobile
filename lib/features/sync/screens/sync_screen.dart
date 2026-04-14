import 'package:flutter/material.dart';
import '../../../core/services/sync_service.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/stat_card.dart';

class SyncScreen extends StatefulWidget {
  const SyncScreen({super.key});

  @override
  State<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends State<SyncScreen> {
  Map<String, int> syncStats = {};
  bool isOnline = false;
  bool isSyncing = false;
  String syncMessage = '';

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final syncService = SyncService();
    final stats = await syncService.getSyncStats();
    final online = await syncService.hasInternet();

    setState(() {
      syncStats = stats;
      isOnline = online;
    });
  }

  Future<void> _syncDown() async {
    setState(() {
      isSyncing = true;
      syncMessage = 'Downloading data from server...';
    });

    try {
      final syncService = SyncService();
      await syncService.downloadData();

      if (mounted) {
        setState(() {
          isSyncing = false;
          syncMessage = '';
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Data downloaded successfully!'),
            backgroundColor: Colors.green,
          ),
        );

        _loadStats();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isSyncing = false;
          syncMessage = '';
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _syncUp() async {
    if (syncStats['total'] == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No data to upload')),
      );
      return;
    }

    setState(() {
      isSyncing = true;
      syncMessage = 'Uploading data to server...';
    });

    try {
      final syncService = SyncService();
      await syncService.uploadData();

      if (mounted) {
        setState(() {
          isSyncing = false;
          syncMessage = '';
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Data uploaded successfully!'),
            backgroundColor: Colors.green,
          ),
        );

        _loadStats();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isSyncing = false;
          syncMessage = '';
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Sync Data')),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppCard(
                  color: isOnline ? Colors.green[50] : Colors.orange[50],
                  child: Row(
                    children: [
                      Icon(
                        isOnline ? Icons.cloud_done : Icons.cloud_off,
                        color: isOnline ? Colors.green : Colors.orange,
                        size: 32,
                      ),
                      SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isOnline ? 'Online' : 'Offline',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          Text(
                            isOnline
                                ? 'Connected to server'
                                : 'Working offline',
                            style: TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 24),
                Text('Pending Uploads', style: Theme.of(context).textTheme.titleLarge),
                SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  children: [
                    StatCard(
                      title: 'Purchases',
                      value: '${syncStats['purchases'] ?? 0}',
                      icon: Icons.shopping_cart,
                      color: Colors.blue,
                    ),
                    StatCard(
                      title: 'Rebales',
                      value: '${syncStats['rebales'] ?? 0}',
                      icon: Icons.inventory_2,
                      color: Colors.purple,
                    ),
                    StatCard(
                      title: 'Transports',
                      value: '${syncStats['transports'] ?? 0}',
                      icon: Icons.local_shipping,
                      color: Colors.orange,
                    ),
                    StatCard(
                      title: 'Loans',
                      value: '${syncStats['loans'] ?? 0}',
                      icon: Icons.attach_money,
                      color: Colors.green,
                    ),
                  ],
                ),
                SizedBox(height: 32),
                if (isOnline) ...[
                  AppButton(
                    text: 'Download from Server',
                    onPressed: isSyncing ? null : _syncDown,
                    icon: Icons.cloud_download,
                    width: double.infinity,
                  ),
                  SizedBox(height: 12),
                  AppButton(
                    text: 'Upload to Server (${syncStats['total'] ?? 0})',
                    onPressed: isSyncing ? null : _syncUp,
                    icon: Icons.cloud_upload,
                    backgroundColor: Colors.green,
                    width: double.infinity,
                  ),
                ] else ...[
                  AppCard(
                    color: Colors.orange[50],
                    child: Column(
                      children: [
                        Icon(Icons.signal_wifi_off, size: 48, color: Colors.orange),
                        SizedBox(height: 8),
                        Text(
                          'No internet connection',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Data will be synced when online',
                          style: TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (isSyncing)
            Container(
              color: Colors.black54,
              child: Center(
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text(syncMessage),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}


