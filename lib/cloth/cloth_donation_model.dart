import 'dart:convert';

class ClothItem {
  final String clothType;
  final String size;
  final String ageYears;
  final String condition;
  final int quantity;
  final String gender;
  final List<String> images;

  ClothItem({
    required this.clothType,
    required this.size,
    required this.ageYears,
    required this.condition,
    required this.quantity,
    required this.gender,
    this.images = const [],
  });

  Map<String, dynamic> toMap() => {
    'cloth_type': clothType,
    'size': size,
    'age_years': ageYears,
    'condition': condition,
    'quantity': quantity,
    'gender': gender,
    'images': images,
  };

  factory ClothItem.fromMap(Map<String, dynamic> map) => ClothItem(
    clothType: map['cloth_type'] ?? '',
    size: map['size'] ?? '',
    ageYears: map['age_years'] ?? '',
    condition: map['condition'] ?? '',
    quantity: (map['quantity'] ?? 1).toInt(),
    gender: map['gender'] ?? '',
    images: List<String>.from(map['images'] ?? []),
  );
}

class ClothDonation {
  final String id;
  final String userId;
  final String ownerName;
  final String phoneNumber;
  final String alternativePhoneNumber;
  final String address;
  final double latitude;
  final double longitude;
  final List<ClothItem> clothItems;
  final int totalPieces;
  final String description;
  final bool isBooked;
  final String? bookedBy;
  final String bookedByName;
  final String bookingStatus;
  final DateTime createdAt;

  ClothDonation({
    required this.id,
    required this.userId,
    required this.ownerName,
    required this.phoneNumber,
    this.alternativePhoneNumber = '',
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.clothItems,
    required this.totalPieces,
    this.description = '',
    this.isBooked = false,
    this.bookedBy,
    this.bookedByName = '',
    this.bookingStatus = 'available',
    required this.createdAt,
  });

  factory ClothDonation.fromMap(Map<String, dynamic> map) => ClothDonation(
    id: map['_id'] ?? '',
    userId: map['user_id'] ?? '',
    ownerName: map['owner_name'] ?? '',
    phoneNumber: map['phone_number'] ?? '',
    alternativePhoneNumber: map['alternative_phone_number'] ?? '',
    address: map['address'] ?? '',
    latitude: (map['location']?['latitude'] ?? 0).toDouble(),
    longitude: (map['location']?['longitude'] ?? 0).toDouble(),
    clothItems: (map['cloth_items'] as List<dynamic>? ?? [])
        .map((e) => ClothItem.fromMap(e as Map<String, dynamic>))
        .toList(),
    totalPieces: (map['total_pieces'] ?? 0).toInt(),
    description: map['description'] ?? '',
    isBooked: map['is_booked'] ?? false,
    bookedBy: map['booked_by'],
    bookedByName: map['booked_by_name'] ?? '',
    bookingStatus: map['booking_status'] ?? 'available',
    createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
  );

  String toJson() => jsonEncode({
    'user_id': userId,
    'owner_name': ownerName,
    'phone_number': phoneNumber,
    'alternative_phone_number': alternativePhoneNumber,
    'address': address,
    'location': {'latitude': latitude, 'longitude': longitude},
    'cloth_items': clothItems.map((e) => e.toMap()).toList(),
    'description': description,
  });
}