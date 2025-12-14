import 'package:flutter/material.dart';
import '../services/api_service.dart';

class JobProvider extends ChangeNotifier {
  final ApiService _apiService;

  JobProvider({ApiService? apiService})
    : _apiService = apiService ?? ApiService();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<dynamic> _jobs = [];
  List<dynamic> get jobs => _jobs;

  Future<void> createJob({
    required String pickupAddress,
    required String dropoffAddress,
    required String cargoType,
    required double cargoWeight,
    required String cargoDescription,
    required String pricingMode,
    double? pickupLat,
    double? pickupLng,
    double? dropoffLat,
    double? dropoffLng,
    double? offerAmount,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final body = {
        'pickupAddress': pickupAddress,
        'dropoffAddress': dropoffAddress,
        'cargoType': cargoType,
        'cargoWeight': cargoWeight,
        'cargoDescription': cargoDescription,
        'pricingMode': pricingMode,
        'pickupLat': pickupLat ?? 0.0,
        'pickupLng': pickupLng ?? 0.0,
        'dropoffLat': dropoffLat ?? 0.0,
        'dropoffLng': dropoffLng ?? 0.0,
      };

      if (pricingMode == 'INSTANT_PRICE' && offerAmount != null) {
        body['offerAmount'] = offerAmount;
      }

      await _apiService.post('/jobs', body);

      // Refresh jobs if needed or just notify success
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchJobs() async {
    _isLoading = true;
    // Don't notifyListeners here to avoid build loops if called in build,
    // but typically we want to show loading state.
    // If called from initState, notifyListeners is fine.

    try {
      final response = await _apiService.get('/jobs?status=POSTED');
      if (response['success'] == true) {
        _jobs =
            response['data']['jobs']; // Adjust based on actual API response structure
      }
    } catch (e) {
      // Handle error or keep stale data
      debugPrint('Error fetching jobs: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<dynamic> _activeJobs = [];
  List<dynamic> get activeJobs => _activeJobs;

  List<dynamic> _history = [];
  List<dynamic> get history => _history;

  Future<void> acceptJob(String jobId) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _apiService.post('/jobs/$jobId/accept', {});

      // Refresh both lists
      await Future.wait([fetchJobs(), fetchActiveJobs()]);
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchActiveJobs() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _apiService.get('/jobs/my-active');
      if (response['success'] == true) {
        _activeJobs = response['data'] ?? [];
      }
    } catch (e) {
      // Handle error
      debugPrint('Error fetching active jobs: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchJobHistory() async {
    _isLoading = true;
    notifyListeners();
    try {
      // Assuming endpoint for past jobs
      final response = await _apiService.get('/jobs/history');
      if (response['success'] == true) {
        _history = response['data'] ?? [];
      }
    } catch (e) {
      // Handle error or set empty
      debugPrint('Error fetching job history: $e');
      _history = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateJobStatus(String jobId, String status) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _apiService.patch('/jobs/$jobId/status', {'status': status});
      await fetchActiveJobs(); // Refresh to reflect change
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> submitRating(String jobId, int rating, String comment) async {
    try {
      await _apiService.post('/jobs/$jobId/rate', {
        'rating': rating,
        'comment': comment,
      });
    } catch (e) {
      rethrow;
    }
  }
}
