import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class FCMNgo {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static const String _baseUrl =
      "https://overrashly-vicissitudinous-ayla.ngrok-free.dev/api";

  bool _isInitialized = false;
  String? _activeNgoId;

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'ngrok-skip-browser-warning': 'true',
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  INITIALIZE — call after NGO login
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  Future<void> initFCM(String ngoId) async {
    try {
      // ─── Guard: valid NGO ───
      if (ngoId.isEmpty || ngoId == 'null') {
        print("⚠️ [NGO FCM] Aborted — no valid NGO ID.");
        return;
      }

      // ─── Guard: already initialized for same NGO ───
      if (_isInitialized && _activeNgoId == ngoId) {
        print("ℹ️ [NGO FCM] Already active for $ngoId. Skipping.");
        return;
      }

      // ─── 1. Request Permission ───
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        print("❌ [NGO FCM] Permission DENIED.");
        return;
      }

      // ─── 2. Get Device Token ───
      final deviceToken = await _messaging.getToken();
      if (deviceToken == null) {
        print("❌ [NGO FCM] Could not get device token.");
        return;
      }

      print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
      print("🏢 NGO FCM INITIALIZATION");
      print("   NGO ID  : $ngoId");
      print("   Token   : ${deviceToken.substring(0, 25)}...");
      print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");

      // ─── 3. Compare with backend ───
      final backendToken = await _fetchToken(ngoId);

      if (backendToken != deviceToken) {
        print("🔄 [NGO FCM] Token mismatch — syncing...");
        await _syncToken(ngoId, deviceToken);
      } else {
        print("✅ [NGO FCM] Token already up-to-date.");
      }

      // ─── 4. Cache locally ───
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('ngo_fcm_token', deviceToken);
      await prefs.setString('ngo_fcm_ngo_id', ngoId);

      // ─── 5. Listen for token refresh ───
      _messaging.onTokenRefresh.listen((newToken) async {
        print("🔄 [NGO FCM] Token refreshed! Syncing...");
        if (_activeNgoId != null) {
          await _syncToken(_activeNgoId!, newToken);
          final p = await SharedPreferences.getInstance();
          await p.setString('ngo_fcm_token', newToken);
        }
      });

      // ─── 6. Foreground messages ───
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        print("📩 [NGO FG] ${message.notification?.title}");
        print("   Body: ${message.notification?.body}");
        print("   Data: ${message.data}");
      });

      // ─── 7. Notification tap (app was in background) ───
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        print("👆 [NGO] Notification tapped: ${message.data}");
      });

      // ─── Mark active ───
      _activeNgoId = ngoId;
      _isInitialized = true;
      print("✅ [NGO FCM] Fully initialized ✅");
    } catch (e, stack) {
      print("❌ [NGO FCM] Init Error: $e");
      print(stack);
    }
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  CLEANUP — call on NGO logout
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  Future<void> clearOnLogout() async {
    print("🧹 [NGO FCM] Clearing...");
    _activeNgoId = null;
    _isInitialized = false;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('ngo_fcm_token');
    await prefs.remove('ngo_fcm_ngo_id');

    await _messaging.deleteToken();
    print("✅ [NGO FCM] Cleared.");
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  BACKEND — NGO specific endpoints
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  /// GET /fcm/ngo/get-token/{ngoId}
  Future<String?> _fetchToken(String ngoId) async {
    try {
      final response = await http
          .get(
        Uri.parse('$_baseUrl/fcm/ngo/get-token/$ngoId'),
        headers: _headers,
      )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          return data['data']['fcmToken'] as String?;
        }
      }

      if (response.statusCode == 404) {
        print("ℹ️ [NGO FCM] No existing token (first time).");
      }
    } catch (e) {
      print("❌ [NGO FCM] Fetch error: $e");
    }
    return null;
  }

  /// POST /fcm/ngo/sync-token
  Future<bool> _syncToken(String ngoId, String token) async {
    try {
      final response = await http
          .post(
        Uri.parse('$_baseUrl/fcm/ngo/sync-token'),
        headers: _headers,
        body: jsonEncode({
          'userId': ngoId,
          'fcmToken': token,
        }),
      )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        print("✅ [NGO FCM] Token synced to backend.");
        return true;
      } else {
        print("⚠️ [NGO FCM] Sync failed: ${response.statusCode}");
      }
    } catch (e) {
      print("❌ [NGO FCM] Sync error: $e");
    }
    return false;
  }
}