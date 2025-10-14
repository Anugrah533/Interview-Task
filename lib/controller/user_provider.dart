import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:totalx_task/model/user_model.dart';

class UserProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<UserModel> users = [];
  List<UserModel> _originalUsers = [];
  bool isLoading = false;
  bool hasMore = true;
  DocumentSnapshot? lastDoc;
  static const int pageSize = 10;

  void setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  Future<void> addUser(UserModel user) async {
    setLoading(true);
    await _firestore.collection('users').doc(user.id).set({
      ...user.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    setLoading(false);
  }

  Future<void> fetchUsers() async {
    if (isLoading || !hasMore) return;

    setLoading(true);

    Query query = _firestore.collection('users').orderBy('createdAt').limit(pageSize);

    if (lastDoc != null) {
      query = query.startAfterDocument(lastDoc!);
    }

    final snap = await query.get();

    for (var doc in snap.docs) {
      final data = doc.data() as Map<String, dynamic>;
      if (!data.containsKey('createdAt')) {
        await doc.reference.update({'createdAt': FieldValue.serverTimestamp()});
      }
    }

    if (snap.docs.isNotEmpty) {
      lastDoc = snap.docs.last;

      List<UserModel> fetchedUsers = snap.docs
          .map((d) => UserModel.fromMap(d.data() as Map<String, dynamic>))
          .toList();

      users.addAll(fetchedUsers);

      if (_originalUsers.isEmpty) _originalUsers = List.from(users);
    } else {
      hasMore = false;
    }

    setLoading(false);
  }

  Future<void> fetchUsersByPage(int page) async {
    await fetchUsers();
  }

  Future<void> searchUsers(String query) async {
    setLoading(true);

    if (query.isEmpty) {
      users = List.from(_originalUsers);
    } else {
      final snap = await _firestore
          .collection('users')
          .where('name', isEqualTo: query)
          .get();

      users = snap.docs
          .map((d) => UserModel.fromMap(d.data() as Map<String, dynamic>))
          .toList();
    }

    notifyListeners();
    setLoading(false);
  }

  void sortUsersByAge({required bool descending}) {
    users.sort(
            (a, b) => descending ? b.age.compareTo(a.age) : a.age.compareTo(b.age));
    notifyListeners();
  }

  void resetUsersToOriginalOrder() {
    users = List.from(_originalUsers);
    notifyListeners();
  }

  List<UserModel> getOlderUsers() => users.where((u) => u.age >= 60).toList();
  List<UserModel> getYoungerUsers() => users.where((u) => u.age < 60).toList();

  void refresh() {
    users.clear();
    _originalUsers.clear();
    lastDoc = null;
    hasMore = true;
    fetchUsers();
  }
}
