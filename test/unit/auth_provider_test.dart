import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:deliver4me_mobile/core/services/api_service.dart';
import 'package:deliver4me_mobile/core/providers/auth_provider.dart';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// Generate mocks
@GenerateMocks([ApiService, FlutterSecureStorage])
import 'auth_provider_test.mocks.dart';

void main() {
  late AuthProvider authProvider;
  late MockApiService mockApiService;
  late MockFlutterSecureStorage mockStorage;

  setUp(() {
    mockApiService = MockApiService();
    mockStorage = MockFlutterSecureStorage();

    // Stub write for login test (usually writes accessToken and user)
    when(
      mockStorage.write(key: anyNamed('key'), value: anyNamed('value')),
    ).thenAnswer((_) async {});

    // We need to inject the mock into AuthProvider.
    // However, AuthProvider instantiates ApiService internally.
    // We should refactor AuthProvider to accept ApiService in constructor for testing.
    // For now, assuming we can't easily refactor without breaking DI pattern used in main.dart,
    // we might need to rely on integration tests or minor refactor.
    // Let's perform a minor refactor to allow dependency injection.
    authProvider = AuthProvider(
      apiService: mockApiService,
      storage: mockStorage,
    );
  });

  group('AuthProvider Tests', () {
    test('login success updates user state', () async {
      // Arrange
      when(
        mockApiService.post('/auth/login', any, withToken: false),
      ).thenAnswer(
        (_) async => {
          'success': true,
          'data': {
            'accessToken': 'token123',
            'user': {'id': '1', 'name': 'Test User', 'role': 'SHIPPER'},
          },
        },
      );

      // Act
      await authProvider.login('user@test.com', 'password');

      // Assert
      expect(authProvider.isAuthenticated, true);
      expect(authProvider.user?['name'], 'Test User');
      verify(
        mockApiService.post('/auth/login', any, withToken: false),
      ).called(1);
    });

    test('login failure throws exception', () async {
      // Arrange
      when(
        mockApiService.post('/auth/login', any, withToken: false),
      ).thenThrow(Exception('Invalid credentials'));

      // Act & Assert
      expect(
        () => authProvider.login('user@test.com', 'wrong'),
        throwsA(isA<Exception>()),
      );
      expect(authProvider.isAuthenticated, false);
    });
  });
}
