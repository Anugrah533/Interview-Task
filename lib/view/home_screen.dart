import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:totalx_task/controller/auth_provider.dart';
import 'package:totalx_task/controller/user_provider.dart';
import 'package:totalx_task/view/widget/user_list_item.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  final _searchController = TextEditingController();
  String _selectedSortOption = 'All'; // Default sort option

  @override
  void initState() {
    super.initState();
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    userProvider.fetchUsers();
  }


  Widget _buildSortOption(String option) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedSortOption = option;
        });
        Navigator.of(context).pop();
        // Here you can add sorting logic based on the selected option
        _applySorting(option);
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
        child: Row(
          children: [
            Icon(
              _selectedSortOption == option
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: _selectedSortOption == option ? Colors.blue : Colors.grey,
              size: 20,
            ),
            SizedBox(width: 12),
            Text(option, style: TextStyle(color: Colors.black, fontSize: 16)),
          ],
        ),
      ),
    );
  }


  void _showSortDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Sort',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildSortOption('All'),
              SizedBox(height: 8),
              _buildSortOption('Age: Elder'),
              SizedBox(height: 8),
              _buildSortOption('Age: Younger'),
            ],
          ),
        );
      },
    );
  }


  void _applySorting(String sortOption) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    switch (sortOption) {
      case 'All':
      // Reset to original order
        userProvider.resetUsersToOriginalOrder();
        break;
      case 'Age: Elder':
      // Sort by age descending (oldest first)
        userProvider.sortUsersByAge(descending: true);
        break;
      case 'Age: Younger':
      // Sort by age ascending (youngest first)
        userProvider.sortUsersByAge(descending: false);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: SafeArea(
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 10,),
          Container(
            color: Colors.black,
            height: 69,
            child:  Padding(
              padding: const EdgeInsets.all(15.0),
              child: Row(
                children: [
                  Icon(Icons.location_on, color: Colors.white, size: 18),
                  SizedBox(width: 6),
                  Text(
                    "Nilambur",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        
          const SizedBox(height: 20),
        
          // 🔹 Search bar and sort button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                // Search field
                Expanded(
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color: Colors.grey, // 👈 grey border color
                        width: 1,
                      ),
                    ),
                    child: TextFormField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
                        hintText: 'Search by Name',
                        hintStyle: TextStyle(color: Colors.grey[600]),
                        border: InputBorder.none,
                        //contentPadding:  EdgeInsets.symmetric(vertical: 8),
                      ),
                      onFieldSubmitted: (value) {
                        userProvider.searchUsers(value.trim());
                      },
                    ),
                  ),
                ),
        
                SizedBox(width: 8),
        
                Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: IconButton(
                    icon: const Icon(
                      Icons.sort,
                      color: Colors.white,
                      size: 22,
                    ),
                    onPressed: _showSortDialog,
                  ),
                ),
              ],
            ),
          ),
        
          // SizedBox(height: 15),
        
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Text("Users Lists",
              style: TextStyle(
                fontFamily: "A",
                fontSize: 15
              ),
            ),
          ),
        
          // 🔹 User list (your existing logic)
          Expanded(
            child: ListView.builder(
              itemCount: userProvider.users.length + 1,
              itemBuilder: (context, index) {
                if (index < userProvider.users.length) {
                  return UserListItem(userProvider.users[index]);
                } else {
                  userProvider.fetchUsers();
                  return const Center(child: CircularProgressIndicator());
                }
              },
            ),
          ),
        ],
        ),
      ),

    floatingActionButton: FloatingActionButton(
      onPressed: () => Navigator.pushNamed(context, '/add_user'),
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
      elevation: 6,
      child: Icon(Icons.add, size: 28),
    ),
    );
  }
}
