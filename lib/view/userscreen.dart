import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:totalx_task/controller/user_provider.dart';
import 'package:totalx_task/model/user_model.dart';

class UserScreen extends StatefulWidget {
  const UserScreen({super.key});

  @override
  State<UserScreen> createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _sortDescending = false;

  @override
  void initState() {
    super.initState();
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    userProvider.fetchUsers();
  }

  void _toggleSort(UserProvider provider) {
    setState(() {
      _sortDescending = !_sortDescending;
    });
    provider.sortUsersByAge(descending: _sortDescending);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              Provider.of<UserProvider>(context, listen: false).refresh();
            },
          ),
        ],
      ),
      body: Consumer<UserProvider>(
        builder: (context, provider, child) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          hintText: 'Search by name',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.search),
                        ),
                        onChanged: (value) {
                          provider.searchUsers(value.trim());
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    IconButton(
                      icon: Icon(
                        _sortDescending
                            ? Icons.arrow_downward
                            : Icons.arrow_upward,
                      ),
                      onPressed: () => _toggleSort(provider),
                    ),
                  ],
                ),
              ),
              provider.isLoading
                  ? const Expanded(
                  child: Center(child: CircularProgressIndicator()))
                  : Expanded(
                child: provider.users.isEmpty
                    ? const Center(child: Text('No users found'))
                    : ListView.builder(
                  itemCount: provider.users.length,
                  itemBuilder: (context, index) {
                    final user = provider.users[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundImage: user.imageUrl!.isNotEmpty
                            ? NetworkImage(
                            'https://firebasestorage.googleapis.com/v0/b/YOUR_FIREBASE_PROJECT.appspot.com/o/user_images%2F${user.imageUrl}?alt=media')
                            : null,
                        child: user.imageUrl!.isEmpty
                            ? const Icon(Icons.person)
                            : null,
                      ),
                      title: Text(user.name),
                      subtitle: Text(
                          'Age: ${user.age} | Phone: ${user.phone}'),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
