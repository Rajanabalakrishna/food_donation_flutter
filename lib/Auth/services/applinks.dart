import 'package:app_links/app_links.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../HomeScreen.dart';
import '../../constants/utils.dart';
import '../../providers/user_provider.dart';


final _appLinks = AppLinks();

void initDeepLinks(BuildContext context) {
  _appLinks.uriLinkStream.listen((Uri? uri) {
    if (uri != null && uri.scheme == 'myfoodapp' && uri.host == 'login-success') {
      print('Debug - Received Deep Link: $uri');

      final token = uri.queryParameters['token'];
      final userJson = uri.queryParameters['user'];

      if (token != null && userJson != null) {
        print('Debug - Login Success. Token: $token');
        handleGoogleLoginSuccess(context, token, userJson);
      }
    }
  });
}


void handleGoogleLoginSuccess(BuildContext context, String token, String userJson) async {
  final prefs = await SharedPreferences.getInstance();

  // Set user in provider
  Provider.of<UserProvider>(context, listen: false).setUser(userJson);
  // Save token
  await prefs.setString('x-auth-token', token);

  showSnackBar(context, "Google Login Successful");
  Navigator.pushNamedAndRemoveUntil(
    context,
    Homescreen.route,
        (route) => false,);
}