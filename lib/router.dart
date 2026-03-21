import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:food_donate/Auth/login_Screen.dart';
import 'package:food_donate/Auth/signUp_screen.dart';


import 'Auth/otp_screen.dart';
import 'cloth/available_cloth_list_screen.dart';
import 'cloth/cloth_donate_screen.dart';
import 'dashboard/dashboard_Screen.dart';
import 'foodDonationScreen/foodDonationScreen.dart';
import 'ngo/ngo_dasboard.dart';
import 'ngo/ngo_food_detail_screen.dart';
import 'ngo/ngo_food_list_screen.dart';
import 'ngo/ngo_food_model.dart';
import 'ngo/ngo_login_screen.dart';
import 'ngo/ngo_otp_screen.dart';
import 'ngo/signUp_Screen.dart';

Route<dynamic> generateRoute(RouteSettings routeSettings) {
  switch (routeSettings.name) {
    case DonorSignUpScreen.routeName:
      return MaterialPageRoute(
        settings: routeSettings,
        builder: (_) => const DonorSignUpScreen(),
      );

    case '/ngo-otp':
      final email = routeSettings.arguments as String;
      return MaterialPageRoute(
        settings: routeSettings,
        builder: (_) => NgoOtpVerificationScreen(email: email),
      );

    case '/ngo-login':
      return MaterialPageRoute(
        settings: routeSettings,
        builder: (_) => const NgoLoginScreen(),
      );

    case '/ngo-signup':
      return MaterialPageRoute(
        settings: routeSettings,
        builder: (_) => const NgoSignUpScreen(),
      );

    case '/ngo-dashboard':
      return MaterialPageRoute(
        settings: routeSettings,
        builder: (_) => const NgoDashboardScreen(),
      );

  // ─── NEW: NGO Food List Screen ───
    case NgoFoodListScreen.routeName: // '/ngo-food-list'
      return MaterialPageRoute(
        settings: routeSettings,
        builder: (_) => const NgoFoodListScreen(),
      );

  // ─── NEW: NGO Food Detail Screen ───
    case NgoFoodDetailScreen.routeName: // '/ngo-food-detail'
      final donation = routeSettings.arguments as NearbyFoodDonation;
      return MaterialPageRoute(
        settings: routeSettings,
        builder: (_) => NgoFoodDetailScreen(donation: donation),
      );

    case DonateFoodScreen.routeName:
      return MaterialPageRoute(
        settings: routeSettings,
        builder: (_) => const DonateFoodScreen(),
      );

    case DashboardScreen.routeName:
      return MaterialPageRoute(
        settings: routeSettings,
        builder: (_) => const DashboardScreen(),
      );

    case DonorLoginScreen.routeName:
      return MaterialPageRoute(
        settings: routeSettings,
        builder: (_) => const DonorLoginScreen(),
      );

    case '/donate-clothes': // Or use ClothDonationScreen.routeName
      return MaterialPageRoute(
        settings: routeSettings,
        builder: (_) => const ClothDonateScreen(),
      );

    case '/ngo-cloth-list': // Or use ClothDonationScreen.routeName
      return MaterialPageRoute(
        settings: routeSettings,
        builder: (_) =>  AvailableClothListScreen(),
      );





    case OtpVerificationScreen.routeName:
      var email = routeSettings.arguments as String;
      return MaterialPageRoute(
        settings: routeSettings,
        builder: (_) => OtpVerificationScreen(email: email),
      );

    default:
      return MaterialPageRoute(
        settings: routeSettings,
        builder: (_) => const Scaffold(body: Center(child: Text("New page"))),
      );
  }
}
