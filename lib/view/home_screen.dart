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

  @override
  void initState() {
    super.initState();
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    userProvider.fetchUsers();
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
                    icon: const Icon(Icons.sort, color: Colors.white, size: 22),
                    onPressed: () {},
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
