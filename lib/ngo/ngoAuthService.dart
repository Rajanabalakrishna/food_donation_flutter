import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:food_donate/constants/error_handling.dart';
import 'package:food_donate/constants/global_variables.dart';
import 'package:food_donate/constants/utils.dart';
import 'package:food_donate/models/ngo_model.dart';
import 'package:food_donate/providers/ngo_provider.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NgoAuthService {
  // Common headers for ngrok support
  Map<String, String> _getHeaders([String? token]) {
    return {
      'Content-Type': 'application/json; charset=UTF-8',
      'ngrok-skip-browser-warning': 'true', // Required for ngrok APIs
      if (token != null) 'x-auth-token': token,
    };
  }

  // 1. SIGN UP
  void signUpNgo({
    required BuildContext context,
    required String ngoName,
    required String email,
    required String password,
    required String phoneNumber,
    required String address,
    required String city,
    required String state,
    required String pincode,
    required double latitude,
    required double longitude,
    required String type,
    required String category,
    String registrationNumber = '',
    String description = '',
    int totalMembers = 0,
    int totalVolunteers = 0,
    bool hasAshram = false,
    String ashramName = '',
    String ashramAddress = '',
    int ashramCapacity = 0,
    List<String> ashramFacilities = const [],
    String alternatePhone = '',
    String website = '',
  }) async {
    try {
      final body = jsonEncode({
        'ngoName': ngoName,
        'email': email,
        'password': password,
        'phoneNumber': phoneNumber,
        'type': type,
        'category': category,
        'registrationNumber': registrationNumber,
        'description': description,
        'totalMembers': totalMembers,
        'totalVolunteers': totalVolunteers,
        'alternatePhone': alternatePhone,
        'website': website,
        'location': {
          'address': address,
          'city': city,
          'state': state,
          'pincode': pincode,
          'coordinates': {
            'latitude': latitude,
            'longitude': longitude,
          },
        },
        'ashram': {
          'hasAshram': hasAshram,
          'ashramName': ashramName,
          'ashramAddress': ashramAddress,
          'ashramCapacity': ashramCapacity,
          'ashramFacilities': ashramFacilities,
        },
      });

      final res = await http.post(
        Uri.parse('$baseUrl/api/ngo/signUp'),
        body: body,
        headers: _getHeaders(),
      );

      httpErrorHandle(
        response: res,
        context: context,
        onSuccess: () {
          Navigator.pushNamed(context, '/ngo-otp', arguments: email);
          showSnackBar(context, 'OTP sent to email');
        },
      );
    } catch (e) {
      showSnackBar(context, e.toString());
    }
  }

  // 2. VERIFY OTP
  Future<bool> verifyNgoOtp({
    required String email,
    required String otp,
    required BuildContext context,
  }) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/api/ngo/verify-otp'),
        body: jsonEncode({'email': email, 'otp': otp}),
        headers: _getHeaders(),
      );

      bool success = false;
      httpErrorHandle(
        response: res,
        context: context,
        onSuccess: () {
          success = true;
          showSnackBar(context, 'NGO verified successfully! Please login.');
        },
      );
      return success;
    } catch (e) {
      showSnackBar(context, e.toString());
      return false;
    }
  }

  // 3. SIGN IN NGO
  void signInNgo({
    required BuildContext context,
    required String email,
    required String password,
  }) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/api/ngo/signin'),
        body: jsonEncode({'email': email, 'password': password}),
        headers: _getHeaders(),
      );

      httpErrorHandle(
        response: res,
        context: context,
        onSuccess: () async {
          final prefs = await SharedPreferences.getInstance();
          final responseData = jsonDecode(res.body);

          final String token = responseData['token'] ?? '';
          final String ngoId = (responseData['_id'] ?? responseData['id'] ?? '').toString();
          final String type = responseData['type'] ?? 'ngo';

          await prefs.setString('x-auth-token', token);
          await prefs.setString('ngoid', ngoId);
          await prefs.setString('type', type);

          // IMPORTANT: Fetch full details using the ID API to upgrade provider
          if (ngoId.isNotEmpty) {
            await getNgoDataById(context, ngoId);
          }

          showSnackBar(context, 'Login Successful');
          Navigator.pushNamedAndRemoveUntil(context, '/ngo-dashboard', (route) => false);
        },
      );
    } catch (e) {
      showSnackBar(context, e.toString());
    }
  }



  // 5. RESTORE SESSION (Based on NGO ID only)
  Future<void> getNgoData(BuildContext context) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Get the stored NGO ID
      final String? ngoId = prefs.getString('ngoid');
      final String? type = prefs.getString('type');

      debugPrint('🔍 Attempting to restore session for NGO ID: $ngoId');

      // Only proceed if we have an ID and the user type is NGO
      if (ngoId == null || ngoId.isEmpty || type == 'donor') {
        debugPrint('ℹ️ No NGO session found to restore.');
        return;
      }

      // Directly call the function to fetch data and update provider
      await getNgoDataById(context, ngoId);

    } catch (e) {
      debugPrint('🚨 Error restoring NGO session: $e');
    }
  }

  // This is the function that actually calls your API and updates the provider
  Future<void> getNgoDataById(BuildContext context, String id) async {
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/api/ngo/$id'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'ngrok-skip-browser-warning': 'true', // Bypass ngrok warning page
        },
      );

      if (res.statusCode == 200) {
        // This updates your provider with the full data from the API
        Provider.of<NgoProvider>(context, listen: false).setNgo(res.body);
        debugPrint('✅ NGO Provider updated for ID: $id');
      } else {
        debugPrint('❌ API Error: ${res.statusCode} - ${res.body}');
      }
    } catch (e) {
      debugPrint('❌ Network Error: $e');
    }
  }








}
