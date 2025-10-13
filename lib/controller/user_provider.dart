import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:totalx_task/model/user_model.dart';


class UserProvider extends ChangeNotifier {

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<UserModel> users = [];
  bool isLoading = false;
  DocumentSnapshot? lastDoc;
  static const int pageSize = 10;

  void setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }
  void setLdoading(bool value) {
    isLoading = value;
    notifyListeners();
  }


  Future<void> addUser(UserModel user) async {
    setLoading(true);
    await _firestore.collection('users').doc(user.id).set(user.toMap());
    setLoading(false);
  }

  Future<void> fetchUsers() async {
    if (isLoading) return;
    setLoading(true);

    Query q = _firestore
        .collection('users')
        .orderBy('createdAt')
        .limit(pageSize);

    if (lastDoc != null) q = q.startAfterDocument(lastDoc!);

    final snap = await q.get();
    if (snap.docs.isNotEmpty) lastDoc = snap.docs.last;

    users.addAll(snap.docs
        .map((d) => UserModel.fromMap(d.data() as Map<String, dynamic>))
        .toList());

    setLoading(false);
  }

  Future<void> searchUsers(String query) async {
    setLoading(true);
    final snap = await _firestore
        .collection('users')
        .where('name', isEqualTo: query)
        .get();

    users = snap.docs
        .map((d) => UserModel.fromMap(d.data() as Map<String, dynamic>))
        .toList();
    setLoading(false);
  }

  List<UserModel> getOlderUsers() => users.where((u) => u.age >= 60).toList();
  List<UserModel> getYoungerUsers() => users.where((u) => u.age < 60).toList();


  void sortUsersByAge({required bool descending}) {
    users.sort((a, b) => descending ? b.age.compareTo(a.age) : a.age.compareTo(b.age));
    notifyListeners();
  }

  void resetUsersToOriginalOrder() {
    fetchUsers();
  }

}


