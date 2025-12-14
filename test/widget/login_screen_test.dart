import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';
import 'package:deliver4me_mobile/features/auth/login_screen.dart';
import 'package:deliver4me_mobile/core/providers/auth_provider.dart';

// Create a MockAuthProvider manually as it extends ChangeNotifier
class MockAuthProvider extends Mock implements AuthProvider {
  @override
  bool get isLoading =>
      super.noSuchMethod(Invocation.getter(#isLoading), returnValue: false);

  @override
  Future<void> login(String? email, String? password) => super.noSuchMethod(
    Invocation.method(#login, [email, password]),
    returnValue: Future.value(),
  );
}

void main() {
  late MockAuthProvider mockAuthProvider;

  setUp(() {
    mockAuthProvider = MockAuthProvider();
  });

  Widget createWidgetUnderTest() {
    return ChangeNotifierProvider<AuthProvider>.value(
      value: mockAuthProvider,
      child: const MaterialApp(home: LoginScreen()),
    );
  }

  testWidgets('LoginScreen renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(createWidgetUnderTest());

    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(find.text('Login to continue'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2)); // Email & Password
    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('Validators trigger on empty input', (WidgetTester tester) async {
    await tester.pumpWidget(createWidgetUnderTest());

    // Tap login without entering anything
    await tester.tap(find.text('Login'));
    await tester.pump();

    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
  });
}
