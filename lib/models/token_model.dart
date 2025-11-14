import 'package:cloud_firestore/cloud_firestore.dart';

class TokenModel {
  final String id;
  final String userId;
  final String queueId;
  final int tokenNumber;
  final DateTime createdAt;
  final DateTime? calledAt;
  final DateTime? completedAt;
  final String status; // 'pending', 'called', 'completed'

  TokenModel({
    required this.id,
    required this.userId,
    required this.queueId,
    required this.tokenNumber,
    required this.createdAt,
    this.calledAt,
    this.completedAt,
    required this.status,
  });

  factory TokenModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return TokenModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      queueId: data['queueId'] ?? '',
      tokenNumber: data['tokenNumber'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      calledAt: data['calledAt'] != null
          ? (data['calledAt'] as Timestamp).toDate()
          : null,
      completedAt: data['completedAt'] != null
          ? (data['completedAt'] as Timestamp).toDate()
          : null,
      status: data['status'] ?? 'pending',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'queueId': queueId,
      'tokenNumber': tokenNumber,
      'createdAt': Timestamp.fromDate(createdAt),
      'calledAt': calledAt != null ? Timestamp.fromDate(calledAt!) : null,
      'completedAt':
          completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'status': status,
    };
  }
}
