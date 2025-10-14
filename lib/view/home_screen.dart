import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:totalx_task/controller/auth_provider.dart';
import 'package:totalx_task/controller/user_provider.dart';
import 'package:totalx_task/view/widget/user_list_item.dart';

import '../controller/search_user_provider.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  String _selectedSortOption = 'All';
  final ScrollController _scrollController = ScrollController();
  int _currentPage = 1;

  @override
  void initState() {
    super.initState();
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    userProvider.fetchUsers();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 50 &&
          !userProvider.isLoading &&
          userProvider.hasMore) {
        userProvider.fetchUsers();
      }
    });

    _scrollController.addListener(_paginationListener);
  }

  void _paginationListener() {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 100 &&
        !userProvider.isLoading &&
        userProvider.hasMore) {
      _fetchNextPage();
    }
  }

  Future<void> _fetchNextPage() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    _currentPage++;
    await userProvider.fetchUsersByPage(_currentPage);
  }

  Widget _buildSortOption(String option) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedSortOption = option;
        });
        Navigator.of(context).pop();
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
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
        userProvider.resetUsersToOriginalOrder();
        break;
      case 'Age: Elder':
        userProvider.sortUsersByAge(descending: true);
        break;
      case 'Age: Younger':
        userProvider.sortUsersByAge(descending: false);
        break;
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_paginationListener);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final searchProvider = Provider.of<Search_User_Provider>(context);

    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 10),
            Container(
              color: Colors.black,
              height: 69,
              child: Padding(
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
            SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(color: Colors.grey, width: 1),
                      ),
                      child: TextFormField(
                        controller: _searchController,
                        textCapitalization: TextCapitalization.words,
                        decoration: InputDecoration(
                          prefixIcon:
                          Icon(Icons.search, color: Colors.grey[600]),
                          hintText: 'Search by Name or Phone',
                          hintStyle: TextStyle(color: Colors.grey[600]),
                          border: InputBorder.none,
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                            icon: Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              searchProvider.clearSearch();
                            },
                          )
                              : null,
                        ),
                        onFieldSubmitted: (value) {
                          searchProvider.searchUsers(value.trim());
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
                      icon:
                      const Icon(Icons.sort, color: Colors.white, size: 22),
                      onPressed: _showSortDialog,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Text(
                "Users Lists",
                style: TextStyle(fontFamily: "A", fontSize: 15),
              ),
            ),
            Expanded(
              child: searchProvider.isSearching
                  ? Center(child: CircularProgressIndicator())
                  : ListView.builder(
                controller: _scrollController,
                itemCount: searchProvider.searchResults.isNotEmpty
                    ? searchProvider.searchResults.length
                    : userProvider.users.length +
                    (userProvider.hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (searchProvider.searchResults.isNotEmpty) {
                    return UserListItem(
                        searchProvider.searchResults[index]);
                  } else if (index < userProvider.users.length) {
                    return UserListItem(userProvider.users[index]);
                  } else {
                    return Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          Navigator.pushNamed(context, '/add_user').then((_) {
            userProvider.refresh();
          });
        },
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 6,
        child: Icon(Icons.add, size: 28),
      ),
    );
  }
}
