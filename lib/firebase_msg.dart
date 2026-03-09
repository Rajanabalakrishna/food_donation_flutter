import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class FirebaseMsg {
  final msgService = FirebaseMessaging.instance;

  final String baseUrl =
      "https://overrashly-vicissitudinous-ayla.ngrok-free.dev/api";

  /// Main entry point — only proceeds if a valid User ID is provided
  Future<void> initFCM(String userId, String role) async {
    try {
      // 1. Guard Clause: Only work if user is logged in (ID is not null or empty)
      if (userId.isEmpty || userId == 'null' || userId == '') {
        print("⚠️ FCM Initialization aborted: UserProvider is empty (User not logged in).");
        return;
      }

      // 2. Request notification permission
      NotificationSettings settings = await msgService.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        print("❌ Notification permission denied.");
        return;
      }

      // 3. Get current device FCM token
      String? deviceToken = await msgService.getToken();

      if (deviceToken == null) {
        print("❌ Could not retrieve device FCM token.");
        return;
      }

      print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
      print("📱 FCM INITIALIZATION FOR $role");
      print("User ID : $userId");
      print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");

      // 4. Fetch existing token from backend
      String? backendToken = await _fetchTokenFromBackend(userId, role);

      // 5. Compare and Sync
      if (backendToken != deviceToken) {
        await _syncTokenToBackend(userId, deviceToken, role);
      } else {
        print("✅ FCM Token is already up to date on backend.");
      }

      // 6. Cache token locally
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('cached_fcm_token', deviceToken);

      // 7. Listen for token refresh
      msgService.onTokenRefresh.listen((newToken) async {
        print("🔄 FCM Token refreshed! Syncing...");
        await _syncTokenToBackend(userId, newToken, role);
      });

      // 8. Handle foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        print("📩 Message Received: ${message.notification?.title}");
      });

    } catch (e) {
      print("❌ FCM Init Error: $e");
    }
  }

  Future<String?> _fetchTokenFromBackend(String userId, String role) async {
    final String path = role == 'ngo'
        ? '/fcm/ngo/get-token/$userId'
        : '/fcm/donor/get-token/$userId';

    try {
      final response = await http.get(
        Uri.parse('$baseUrl$path'),
        headers: {
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true', // Required to bypass ngrok warning
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          return data['data']['fcmToken'] as String?;
        }
      }
    } catch (e) {
      print("❌ Error fetching token: $e");
    }
    return null;
  }

  Future<void> _syncTokenToBackend(String userId, String token, String role) async {
    final String path = role == 'ngo'
        ? '/fcm/ngo/sync-token'
        : '/fcm/donor/sync-token';

    try {
      final response = await http.post(
        Uri.parse('$baseUrl$path'),
        headers: {
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true', // Required to bypass ngrok warning
        },
        body: jsonEncode({
          'userId': userId,
          'fcmToken': token,
        }),
      );

      if (response.statusCode == 200) {
        print("✅ FCM Token synced successfully for $role.");
      }
    } catch (e) {
      print("❌ Error syncing token: $e");
    }
  }
}
