import 'dart:convert';
import 'package:http/http.dart' as http;

import '../foodDonationScreen/food_model.dart';

class FoodDonationService {
  final String baseUrl = "https://overrashly-vicissitudinous-ayla.ngrok-free.dev";

  // Get total donations count
  Future<int> getTotalDonations(String userId) async {
    try {
      final response = await http.get(
        // FIXED: Changed path from /api/donations/count/ to /api/donor/donation-count/
        Uri.parse('$baseUrl/api/donor/donation-count/$userId'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8','ngrok-skip-browser-warning': 'true',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['totalDonations'] ?? 0;
      } else {
        print('Server Error: ${response.statusCode}');
        return 0;
      }
    } catch (e) {
      print('Error fetching donations: $e');
      return 0;
    }
  }


  // Get today's donations (for upcoming pickups)
  Future<List<FoodDonation>> getTodaysDonations(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/donations/$userId'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8','ngrok-skip-browser-warning': 'true',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List donationsList = data['donations'] ?? [];

        // Parse all donations
        final allDonations = donationsList
            .map((json) => FoodDonation.fromJson(json))
            .toList();

        // Filter for today's donations
        final now = DateTime.now();
        final todayStart = DateTime(now.year, now.month, now.day);
        final todayEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);

        final todaysDonations = allDonations.where((donation) {
          final createdAt = donation.createdAt ?? DateTime.now();
          return createdAt.isAfter(todayStart) && createdAt.isBefore(todayEnd);
        }).toList();

        // Sort by most recent first
        todaysDonations.sort((a, b) =>
            (b.createdAt ?? DateTime.now()).compareTo(a.createdAt ?? DateTime.now())
        );

        return todaysDonations.take(3).toList(); // Limit to 3 items
      } else {
        throw Exception('Failed to load donations');
      }
    } catch (e) {
      print('Error fetching today\'s donations: $e');
      return [];
    }
  }

  // Get recent donations (for upcoming pickups - limit 3)
  Future<List<FoodDonation>> getRecentDonations(String userId, {int limit = 3}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/donations/$userId?limit=$limit'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8','ngrok-skip-browser-warning': 'true',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List donationsList = data['donations'] ?? [];
        return donationsList.map((json) => FoodDonation.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load donations');
      }
    } catch (e) {
      print('Error fetching recent donations: $e');
      return [];
    }
  }

  // Get all donations for recent activity
  Future<List<FoodDonation>> getAllDonations(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/donations/$userId'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8','ngrok-skip-browser-warning': 'true',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List donationsList = data['donations'] ?? [];
        final donations = donationsList
            .map((json) => FoodDonation.fromJson(json))
            .toList();

        // Sort by most recent first
        donations.sort((a, b) =>
            (b.createdAt ?? DateTime.now()).compareTo(a.createdAt ?? DateTime.now())
        );

        return donations;
      } else {
        throw Exception('Failed to load all donations');
      }
    } catch (e) {
      print('Error fetching all donations: $e');
      return [];
    }
  }

  // Get total quantity donated
  Future<double> getTotalQuantityDonated(String userId) async {
    try {
      final donations = await getAllDonations(userId);
      return donations.fold<double>(0.0, (sum, donation) => sum + donation.totalQuantityKg);
    } catch (e) {
      print('Error calculating total quantity: $e');
      return 0.0;
    }
  }

  // Get pending donations (not ordered yet)
  Future<List<FoodDonation>> getPendingDonations(String userId) async {
    try {
      final allDonations = await getAllDonations(userId);
      return allDonations.where((donation) => !donation.isOrdered).toList();
    } catch (e) {
      print('Error fetching pending donations: $e');
      return [];
    }
  }

  // Get confirmed donations
  Future<List<FoodDonation>> getConfirmedDonations(String userId) async {
    try {
      final allDonations = await getAllDonations(userId);
      return allDonations.where((donation) => donation.isOrdered).toList();
    } catch (e) {
      print('Error fetching confirmed donations: $e');
      return [];
    }
  }
}
