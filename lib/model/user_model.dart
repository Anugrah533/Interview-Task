import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String name;
  final String phone;
  final int age;
  final String? imageUrl;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.age,
    this.imageUrl,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'phone': phone,
    'age': age,
    'imageUrl': imageUrl,
    'createdAt': createdAt.toUtc(),
  };

  factory UserModel.fromMap(Map<String, dynamic> m) => UserModel(
    id: m['id'],
    name: m['name'],
    phone: m['phone'],
    age: (m['age'] as num).toInt(),
    imageUrl: m['imageUrl'],
    createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
  );
}
