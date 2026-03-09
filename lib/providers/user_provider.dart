import 'package:flutter/cupertino.dart';
import 'package:food_donate/models/user_model.dart';

class UserProvider extends ChangeNotifier {
  // Logged-in user
  User user = User(
    id: '',
    name: '',
    email: '',
    password: '',
    district: '',
    occupation: '',
    type: 'donor',
    token: '',
    contact: '',
  );

  User get currentUser => user;

  // JSON string from backend (sign-in response body)
  void setUser(String userJson) {
    user = User.fromJson(userJson);
    notifyListeners();
  }

  // Already-built model (used in restore-session)
  void setUserFromModel(User newUser) {
    user = newUser;
    notifyListeners();
  }

  // Clear user on logout
  void clearUser() {
    user = User(
      id: '',
      name: '',
      email: '',
      password: '',
      district: '',
      occupation: '',
      type: 'donor',
      token: '',
      contact: '',
    );
    notifyListeners();
  }
}
