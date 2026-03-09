import 'dart:convert';
import 'dart:ui';

import 'package:flutter/material.dart';

class FoodItem {
  final String name;
  final double quantityKg;
  final int freshnessScore;
  final DateTime preparationTime;
  final DateTime expiryExpectedTime;
  final List<String> images;

  FoodItem({
    required this.name,
    required this.quantityKg,
    required this.freshnessScore,
    required this.preparationTime,
    required this.expiryExpectedTime,
    required this.images,
  });

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      name: json['name'] ?? '',
      quantityKg: (json['quantity_kg'] ?? 0).toDouble(),
      freshnessScore: json['freshness_score'] ?? 0,
      preparationTime: json['preparation_time'] != null
          ? DateTime.parse(json['preparation_time'])
          : DateTime.now(),
      expiryExpectedTime: json['expiry_expected_time'] != null
          ? DateTime.parse(json['expiry_expected_time'])
          : DateTime.now(),
      images: json['images'] != null
          ? List<String>.from(json['images'])
          : [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'quantity_kg': quantityKg,
      'freshness_score': freshnessScore,
      'preparation_time': preparationTime.toIso8601String(),
      'expiry_expected_time': expiryExpectedTime.toIso8601String(),
      'images': images,
    };
  }

  // Get first image or default
  String get displayImage {
    if (images.isNotEmpty) {
      return images[0];
    }
    return 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?auto=format&fit=crop&q=80&w=400';
  }

  // Check if food is fresh based on expiry
  bool get isFresh {
    return DateTime.now().isBefore(expiryExpectedTime);
  }

  // Get remaining time until expiry
  String get timeUntilExpiry {
    final difference = expiryExpectedTime.difference(DateTime.now());
    if (difference.isNegative) {
      return 'Expired';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m remaining';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h remaining';
    } else {
      return '${difference.inDays}d remaining';
    }
  }

  // Get freshness color
  Color get freshnessColor {
    if (freshnessScore >= 8) return Colors.green;
    if (freshnessScore >= 5) return Colors.orange;
    return Colors.red;
  }

  // Get freshness label
  String get freshnessLabel {
    if (freshnessScore >= 8) return 'Excellent';
    if (freshnessScore >= 5) return 'Good';
    return 'Fair';
  }
}

class LocationData {
  final double latitude;
  final double longitude;

  LocationData({
    required this.latitude,
    required this.longitude,
  });

  factory LocationData.fromJson(Map<String, dynamic> json) {
    return LocationData(
      latitude: (json['latitude'] ?? 0).toDouble(),
      longitude: (json['longitude'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}

class FoodDonation {
  final String? id;
  final String userId;
  final String eventManagerName;
  final String address;
  final double latitude;
  final double longitude;
  final List<FoodItem> foodItems;
  final double totalQuantityKg;
  final String phoneNumber;
  final String alternativePhoneNumber;
  final DateTime? uploadedAt;
  final bool isOrdered;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  FoodDonation({
    this.id,
    required this.userId,
    required this.eventManagerName,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.foodItems,
    required this.totalQuantityKg,
    required this.phoneNumber,
    required this.alternativePhoneNumber,
    this.uploadedAt,
    this.isOrdered = false,
    this.createdAt,
    this.updatedAt,
  });

  factory FoodDonation.fromJson(Map<String, dynamic> json) {
    // Parse location
    double lat = 0.0;
    double lng = 0.0;
    if (json['location'] != null) {
      lat = (json['location']['latitude'] ?? 0).toDouble();
      lng = (json['location']['longitude'] ?? 0).toDouble();
    }

    return FoodDonation(
      id: json['_id'] ?? '',
      userId: json['user_id'] ?? '',
      eventManagerName: json['event_manager_name'] ?? '',
      address: json['address'] ?? '',
      latitude: lat,
      longitude: lng,
      foodItems: (json['food_items'] as List?)
          ?.map((item) => FoodItem.fromJson(item))
          .toList() ?? [],
      totalQuantityKg: (json['total_quantity_kg'] ?? 0).toDouble(),
      phoneNumber: json['phone_number'] ?? '',
      alternativePhoneNumber: json['alternative_phone_number'] ?? '',
      uploadedAt: json['uploaded_at'] != null
          ? DateTime.parse(json['uploaded_at'])
          : null,
      isOrdered: json['is_ordered'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'event_manager_name': eventManagerName,
      'address': address,
      'location': {
        'latitude': latitude,
        'longitude': longitude,
      },
      'food_items': foodItems.map((x) => x.toMap()).toList(),
      'total_quantity_kg': totalQuantityKg,
      'phone_number': phoneNumber,
      'alternative_phone_number': alternativePhoneNumber,
    };
  }

  String toJson() => json.encode(toMap());

  // Get display image from first food item
  String get displayImage {
    if (foodItems.isNotEmpty) {
      return foodItems[0].displayImage;
    }
    return 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?auto=format&fit=crop&q=80&w=400';
  }

  // Get formatted date
  String get formattedDate {
    final date = createdAt ?? DateTime.now();
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${days[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  // Get formatted time
  String get formattedTime {
    final time = createdAt ?? DateTime.now();
    final hour = time.hour > 12 ? time.hour - 12 : time.hour;
    final period = time.hour >= 12 ? 'PM' : 'AM';
    return '${hour == 0 ? 12 : hour}:${time.minute.toString().padLeft(2, '0')} $period';
  }

  // Get status
  String get status {
    if (isOrdered) {
      return 'Confirmed';
    } else {
      return 'Pending';
    }
  }

  // Get status color indicator
  bool get isConfirmed => isOrdered;

  // Get food items summary
  String get foodItemsSummary {
    if (foodItems.isEmpty) return 'No items';
    if (foodItems.length == 1) return foodItems[0].name;
    if (foodItems.length == 2) return '${foodItems[0].name}, ${foodItems[1].name}';
    return '${foodItems[0].name}, ${foodItems[1].name} +${foodItems.length - 2} more';
  }

  // Get average freshness score
  double get averageFreshnessScore {
    if (foodItems.isEmpty) return 0;
    return foodItems.map((e) => e.freshnessScore).reduce((a, b) => a + b) / foodItems.length;
  }
}
