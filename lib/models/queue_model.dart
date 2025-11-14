import 'package:cloud_firestore/cloud_firestore.dart';

class QueueModel {
  final String id;
  final String name;
  final String description;
  final String adminId;
  final int currentToken;
  final List<int> pendingTokens;
  final bool isActive;
  final int avgProcessingTime; // in minutes
  final DateTime createdAt;

  QueueModel({
    required this.id,
    required this.name,
    required this.description,
    required this.adminId,
    required this.currentToken,
    required this.pendingTokens,
    required this.isActive,
    required this.avgProcessingTime,
    required this.createdAt,
  });

  factory QueueModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return QueueModel(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      adminId: data['adminId'] ?? '',
      currentToken: data['currentToken'] ?? 0,
      pendingTokens: List<int>.from(data['pendingTokens'] ?? []),
      isActive: data['isActive'] ?? true,
      avgProcessingTime: data['avgProcessingTime'] ?? 5,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'adminId': adminId,
      'currentToken': currentToken,
      'pendingTokens': pendingTokens,
      'isActive': isActive,
      'avgProcessingTime': avgProcessingTime,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  int get pendingCount => pendingTokens.length;

  int calculateETA(int userToken) {
    int position = pendingTokens.indexOf(userToken);
    if (position == -1) return 0;
    return avgProcessingTime * (position + 1);
  }
}
