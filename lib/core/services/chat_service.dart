import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:deliver4me_mobile/core/services/api_service.dart';
import 'package:flutter/material.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ApiService _apiService;

  ChatService(this._apiService);

  // Send a message
  Future<void> sendMessage({
    required String jobId,
    required String text,
    required String senderId,
    required String senderName,
    required String peerId,
  }) async {
    try {
      await _firestore
          .collection('chats')
          .doc(jobId)
          .collection('messages')
          .add({
            'text': text,
            'senderId': senderId,
            'senderName': senderName,
            'timestamp': FieldValue.serverTimestamp(),
          });

      // Update last message
      await _firestore.collection('chats').doc(jobId).set({
        'lastMessage': text,
        'lastMessageTime': FieldValue.serverTimestamp(),
        'participants': FieldValue.arrayUnion([senderId, peerId]),
      }, SetOptions(merge: true));

      // Trigger Notification
      _apiService
          .post('/notifications/chat', {
            'targetUserId': peerId,
            'title': 'New Message from $senderName',
            'body': text,
            'jobId': jobId, // Keep for backward compat/legacy
            'data': {
              'type': 'chat_message',
              'jobId': jobId,
              'senderId': senderId,
              'senderName': senderName,
            },
          })
          .catchError((e) {
            // Log error but don't fail the message send
            debugPrint('Error sending notification: $e');
          });
    } catch (e) {
      throw Exception('Error sending message: $e');
    }
  }

  // Get messages stream
  Stream<QuerySnapshot> getMessages(String jobId) {
    return _firestore
        .collection('chats')
        .doc(jobId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots();
  }
}
