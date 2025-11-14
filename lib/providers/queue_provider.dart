import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/queue_model.dart';
import '../models/token_model.dart';

class QueueProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  FirebaseFirestore get firestore => _firestore;

  List<QueueModel> _queues = [];
  QueueModel? _currentQueue;
  TokenModel? _currentToken;

  List<QueueModel> get queues => _queues;
  QueueModel? get currentQueue => _currentQueue;
  TokenModel? get currentToken => _currentToken;

  void setCurrentQueue(QueueModel queue) {
    _currentQueue = queue;
    notifyListeners();
  }

  Stream<List<QueueModel>> getQueues() {
    return _firestore.collection('queues').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => QueueModel.fromFirestore(doc)).toList();
    });
  }

  Stream<QueueModel?> getQueue(String queueId) {
    return _firestore.collection('queues').doc(queueId).snapshots().map((doc) {
      if (doc.exists) {
        return QueueModel.fromFirestore(doc);
      }
      return null;
    });
  }

  Stream<TokenModel?> getUserToken(String userId, String queueId) {
    return _firestore
        .collection('tokens')
        .where('userId', isEqualTo: userId)
        .where('queueId', isEqualTo: queueId)
        .where('status', whereIn: ['pending', 'called'])
        .snapshots()
        .map((snapshot) {
          if (snapshot.docs.isNotEmpty) {
            return TokenModel.fromFirestore(snapshot.docs.first);
          }
          return null;
        });
  }

  Future<TokenModel?> generateToken(String userId, String queueId) async {
    try {
      DocumentReference queueRef = _firestore.collection('queues').doc(queueId);
      DocumentSnapshot queueDoc = await queueRef.get();
      if (!queueDoc.exists) return null;

      QueueModel queue = QueueModel.fromFirestore(queueDoc);
      int nextToken = (queue.pendingTokens.isNotEmpty
              ? queue.pendingTokens.last
              : queue.currentToken) +
          1;

      // Add to pending tokens
      await queueRef.update({
        'pendingTokens': FieldValue.arrayUnion([nextToken])
      });

      // Create token document
      DocumentReference tokenRef = _firestore.collection('tokens').doc();
      TokenModel token = TokenModel(
        id: tokenRef.id,
        userId: userId,
        queueId: queueId,
        tokenNumber: nextToken,
        createdAt: DateTime.now(),
        status: 'pending',
      );
      await tokenRef.set(token.toFirestore());

      _currentToken = token;
      notifyListeners();
      return token;
    } catch (e) {
      print('Error generating token: $e');
      return null;
    }
  }

  Future<void> callNextToken(String queueId) async {
    try {
      DocumentReference queueRef = _firestore.collection('queues').doc(queueId);
      await _firestore.runTransaction((transaction) async {
        DocumentSnapshot queueDoc = await transaction.get(queueRef);
        if (!queueDoc.exists) return;

        QueueModel queue = QueueModel.fromFirestore(queueDoc);
        if (queue.pendingTokens.isEmpty) return;

        int nextToken = queue.pendingTokens.first;
        List<int> updatedPending = List.from(queue.pendingTokens)..removeAt(0);

        // Update queue
        transaction.update(queueRef, {
          'currentToken': nextToken,
          'pendingTokens': updatedPending,
        });

        // Update token status
        QuerySnapshot tokenQuery = await _firestore
            .collection('tokens')
            .where('queueId', isEqualTo: queueId)
            .where('tokenNumber', isEqualTo: nextToken)
            .get();
        if (tokenQuery.docs.isNotEmpty) {
          transaction.update(tokenQuery.docs.first.reference, {
            'status': 'called',
            'calledAt': Timestamp.now(),
          });
        }
      });
    } catch (e) {
      print('Error calling next token: $e');
    }
  }

  Future<void> completeCurrentToken(String queueId) async {
    try {
      DocumentReference queueRef = _firestore.collection('queues').doc(queueId);
      await _firestore.runTransaction((transaction) async {
        DocumentSnapshot queueDoc = await transaction.get(queueRef);
        if (!queueDoc.exists) return;

        QueueModel queue = QueueModel.fromFirestore(queueDoc);
        int currentToken = queue.currentToken;

        // Update token status
        QuerySnapshot tokenQuery = await _firestore
            .collection('tokens')
            .where('queueId', isEqualTo: queueId)
            .where('tokenNumber', isEqualTo: currentToken)
            .get();
        if (tokenQuery.docs.isNotEmpty) {
          transaction.update(tokenQuery.docs.first.reference, {
            'status': 'completed',
            'completedAt': Timestamp.now(),
          });
        }
      });
    } catch (e) {
      print('Error completing token: $e');
    }
  }

  Future<void> toggleQueueStatus(String queueId, bool isActive) async {
    try {
      await _firestore.collection('queues').doc(queueId).update({
        'isActive': isActive,
      });
    } catch (e) {
      print('Error toggling queue status: $e');
    }
  }
}
