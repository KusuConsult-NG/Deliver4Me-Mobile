import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import '../providers/auth_provider.dart';
import '../../features/chat/chat_screen.dart';
import '../globals.dart';

// Top-level function for handling background messages
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint("Handling a background message: ${message.messageId}");
}

class NotificationService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  Future<void> initialize() async {
    // Request permission (iOS/Android 13+)
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    debugPrint('User granted permission: ${settings.authorizationStatus}');

    // Register background handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Get Token
    final token = await _firebaseMessaging.getToken();
    debugPrint('FCM Token: $token');
    if (token != null) {
      // Sync with backend
      await AuthProvider().updateFcmToken(token);
    }

    // Handle Tap on Notification (Background/Terminated state handled by simple launch usually, but onMessageOpenedApp is for background->foreground transition)
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessage);

    // Check if app was opened from a terminated state
    final initialMessage = await _firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      _handleMessage(initialMessage);
    }
  }

  void _handleMessage(RemoteMessage message) async {
    debugPrint('Handling message open: ${message.data}');

    if (message.data['type'] == 'chat_message') {
      final jobId = message.data['jobId'];
      final senderId = message.data['senderId'];
      final senderName = message.data['senderName'];

      if (jobId != null && senderId != null) {
        // Fetch User ID from token
        String currentUserId = 'unknown';
        try {
          final storage = FlutterSecureStorage();
          final token = await storage.read(key: 'accessToken');
          if (token != null) {
            final decoded = JwtDecoder.decode(token);
            currentUserId = decoded['id'] ?? decoded['sub'] ?? 'unknown';
          }
        } catch (e) {
          debugPrint('Error decoding token: $e');
        }

        navigatorKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => ChatScreen(
              jobId: jobId,
              currentUserId: currentUserId,
              senderName: 'Me',
              peerName: senderName ?? 'Chat',
              peerId: senderId,
            ),
          ),
        );
      }
    }
  }
}
