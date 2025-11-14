import 'package:cloud_firestore/cloud_firestore.dart';

class AdminModel {
  final String id;
  final String email;
  final String name;
  final String phone;
  final List<String> queueIds;
  final DateTime createdAt;

  AdminModel({
    required this.id,
    required this.email,
    required this.name,
    required this.phone,
    required this.queueIds,
    required this.createdAt,
  });

  factory AdminModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return AdminModel(
      id: doc.id,
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      queueIds: List<String>.from(data['queueIds'] ?? []),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'name': name,
      'phone': phone,
      'queueIds': queueIds,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
