import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:food_donate/constants/utils.dart';
import 'package:http/http.dart' as http;

void httpErrorHandle({
  required http.Response response,
  required BuildContext context,
  required VoidCallback onSuccess,
}) {
  switch (response.statusCode) {
    case 200:
      onSuccess();
      break;
    case 201:
      onSuccess();
      break;
    case 400:
      showSnackBar(context, jsonDecode(response.body)['message'] ?? 'Bad request');
      break;
    case 500:
      showSnackBar(context, jsonDecode(response.body)['message'] ?? 'Server error');
      break;
    default:
      showSnackBar(context, 'Error: ${response.body}');
      break;
  }
}
