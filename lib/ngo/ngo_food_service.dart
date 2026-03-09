import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:food_donate/constants/global_variables.dart';
import 'ngo_food_model.dart';

class NgoFoodService {
  // ─── Get all available food (not booked) ───
  Future<List<NearbyFoodDonation>> getAvailableFood() async {
    try {
      final url = '$baseUrl/api/food/available';
      debugPrint('📡 GET $url');

      final res = await http.get(Uri.parse(url));
      debugPrint('📡 Response status: ${res.statusCode}');

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        debugPrint('📡 Available food count: ${data['count']}');
        return (data['donations'] as List)
            .map((e) => NearbyFoodDonation.fromMap(e))
            .toList();
      }
      throw Exception('Failed to load food donations: ${res.statusCode} - ${res.body}');
    } catch (e) {
      debugPrint('❌ getAvailableFood error: $e');
      rethrow;
    }
  }

  // ─── Get nearby food within radius ───
  Future<List<NearbyFoodDonation>> getNearbyFood({
    required double lat,
    required double lng,
    double radiusKm = 100,
  }) async {
    try {
      final url =
          '$baseUrl/api/food/nearby?lat=$lat&lng=$lng&radius=$radiusKm';
      debugPrint('📡 GET $url');
      debugPrint('📡 NGO coords: lat=$lat, lng=$lng, radius=${radiusKm}km');

      final res = await http.get(Uri.parse(url));
      debugPrint('📡 Response status: ${res.statusCode}');
      debugPrint('📡 Response body: ${res.body}');

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        debugPrint('📡 Nearby food count: ${data['count']}');

        if (data['warning'] != null) {
          debugPrint('⚠️ Warning: ${data['warning']}');
        }

        return (data['donations'] as List)
            .map((e) => NearbyFoodDonation.fromMap(e))
            .toList();
      }
      throw Exception(
          'Failed to load nearby food: ${res.statusCode} - ${res.body}');
    } catch (e) {
      debugPrint('❌ getNearbyFood error: $e');
      rethrow;
    }
  }

  // ─── Book food ───
  Future<bool> bookFood({
    required String foodId,
    required String ngoId,
    required String ngoName,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/food/book'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'foodId': foodId,
        'ngoId': ngoId,
        'ngoName': ngoName,
      }),
    );
    if (res.statusCode == 200) return true;
    final data = jsonDecode(res.body);
    throw Exception(data['message'] ?? 'Booking failed');
  }

  // ─── Get NGO's booked donations ───
  Future<List<NearbyFoodDonation>> getNgoBookings(String ngoId) async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/food/ngo-bookings/$ngoId'),
    );
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return (data['donations'] as List)
          .map((e) => NearbyFoodDonation.fromMap(e))
          .toList();
    }
    throw Exception('Failed to load bookings');
  }

  // ─── Run migration (call once) ───
  Future<String> runMigration() async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/api/food/migrate-geo'),
      );
      debugPrint('📡 Migration response: ${res.body}');
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        return data['message'] ?? 'Migration complete';
      }
      throw Exception('Migration failed: ${res.body}');
    } catch (e) {
      debugPrint('❌ Migration error: $e');
      rethrow;
    }
  }

  // ─── Debug geo data ───
  Future<Map<String, dynamic>> debugGeo() async {
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/api/food/debug/geo'),
      );
      debugPrint('📡 Debug geo response: ${res.body}');
      return jsonDecode(res.body);
    } catch (e) {
      debugPrint('❌ Debug geo error: $e');
      rethrow;
    }
  }
}