import 'package:flutter/material.dart';
import 'package:food_donate/models/ngo_model.dart';

class NgoProvider extends ChangeNotifier {
  // Logged-in NGO
  Ngo ngo = Ngo(
    id: '',
    ngoName: '',
    email: '',
    password: '',
    phoneNumber: '',
    address: '',
    city: '',
    state: '',
    pincode: '',
    latitude: 0.0,
    longitude: 0.0,
    type: 'ngo',
    category: 'other',
    registrationNumber: '',
    description: '',
    totalMembers: 0,
    totalVolunteers: 0,

    alternatePhone: '',
    website: '',
    isVerified: false,
    isActive: true,

  );

  Ngo get currentNgo => ngo;

  // JSON string from backend (sign-in response body)
  // In providers/ngo_provider.dart

  void setNgo(String ngoJson) {
    ngo = Ngo.fromJson(ngoJson);

    // DEBUG PRINT
    print('==============================');
    print('📦 NGO PROVIDER UPDATED');
    print('ID: ${ngo.id}');
    print('Name: ${ngo.ngoName}');
    print('Email: ${ngo.email}');
    print('Location: ${ngo.latitude}, ${ngo.longitude}');
    print('Address: ${ngo.address}');
    print('==============================');

    notifyListeners();
  }

  void setNgoFromModel(Ngo newNgo) {
    ngo = newNgo;

    // DEBUG PRINT
    print('🔄 NGO SESSION RESTORED');
    print('Name: ${ngo.ngoName}');
    print('==============================');

    notifyListeners();
  }


  // Already-built model (used in restore-session)


  // Clear NGO on logout
  void clearNgo() {
    ngo = Ngo(
      id: '',
      ngoName: '',
      email: '',
      password: '',
      phoneNumber: '',
      address: '',
      city: '',
      state: '',
      pincode: '',
      latitude: 0.0,
      longitude: 0.0,
      type: 'ngo',
      category: 'other',
      registrationNumber: '',
      description: '',
      totalMembers: 0,
      totalVolunteers: 0,
      hasAshram: false,
      ashramName: '',
      ashramAddress: '',
      ashramCapacity: 0,
      ashramFacilities: const [],
      alternatePhone: '',
      website: '',
      isVerified: false,
      isActive: true,
      token: '',
    );
    notifyListeners();
  }
}
