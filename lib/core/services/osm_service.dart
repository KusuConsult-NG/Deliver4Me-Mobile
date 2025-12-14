import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class OsmService {
  static const String _baseUrl = 'https://nominatim.openstreetmap.org';

  /// Reverse geocoding: Get address from LatLng
  Future<String?> getAddressFromLatLng(LatLng latLng) async {
    try {
      // Nominatim requires a User-Agent to respect usage policy
      final url = Uri.parse(
        '$_baseUrl/reverse?format=json&lat=${latLng.latitude}&lon=${latLng.longitude}&zoom=18&addressdetails=1',
      );

      final response = await http.get(
        url,
        headers: {'User-Agent': 'deliver4me_mobile/1.0.0'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['display_name'] as String?;
      }
    } catch (e) {
      debugPrint('Error reverse geocoding: $e');
    }
    return null;
  }

  /// Forward geocoding: Get LatLng from address query
  Future<List<Map<String, dynamic>>> searchAddress(String query) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/search?format=json&q=${Uri.encodeComponent(query)}&limit=5',
      );

      final response = await http.get(
        url,
        headers: {'User-Agent': 'deliver4me_mobile/1.0.0'},
      );

      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        return data
            .map(
              (item) => {
                'display_name': item['display_name'],
                'lat': double.parse(item['lat']),
                'lon': double.parse(item['lon']),
              },
            )
            .toList();
      }
    } catch (e) {
      debugPrint('Error searching address: $e');
    }
    return [];
  }
}
