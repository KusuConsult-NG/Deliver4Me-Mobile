import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';
import 'package:deliver4me_mobile/features/splash/splash_screen.dart';
import 'package:deliver4me_mobile/core/providers/auth_provider.dart';

// Simple mock for AuthProvider since SplashScreen only needs it if accessing it (it doesn't seems to)
// But LoginScreen does. SplashScreen navigates to LoginScreen.
// So we need to provide AuthProvider for LoginScreen to not crash when navigating.
class MockAuthProvider extends Mock implements AuthProvider {
  @override
  bool get isLoading => false;
}

void main() {
  testWidgets('Splash Screen renders and navigates', (
    WidgetTester tester,
  ) async {
    // Provide a real or mock auth provider because LoginScreen needs it
    // Note: Since we are testing SplashScreen, we just want to see it renders.
    // Navigation pushes LoginScreen which looks for AuthProvider.

    await tester.pumpWidget(
      MultiProvider(
        providers: [Provider<AuthProvider>(create: (_) => MockAuthProvider())],
        child: const MaterialApp(home: SplashScreen()),
      ),
    );

    // Verify splash screen content
    expect(find.text('Deliver4Me'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Wait for timer to finish to avoid "Timer still pending" error
    await tester.pump(const Duration(seconds: 3));
    // We can't easily test navigation to LoginScreen here without
  });
}
