import 'package:flutter/material.dart';
import '../../../core/database/database_helper.dart';

class DatabaseViewerScreen extends StatefulWidget {
  const DatabaseViewerScreen({super.key});

  @override
  State<DatabaseViewerScreen> createState() => _DatabaseViewerScreenState();
}

class _DatabaseViewerScreenState extends State<DatabaseViewerScreen> {
  List<String> tables = [];
  String? selectedTable;
  List<Map<String, dynamic>> tableData = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadTables();
  }

  Future<void> _loadTables() async {
    setState(() => isLoading = true);

    try {
      final db = await DatabaseHelper.instance.database;
      final result = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' ORDER BY name",
      );

      if (mounted) {
        setState(() {
          tables = result.map((r) => r['name'] as String).toList();
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading tables: $e')),
        );
      }
    }
  }

  Future<void> _loadTableData(String tableName) async {
    setState(() {
      selectedTable = tableName;
      isLoading = true;
    });

    try {
      final db = await DatabaseHelper.instance.database;
      final data = await db.query(tableName, limit: 100);

      if (mounted) {
        setState(() {
          tableData = data;
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Database Viewer'),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () {
              if (selectedTable != null) {
                _loadTableData(selectedTable!);
              } else {
                _loadTables();
              }
            },
          ),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : Row(
              children: [
                Container(
                  width: 200,
                  decoration: BoxDecoration(
                    border: Border(right: BorderSide(color: Colors.grey[300]!)),
                  ),
                  child: ListView.builder(
                    itemCount: tables.length,
                    itemBuilder: (context, index) {
                      final table = tables[index];
                      final isSelected = table == selectedTable;

                      return ListTile(
                        title: Text(
                          table,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight:
                                isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        selected: isSelected,
                        onTap: () => _loadTableData(table),
                      );
                    },
                  ),
                ),
                Expanded(
                  child: selectedTable == null
                      ? Center(child: Text('Select a table to view data'))
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.all(16),
                              child: Text(
                                '$selectedTable (${tableData.length} rows)',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ),
                            Expanded(
                              child: tableData.isEmpty
                                  ? Center(child: Text('No data'))
                                  : SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: SingleChildScrollView(
                                        child: DataTable(
                                          columns: tableData.first.keys
                                              .map((key) => DataColumn(
                                                    label: Text(
                                                      key,
                                                      style: TextStyle(
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                  ))
                                              .toList(),
                                          rows: tableData
                                              .map((row) => DataRow(
                                                    cells: row.values
                                                        .map((value) => DataCell(
                                                              Text(
                                                                value?.toString() ??
                                                                    'NULL',
                                                                style: TextStyle(
                                                                  fontSize: 12,
                                                                ),
                                                              ),
                                                            ))
                                                        .toList(),
                                                  ))
                                              .toList(),
                                        ),
                                      ),
                                    ),
                            ),
                          ],
                        ),
                ),
              ],
            ),
    );
  }
}




