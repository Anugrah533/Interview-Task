import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:totalx_task/model/user_model.dart';

class Search_User_Provider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<UserModel> searchResults = [];
  bool isSearching = false;

  void setSearching(bool value) {
    isSearching = value;
    notifyListeners();
  }

  Future<void> searchUsers(String query) async {
    setSearching(true);

    if (query.isEmpty) {
      searchResults = [];
    } else {
      // Search by name
      final snapName = await _firestore
          .collection('users')
          .where('name', isEqualTo: query)
          .get();

      // Search by phone
      final snapPhone = await _firestore
          .collection('users')
          .where('phone', isEqualTo: query)
          .get();

      // Merge results and remove duplicates
      final Map<String, UserModel> uniqueResults = {};
      for (var doc in [...snapName.docs, ...snapPhone.docs]) {
        uniqueResults[doc.id] =
            UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }

      searchResults = uniqueResults.values.toList();
    }

    notifyListeners();
    setSearching(false);
  }

  void clearSearch() {
    searchResults = [];
    notifyListeners();
  }
}
