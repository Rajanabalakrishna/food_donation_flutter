import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:food_donate/Auth/services/auth_services.dart';
import 'package:food_donate/Auth/signUp_screen.dart';
import 'package:food_donate/providers/ngo_provider.dart';
import 'package:food_donate/providers/user_provider.dart';
import 'package:food_donate/router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'Screens/Introduction_Screen.dart';
import 'dashboard/dashboard_Screen.dart';

import 'firebase_msg.dart';
import 'ngo/ngoAuthService.dart';
import 'ngo/ngo_dasboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyRoot());
}

class MyRoot extends StatelessWidget {
  const MyRoot({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => NgoProvider()),
      ],
      child: const MyApp(),
    );
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => MyAppState();
}

class MyAppState extends State<MyApp> {
  final AuthService authService = AuthService();
  final NgoAuthService ngoAuthService = NgoAuthService();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Food Donate',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF13EC25),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF13EC25),
          secondary: const Color(0xFF13EC25),
        ),
        useMaterial3: true,
      ),
      onGenerateRoute: (settings) => generateRoute(settings),
      home: FutureBuilder<String>(
        future: checkLoginStatus(),
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
          }

          final loginType = snapshot.data ?? 'none';

          if (loginType == 'donor') {
            return const DashboardScreen();
          } else if (loginType == 'ngo') {
            return const NgoDashboardScreen();
          }

          return const LandingPage();
        },
      ),
    );
  }

  /// Returns "donor", "ngo", or "none"
  /// Also initializes FCM after determining who is logged in
  Future<String> checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString('x-auth-token');
    final type = prefs.getString('type');
    final userId = prefs.getString('userid');
    final ngoId = prefs.getString('ngoid');

    print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
    print("🔍 LOGIN STATUS CHECK");
    print("Auth Token : ${token != null ? '${token.substring(0, 10)}...' : 'null'}");
    print("Type       : ${type ?? 'null'}");
    print("User ID    : ${userId ?? 'null'}");
    print("NGO ID     : ${ngoId ?? 'null'}");
    print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");

    if (token == null || token.isEmpty) {
      print("❌ No auth token found — user not logged in.");
      return 'none';
    }

    // ── NGO Session ──
    if (ngoId != null &&
        ngoId.isNotEmpty &&
        type != null &&
        type != 'donor') {
      print("🏢 NGO session detected. Fetching NGO data...");
      await ngoAuthService.getNgoData(context);

      // Initialize FCM for NGO
      await _initializeFCM(ngoId, 'ngo');

      return 'ngo';
    }

    // ── Donor Session ──
    if (userId != null && userId.isNotEmpty) {
      print("👤 Donor session detected. Fetching user data...");
      await authService.getUserData(context);

      // Initialize FCM for Donor
      await _initializeFCM(userId, 'donor');

      return 'donor';
    }

    print("❌ Token exists but no valid user/ngo ID found.");
    return 'none';
  }

  /// Initialize FCM with proper role detection
  Future<void> _initializeFCM(String id, String role) async {
    try {
      print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
      print("🚀 Starting FCM initialization...");
      print("ID   : $id");
      print("Role : $role");
      print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");

      await FirebaseMsg().initFCM(id, role);
    } catch (e) {
      print("❌ FCM initialization failed: $e");
    }
  }
}