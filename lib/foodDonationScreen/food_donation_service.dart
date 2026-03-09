import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:food_donate/constants/error_handling.dart';
import 'package:food_donate/constants/utils.dart';
import 'package:food_donate/providers/user_provider.dart';
//import 'package:food_donate/models/food_donation.dart';

import '../providers/user_provider.dart';
import 'food_model.dart';

class FoodDonationService {
  void donateFood({
    required BuildContext context,
    required FoodDonation donation,
  }) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    try {
      http.Response res = await http.post(
        Uri.parse('https://overrashly-vicissitudinous-ayla.ngrok-free.dev/api/food_donate'),
        body: donation.toJson(),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',

        },
      );


      print(res.body);

      httpErrorHandle(
        response: res,
        context: context,
        onSuccess: () {
          showSnackBar(context, 'Food donation details uploaded successfully!');
          Navigator.pop(context);
        },
      );
    } catch (e) {

      showSnackBar(context, e.toString());

    }
  }
}
