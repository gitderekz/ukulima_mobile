import 'package:flutter/material.dart';
import '../../../core/services/error_logger.dart';
import '../../../shared/widgets/app_card.dart';
import 'package:intl/intl.dart';

class ErrorLogsScreen extends StatefulWidget {
  const ErrorLogsScreen({super.key});

  @override
  State<ErrorLogsScreen> createState() => _ErrorLogsScreenState();
}

class _ErrorLogsScreenState extends State<ErrorLogsScreen> {
  List<Map<String, dynamic>> errors = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadErrors();
  }

  Future<void> _loadErrors() async {
    setState(() => isLoading = true);

    final errorsList = await ErrorLogger.getAllErrors();

    setState(() {
      errors = errorsList;
      isLoading = false;
    });
  }

  Future<void> _clearErrors() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Clear All Errors'),
        content: Text('Are you sure you want to clear all error logs?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ErrorLogger.clearErrors();
      _loadErrors();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Error Logs'),
        actions: [
          if (errors.isNotEmpty)
            IconButton(
              icon: Icon(Icons.delete_sweep),
              onPressed: _clearErrors,
            ),
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _loadErrors,
          ),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : errors.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.check_circle_outline,
                        size: 64,
                        color: Colors.green,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'No errors logged',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: errors.length,
                  itemBuilder: (context, index) {
                    final error = errors[index];
                    final timestamp = DateTime.parse(error['timestamp']);
                    final formattedTime =
                        DateFormat('MMM dd, yyyy HH:mm:ss').format(timestamp);

                    return AppCard(
                      padding: EdgeInsets.all(12),
                      color: Colors.red[50],
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.error, color: Colors.red, size: 20),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  formattedTime,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          Text(
                            error['message'] ?? 'Unknown error',
                            style: TextStyle(fontSize: 14),
                          ),
                          if (error['stackTrace'] != null) ...[
                            SizedBox(height: 8),
                            ExpansionTile(
                              title: Text(
                                'Stack Trace',
                                style: TextStyle(fontSize: 12),
                              ),
                              children: [
                                Container(
                                  padding: EdgeInsets.all(8),
                                  color: Colors.grey[200],
                                  child: Text(
                                    error['stackTrace'],
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontFamily: 'monospace',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}

