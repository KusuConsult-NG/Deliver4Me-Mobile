import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService;
  final FlutterSecureStorage _storage;

  AuthProvider({ApiService? apiService, FlutterSecureStorage? storage})
    : _apiService = apiService ?? ApiService(),
      _storage = storage ?? const FlutterSecureStorage();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Map<String, dynamic>? _user;
  Map<String, dynamic>? get user => _user;

  bool get isAuthenticated => _user != null;

  Future<void> login(String phone, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.post('/auth/login', {
        'phone': phone,
        'password': password,
      }, withToken: false);

      if (response['success'] == true) {
        final data = response['data'];
        await _saveAuthData(data);
        await updateFcmToken();
      }
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signup({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String role,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.post('/auth/signup', {
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
        'role': role,
      }, withToken: false);

      if (response['success'] == true) {
        final data = response['data'];
        await _saveAuthData(data);
        await updateFcmToken();
      }
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _saveAuthData(Map<String, dynamic> data) async {
    final accessToken = data['accessToken'];
    final user = data['user'];

    await _storage.write(key: 'accessToken', value: accessToken);
    _user = user;
  }

  Future<void> logout() async {
    await _storage.delete(key: 'accessToken');
    _user = null;
    notifyListeners();
  }

  Future<bool> tryAutoLogin() async {
    final token = await _storage.read(key: 'accessToken');
    if (token == null) return false;

    if (JwtDecoder.isExpired(token)) {
      await logout();
      return false;
    }

    try {
      final response = await _apiService.get('/users/profile');
      _user = response['data'] ?? response;
      notifyListeners();
      updateFcmToken(); // Fire and forget
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> updateProfile({
    String? name,
    String? phone,
    String? avatarUrl,
    Map<String, dynamic>? vehicle,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final body = <String, dynamic>{};
      if (name != null) {
        body['name'] = name;
      }
      if (phone != null) {
        body['phone'] = phone;
      }
      if (avatarUrl != null) {
        body['avatarUrl'] = avatarUrl;
      }
      if (vehicle != null) {
        body['vehicle'] = vehicle;
      }

      final response = await _apiService.patch('/users/profile', body);

      if (response['success'] == true) {
        _user = response['data'];
        await _saveAuthData({
          'accessToken': await _storage.read(key: 'accessToken'),
          'user': _user,
        });
      }
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateFcmToken([String? token]) async {
    try {
      final fcmToken = token ?? await FirebaseMessaging.instance.getToken();
      if (fcmToken != null) {
        debugPrint("Updating FCM Token: $fcmToken");
        await _apiService.post('/users/fcm-token', {'fcmToken': fcmToken});
      }
    } catch (e) {
      debugPrint("Failed to update FCM token: $e");
    }
  }

  Future<void> toggleDriverStatus(bool isOnline) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _apiService.patch('/users/status', {
        'isOnline': isOnline,
      });

      if (response['success'] == true) {
        // Update local user object
        if (_user != null) {
          final updatedUser = Map<String, dynamic>.from(_user!);
          updatedUser['isOnline'] = isOnline;
          _user = updatedUser;
          await _saveAuthData({
            'accessToken': await _storage.read(key: 'accessToken'),
            'user': _user,
          });
        }
      }
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    Future<void> uploadProfileImage(File imageFile) async {
      _isLoading = true;
      notifyListeners();

      try {
        final response = await _apiService.uploadFile(
          '/users/upload-avatar',
          imageFile,
          'avatar',
        );

        if (response['success'] == true) {
          // Assume backend returns new user object or url
          // Refresh profile to be safe
          await tryAutoLogin();
        }
      } catch (e) {
        rethrow;
      } finally {
        _isLoading = false;
        notifyListeners();
      }
    }
  }
}
