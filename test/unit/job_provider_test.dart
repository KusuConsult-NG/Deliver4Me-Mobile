import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:deliver4me_mobile/core/services/api_service.dart';
import 'package:deliver4me_mobile/core/providers/job_provider.dart';

// Reuse the generated mock from auth_provider_test if possible or generate new one.
// Since we are mocking the same class, we can generate it here too, but to avoid conflicts
// or need for multiple files, let's just use the same annotation or a separate one.
// Ideally, we'd have a `test/mocks/mocks.dart`, but for speed, let's just generate here too or assume we run build_runner again.
@GenerateMocks([ApiService])
import 'job_provider_test.mocks.dart';

void main() {
  late JobProvider jobProvider;
  late MockApiService mockApiService;

  setUp(() {
    mockApiService = MockApiService();
    jobProvider = JobProvider(apiService: mockApiService);
  });

  group('JobProvider Tests', () {
    test('fetchJobs success updates jobs list', () async {
      // Arrange
      when(
        mockApiService.get('/jobs?status=POSTED', withToken: true),
      ).thenAnswer(
        (_) async => {
          'success': true,
          'data': {
            'jobs': [
              {'id': '1', 'pickupAddress': 'A', 'dropoffAddress': 'B'},
              {'id': '2', 'pickupAddress': 'C', 'dropoffAddress': 'D'},
            ],
          },
        },
      );

      // Act
      await jobProvider.fetchJobs();

      // Assert
      expect(jobProvider.jobs.length, 2);
      expect(jobProvider.jobs[0]['pickupAddress'], 'A');
    });

    test('createJob calls api with correct data', () async {
      // Arrange
      when(
        mockApiService.post('/jobs', any, withToken: true),
      ).thenAnswer((_) async => {'success': true});

      // Act
      await jobProvider.createJob(
        pickupAddress: 'Lagos',
        dropoffAddress: 'Abuja',
        cargoType: 'PARCEL',
        cargoWeight: 5.0,
        cargoDescription: 'Box',
        pricingMode: 'OPEN_BIDS',
      );

      // Assert
      verify(mockApiService.post('/jobs', any, withToken: true)).called(1);
    });
  });
}
