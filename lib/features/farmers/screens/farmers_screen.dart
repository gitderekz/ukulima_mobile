import 'package:flutter/material.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/services/storage_service.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/loading_overlay.dart';
import 'farmer_detail_screen.dart';

class FarmersScreen extends StatefulWidget {
  @override
  _FarmersScreenState createState() => _FarmersScreenState();
}

class _FarmersScreenState extends State<FarmersScreen> {
  List<Map<String, dynamic>> farmers = [];
  List<Map<String, dynamic>> filteredFarmers = [];
  Map<String, dynamic>? currentUser;
  bool isLoading = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadFarmers();
    _searchController.addListener(_filterFarmers);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadFarmers() async {
    setState(() => isLoading = true);

    try {
      final db = await DatabaseHelper.instance.database;
      final user = StorageService.instance.getUser();
      print('user: $user');

      if (user != null) {
        final farmersData = await db.query(
          'farmers',
          where: 'locationId = ?',
          whereArgs: [user['locationId']],
          orderBy: 'firstName ASC',
        );

        setState(() {
          currentUser = user;
          farmers = farmersData;
          filteredFarmers = farmersData;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading farmers: $e')),
      );
    }
  }

  void _filterFarmers() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      filteredFarmers = farmers.where((farmer) {
        final name = '${farmer['firstName']} ${farmer['lastName']}'.toLowerCase();
        final code = farmer['code'].toString().toLowerCase();
        return name.contains(query) || code.contains(query);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Farmers'),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(60),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search farmers by name or code...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),
        ),
      ),
      body: LoadingOverlay(
        isLoading: isLoading,
        child: filteredFarmers.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.people_outline, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text(
                      _searchController.text.isEmpty
                          ? 'No farmers found'
                          : 'No farmers match your search',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              )
            : ListView.builder(
                padding: EdgeInsets.all(16),
                itemCount: filteredFarmers.length,
                itemBuilder: (context, index) {
                  final farmer = filteredFarmers[index];
                  return AppCard(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FarmerDetailScreen(farmer: farmer),
                        ),
                      );
                    },
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: Theme.of(context).primaryColor,
                            child: Text(
                              '${farmer['firstName'][0]}${farmer['lastName'][0]}',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${farmer['firstName']} ${farmer['lastName']}',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Code: ${farmer['code']}',
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Phone: ${farmer['phone']}',
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Total Debt: \$${farmer['totalDebt'].toStringAsFixed(2)}',
                                  style: TextStyle(
                                    color: farmer['totalDebt'] > 0 ? Colors.red : Colors.green,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
