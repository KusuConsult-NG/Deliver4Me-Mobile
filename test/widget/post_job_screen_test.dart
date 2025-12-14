import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import 'package:provider/provider.dart';
import 'package:deliver4me_mobile/features/jobs/post_job_screen.dart';
import 'package:deliver4me_mobile/core/providers/job_provider.dart';
import 'package:deliver4me_mobile/core/services/api_service.dart';

// Copy generated mock for simplicity or import if you can path it right
class MockApiService extends Mock implements ApiService {}

void main() {
  late JobProvider jobProvider;
  late MockApiService mockApiService;

  setUp(() {
    mockApiService = MockApiService();
    jobProvider = JobProvider(apiService: mockApiService);
  });

  Widget createWidgetUnderTest() {
    return ChangeNotifierProvider<JobProvider>(
      create: (_) => jobProvider,
      child: const MaterialApp(home: PostJobScreen()),
    );
  }

  testWidgets('PostJobScreen renders form fields', (WidgetTester tester) async {
    await tester.pumpWidget(createWidgetUnderTest());

    expect(find.text('Post New Job'), findsOneWidget);
    // Pickup Address is in label text
    expect(find.text('Pickup Address'), findsOneWidget);
    expect(find.text('Dropoff Address'), findsOneWidget);
  });
}
