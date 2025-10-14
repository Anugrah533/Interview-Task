import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:totalx_task/model/user_model.dart';

class LazyLoadingProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<UserModel> users = [];
  bool isLoading = false;
  bool hasMore = true;
  DocumentSnapshot? lastDoc;
  static const int pageSize = 10;

  void setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  // Reset pagination
  void reset() {
    users.clear();
    lastDoc = null;
    hasMore = true;
    notifyListeners();
  }

  // Fetch next page
  Future<void> fetchNextPage() async {
    if (isLoading || !hasMore) return;

    setLoading(true);

    Query query = _firestore.collection('users').orderBy('createdAt').limit(pageSize);

    if (lastDoc != null) {
      query = query.startAfterDocument(lastDoc!);
    }

    final snap = await query.get();

    // Ensure all users have createdAt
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
    } else {
      hasMore = false;
    }

    setLoading(false);
  }

  // Refresh all
  Future<void> refresh() async {
    reset();
    await fetchNextPage();
  }
}
