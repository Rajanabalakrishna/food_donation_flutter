class NearbyFoodItem {
  final String name;
  final double quantityKg;
  final int freshnessScore;
  final DateTime preparationTime;
  final DateTime expiryExpectedTime;
  final List<String> images;

  NearbyFoodItem({
    required this.name,
    required this.quantityKg,
    required this.freshnessScore,
    required this.preparationTime,
    required this.expiryExpectedTime,
    required this.images,
  });

  factory NearbyFoodItem.fromMap(Map<String, dynamic> map) {
    return NearbyFoodItem(
      name: (map['name'] ?? '').toString(),
      quantityKg: double.tryParse((map['quantity_kg'] ?? 0).toString()) ?? 0.0,
      freshnessScore: int.tryParse((map['freshness_score'] ?? 0).toString()) ?? 0,
      preparationTime:
      DateTime.tryParse((map['preparation_time'] ?? '').toString()) ??
          DateTime.now(),
      expiryExpectedTime:
      DateTime.tryParse((map['expiry_expected_time'] ?? '').toString()) ??
          DateTime.now(),
      images: (map['images'] as List?)
          ?.map((e) => e.toString())
          .toList() ??
          [],
    );
  }
}

class NearbyFoodDonation {
  final String id;
  final String userId;
  final String eventManagerName;
  final String address;
  final double latitude;
  final double longitude;
  final List<NearbyFoodItem> foodItems;
  final double totalQuantityKg;
  final String phoneNumber;
  final String? alternativePhoneNumber;
  final bool isOrdered;
  final String? orderedBy;
  final String? orderStatus;
  final DateTime uploadedAt;
  final DateTime createdAt;
  final double? distanceMeters;

  NearbyFoodDonation({
    required this.id,
    required this.userId,
    required this.eventManagerName,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.foodItems,
    required this.totalQuantityKg,
    required this.phoneNumber,
    this.alternativePhoneNumber,
    required this.isOrdered,
    this.orderedBy,
    this.orderStatus,
    required this.uploadedAt,
    required this.createdAt,
    this.distanceMeters,
  });

  factory NearbyFoodDonation.fromMap(Map<String, dynamic> map) {
    final loc = map['location'] ?? {};

    double lat = 0;
    double lng = 0;
    if (loc['latitude'] != null) {
      lat = double.tryParse(loc['latitude'].toString()) ?? 0;
    }
    if (loc['longitude'] != null) {
      lng = double.tryParse(loc['longitude'].toString()) ?? 0;
    }

    double? distMeters;
    if (map['distance_meters'] != null) {
      distMeters = double.tryParse(map['distance_meters'].toString());
    }

    String id = '';
    if (map['_id'] is Map) {
      id = (map['_id']['\$oid'] ?? map['_id'].toString()).toString();
    } else {
      id = (map['_id'] ?? '').toString();
    }

    return NearbyFoodDonation(
      id: id,
      userId: (map['user_id'] ?? '').toString(),
      eventManagerName: (map['event_manager_name'] ?? '').toString(),
      address: (map['address'] ?? '').toString(),
      latitude: lat,
      longitude: lng,
      foodItems: (map['food_items'] as List? ?? [])
          .map((e) => NearbyFoodItem.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      totalQuantityKg:
      double.tryParse((map['total_quantity_kg'] ?? 0).toString()) ?? 0,
      phoneNumber: (map['phone_number'] ?? '').toString(),
      alternativePhoneNumber: map['alternative_phone_number']?.toString(),
      isOrdered: map['is_ordered'] == true,
      orderedBy: map['ordered_by']?.toString(),
      orderStatus: map['order_status']?.toString(),
      uploadedAt: DateTime.tryParse(
          (map['uploaded_at'] ?? '').toString()) ??
          DateTime.now(),
      createdAt: DateTime.tryParse(
          (map['createdAt'] ?? '').toString()) ??
          DateTime.now(),
      distanceMeters: distMeters,
    );
  }

  String get distanceText {
    if (distanceMeters == null) return '';
    if (distanceMeters! < 1000) return '${distanceMeters!.toInt()} m away';
    return '${(distanceMeters! / 1000).toStringAsFixed(1)} km away';
  }

  String get foodItemsSummary {
    if (foodItems.isEmpty) return 'No items';
    return foodItems.map((e) => e.name).join(', ');
  }

  String get displayImage {
    for (var item in foodItems) {
      if (item.images.isNotEmpty) return item.images.first;
    }
    return '';
  }

  String get timeAgo {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
