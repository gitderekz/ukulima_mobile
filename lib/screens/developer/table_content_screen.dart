// lib/screens/developer/table_content_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/database/app_database.dart';
import '../../widgets/common/animated_app_bar.dart';
import '../../widgets/common/loading_indicator.dart';

class TableContentScreen extends StatefulWidget {
  final String tableName;

  const TableContentScreen({
    super.key,
    required this.tableName,
  });

  @override
  State<TableContentScreen> createState() => _TableContentScreenState();
}

class _TableContentScreenState extends State<TableContentScreen> {
  final AppDatabase _database = AppDatabase();

  List<Map<String, dynamic>> _rows = [];
  List<String> _columns = [];
  bool _isLoading = true;
  String _searchQuery = '';
  Map<String, dynamic>? _editingRow;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _loadTableData();
  }

  Future<void> _loadTableData() async {
    setState(() => _isLoading = true);

    try {
      final db = await _database.database;

      // Get table info
      final tableInfo = await db.rawQuery("PRAGMA table_info('${widget.tableName}')");
      _columns = tableInfo.map((col) => col['name'] as String).toList();

      // Get all rows
      final rows = await db.query(widget.tableName);
      _rows = rows;

    } catch (e) {
      _showSnackBar('Failed to load table data: $e', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  List<Map<String, dynamic>> get _filteredRows {
    if (_searchQuery.isEmpty) return _rows;

    return _rows.where((row) {
      return row.values.any((value) {
        return value.toString().toLowerCase().contains(_searchQuery.toLowerCase());
      });
    }).toList();
  }

  Future<void> _deleteRow(Map<String, dynamic> row) async {
    final primaryKey = _columns.first; // Assuming first column is primary key

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Row'),
        content: Text('Are you sure you want to delete this row?\nID: ${row[primaryKey]}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final db = await _database.database;
        await db.delete(
          widget.tableName,
          where: '$primaryKey = ?',
          whereArgs: [row[primaryKey]],
        );

        await _loadTableData();
        _showSnackBar('Row deleted successfully');
      } catch (e) {
        _showSnackBar('Failed to delete row: $e', isError: true);
      }
    }
  }

  Future<void> _updateRow(Map<String, dynamic> row) async {
    final primaryKey = _columns.first;
    final primaryValue = row[primaryKey];

    final updatedData = <String, dynamic>{};

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit Row ID: $primaryValue'),
        content: SizedBox(
          width: double.maxFinite,
          child: Form(
            key: _formKey,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _columns.length,
              itemBuilder: (context, index) {
                final column = _columns[index];
                final controller = TextEditingController(
                  text: row[column]?.toString() ?? '',
                );

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextFormField(
                    controller: controller,
                    decoration: InputDecoration(
                      labelText: column,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    enabled: index != 0, // Disable primary key editing
                    onChanged: (value) => updatedData[column] = value,
                  ),
                );
              },
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (updatedData.isNotEmpty) {
                try {
                  final db = await _database.database;
                  await db.update(
                    widget.tableName,
                    updatedData,
                    where: '$primaryKey = ?',
                    whereArgs: [primaryValue],
                  );

                  Navigator.pop(context);
                  await _loadTableData();
                  _showSnackBar('Row updated successfully');
                } catch (e) {
                  _showSnackBar('Failed to update row: $e', isError: true);
                }
              } else {
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _copyRow(Map<String, dynamic> row) {
    final buffer = StringBuffer();
    for (final column in _columns) {
      buffer.writeln('$column: ${row[column]}');
    }

    Clipboard.setData(ClipboardData(text: buffer.toString()));
    _showSnackBar('Row copied to clipboard');
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showRowDetails(Map<String, dynamic> row) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            AppBar(
              title: const Text('Row Details'),
              backgroundColor: Colors.transparent,
              elevation: 0,
              actions: [
                IconButton(
                  icon: const Icon(Icons.copy),
                  onPressed: () {
                    _copyRow(row);
                    Navigator.pop(context);
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _columns.length,
                itemBuilder: (context, index) {
                  final column = _columns[index];
                  final value = row[column]?.toString() ?? 'NULL';

                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(
                        column,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: SelectableText(
                        value,
                        style: TextStyle(
                          color: value == 'NULL' ? Colors.grey : null,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AnimatedAppBar(
        title: widget.tableName,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadTableData,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Column(
        children: [
          // Table Info
          Container(
            padding: const EdgeInsets.all(16),
            color: theme.colorScheme.primaryContainer.withOpacity(0.2),
            child: Row(
              children: [
                Icon(Icons.table_chart, color: theme.colorScheme.primary),
                const SizedBox(width: 12),
                Text(
                  '${_filteredRows.length} rows, ${_columns.length} columns',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),

          // Search Bar
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search in table...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () => setState(() => _searchQuery = ''),
                )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: theme.cardColor,
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
          ),

          // Column Headers
          if (_columns.isNotEmpty)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceVariant,
                borderRadius: BorderRadius.circular(8),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ..._columns.map((col) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: Text(
                        col,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    )),
                    const SizedBox(width: 100),
                    const Text(
                      'Actions',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 8),

          // Table Rows
          Expanded(
            child: _isLoading
                ? const Center(child: LoadingIndicator())
                : _filteredRows.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.table_rows, size: 48, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text(
                    _searchQuery.isEmpty ? 'No data' : 'No matching rows',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _filteredRows.length,
              itemBuilder: (context, index) {
                final row = _filteredRows[index];
                return _buildRowCard(row, theme);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRowCard(Map<String, dynamic> row, ThemeData theme) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: InkWell(
        onTap: () => _showRowDetails(row),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Data preview (first few columns)
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _columns.take(3).map((col) {
                      final value = row[col]?.toString() ?? 'NULL';
                      return Container(
                        margin: const EdgeInsets.only(right: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              col,
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey.shade500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              value.length > 20 ? '${value.substring(0, 20)}...' : value,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),

              // Action Buttons
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.copy, size: 18),
                    onPressed: () => _copyRow(row),
                    tooltip: 'Copy',
                    visualDensity: VisualDensity.compact,
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit, size: 18),
                    onPressed: () => _updateRow(row),
                    tooltip: 'Edit',
                    visualDensity: VisualDensity.compact,
                  ),
                  IconButton(
                    icon: Icon(Icons.delete, size: 18, color: Colors.red.shade400),
                    onPressed: () => _deleteRow(row),
                    tooltip: 'Delete',
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}