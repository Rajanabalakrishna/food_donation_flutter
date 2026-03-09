import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:food_donate/constants/global_variables.dart';
import 'cloth_donation_model.dart';

class ClothDonationService {
  // ── Donate clothes ──
  Future<void> donateCloth({
    required BuildContext context,
    required ClothDonation donation,
    required VoidCallback onSuccess,
  }) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/api/cloth_donate'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: donation.toJson(),
      );
      final data = jsonDecode(res.body);
      if (res.statusCode == 200) {
        onSuccess();
      } else {
        throw Exception(data['message'] ?? 'Donation failed');
      }
    } catch (e) {
      rethrow;
    }
  }

  // ── Get all available cloth donations ──
  Future<List<ClothDonation>> getAvailableCloth() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/api/cloth/available'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        return (data['donations'] as List)
            .map((e) => ClothDonation.fromMap(e))
            .toList();
      }
      throw Exception('Failed: ${res.statusCode}');
    } catch (e) {
      rethrow;
    }
  }

  // ── Get nearby cloth donations ──
  Future<List<ClothDonation>> getNearbyCloth({
    required double lat,
    required double lng,
    double radiusKm = 100,
  }) async {
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/api/cloth/nearby?lat=$lat&lng=$lng&radius=$radiusKm'),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        return (data['donations'] as List)
            .map((e) => ClothDonation.fromMap(e))
            .toList();
      }
      throw Exception('Failed: ${res.statusCode}');
    } catch (e) {
      rethrow;
    }
  }

  // ── Book cloth donation — ML allocation ──
  Future<ClothBookingResult> bookCloth({
    required String clothId,
    required String ngoId,
    required String ngoName,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/cloth/book'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'clothId': clothId, 'ngoId': ngoId, 'ngoName': ngoName}),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode == 200) return ClothBookingResult.fromMap(data);
    throw Exception(data['message'] ?? 'Booking failed');
  }

  // ── Get NGO's booked cloth donations ──
  Future<List<ClothDonation>> getNgoClothBookings(String ngoId) async {
    final res = await http.get(Uri.parse('$baseUrl/api/cloth/ngo-bookings/$ngoId'));
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return (data['donations'] as List)
          .map((e) => ClothDonation.fromMap(e))
          .toList();
    }
    throw Exception('Failed to load bookings');
  }

  // ── Get donor's cloth donations ──
  Future<List<ClothDonation>> getDonorClothDonations(String userId) async {
    final res = await http.get(Uri.parse('$baseUrl/api/cloth/donor/$userId'));
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return (data['donations'] as List)
          .map((e) => ClothDonation.fromMap(e))
          .toList();
    }
    throw Exception('Failed to load donations');
  }
}

class ClothBookingResult {
  final bool won;
  final String message;
  final String winnerName;
  final double? myScore;
  final String? myInterpretation;
  final int totalCompetitors;

  ClothBookingResult({
    required this.won,
    required this.message,
    required this.winnerName,
    this.myScore,
    this.myInterpretation,
    required this.totalCompetitors,
  });

  factory ClothBookingResult.fromMap(Map<String, dynamic> m) => ClothBookingResult(
    won: m['won'] ?? false,
    message: m['message'] ?? '',
    winnerName: m['winner']?['ngoName'] ?? '',
    myScore: m['myScore'] != null ? double.tryParse(m['myScore'].toString()) : null,
    myInterpretation: m['myInterpretation'],
    totalCompetitors: m['totalCompetitors'] ?? 1,
  );
}