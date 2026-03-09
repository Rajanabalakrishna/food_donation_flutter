import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:food_donate/constants/error_handling.dart';
import 'package:food_donate/constants/global_variables.dart';
import 'package:food_donate/constants/utils.dart';
//import 'package:food_donate/dashboard/dashboardScreen.dart';
import 'package:food_donate/models/user_model.dart';
import 'package:food_donate/providers/user_provider.dart';
import 'package:food_donate/Auth/otp_screen.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../dashboard/dashboard_Screen.dart';

class AuthService {
  // ─── VERIFY OTP ───
  Future<bool> verifyOtp({
    required String email,
    required String otp,
    required BuildContext context,
  }) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/api/verify-otp'),
        body: jsonEncode({'email': email, 'otp': otp}),
        headers: const {
          'Content-Type': 'application/json; charset=UTF-8',
          'ngrok-skip-browser-warning': 'true',
        },
      );

      bool success = false;
      httpErrorHandle(
        response: res,
        context: context,
        onSuccess: () {
          success = true;
          showSnackBar(context, 'OTP verified! Redirecting...');
        },
      );
      return success;
    } catch (e) {
      showSnackBar(context, e.toString());
      return false;
    }
  }

  // ─── SIGN UP USER ───
  void signUpUser({
    required BuildContext context,
    required String email,
    required String name,
    required String password,
    required String district,
    required String contact,
    required String occupation,
  }) async {
    try {
      final user = User(
        id: '',
        name: name,
        email: email,
        password: password,
        district: district,
        occupation: occupation,
        contact: contact,
        type: 'donor',
        token: '',
      );

      final res = await http.post(
        Uri.parse('$baseUrl/api/signUp'),
        body: user.toJson(),
        headers: const {
          'Content-Type': 'application/json; charset=UTF-8',
        },
      );

      httpErrorHandle(
        response: res,
        context: context,
        onSuccess: () {
          Navigator.pushNamed(
            context,
            OtpVerificationScreen.routeName,
            arguments: email,
          );
          showSnackBar(context, 'OTP sent to the email');
        },
      );
    } catch (e) {
      showSnackBar(context, e.toString());
    }
  }

  // ─── SIGN IN USER ───
  void signInUser({
    required BuildContext context,
    required String email,
    required String password,
  }) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/api/signin'),
        body: jsonEncode({'email': email, 'password': password}),
        headers: const {
          'Content-Type': 'application/json; charset=UTF-8',
        },
      );

      httpErrorHandle(
        response: res,
        context: context,
        onSuccess: () async {
          try {
            final prefs = await SharedPreferences.getInstance();
            final Map<String, dynamic> responseData = jsonDecode(res.body);

            // Store user in Provider (full JSON string)
            Provider.of<UserProvider>(context, listen: false)
                .setUser(res.body);

            // MongoDB id is usually "_id"
            final String userId =
            (responseData['_id'] ?? responseData['id'] ?? '').toString();
            final String token = (responseData['token'] ?? '').toString();

            // Store in SharedPreferences
            await prefs.setString('x-auth-token', token);
            await prefs.setString('userid', userId);
            await prefs.setString('type', 'donor');

            debugPrint('Saved Donor ID to Prefs: $userId');
          } catch (e) {
            debugPrint('SharedPrefs error (donor): $e');
          }

          showSnackBar(context, 'Login Successful');
          Navigator.pushNamedAndRemoveUntil(
            context,
            DashboardScreen.routeName,
                (route) => false,
          );
        },
      );
    } catch (e) {
      showSnackBar(context, e.toString());
    }
  }

  // ─── RESTORE SESSION ON STARTUP (DONOR) ───
  Future<void> getUserData(BuildContext context) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('x-auth-token');
      final String? userId = prefs.getString('userid');

      // Check if userId exists before making the call
      if (userId == null || userId.isEmpty) {
        debugPrint('No saved User ID found in storage.');
        return;
      }

      final userRes = await http.get(
        Uri.parse('https://overrashly-vicissitudinous-ayla.ngrok-free.dev/api/user-details/$userId'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'ngrok-skip-browser-warning': 'true',
          // Include token if your API requires authentication
          if (token != null) 'x-auth-token': token,
        },
      );

      if (userRes.statusCode == 200) {
        final userProviderInstance = Provider.of<UserProvider>(context, listen: false);

        Map<String, dynamic> userMap = jsonDecode(userRes.body);

        // The API response doesn't contain the token, so we manually add it
        // from SharedPreferences to keep the session alive in the model.
        userMap['token'] = token ?? '';

        // Update UserProvider with the details fetched from the API
        userProviderInstance.setUserFromModel(User.fromMap(userMap));

        debugPrint('User details successfully stored in Provider for ID: $userId');
      } else {
        debugPrint('Failed to fetch user details. Status Code: ${userRes.statusCode}');
      }
    } catch (e) {
      debugPrint('AuthService getUserData Error: $e');
    }
  }


  // ─── GOOGLE SIGN IN (unchanged) ───
  void signInWithGoogleBrowser(BuildContext context) async {
    final url = Uri.parse('$baseUrl/auth/google');
    try {
      final launched = await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        showSnackBar(context, 'Could not open browser');
      }
    } catch (e) {
      showSnackBar(context, 'Error: $e');
    }
  }
}
