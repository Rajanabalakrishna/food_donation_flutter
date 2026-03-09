import 'dart:convert';

class Ngo {
  final String id;
  final String ngoName;
  final String email;
  final String password;
  final String registrationNumber;
  final String description;
  final String logo;
  final String type;
  final String address;
  final String city;
  final String state;
  final String country;
  final String pincode;
  final double latitude;
  final double longitude;
  final int totalMembers;
  final int totalVolunteers;
  final bool hasAshram;
  final String ashramName;
  final String ashramAddress;
  final int ashramCapacity;
  final List<String> ashramFacilities;
  final String phoneNumber;
  final String alternatePhone;
  final String website;
  final String facebookUrl;
  final String twitterUrl;
  final String instagramUrl;
  final String category;
  final bool isActive;
  final bool isVerified;
  final String token;

  Ngo({
    required this.id,
    required this.ngoName,
    required this.email,
    required this.password,
    this.registrationNumber = '',
    this.description = '',
    this.logo = '',
    this.type = 'ngo',
    this.address = '',
    this.city = '',
    this.state = '',
    this.country = 'India',
    this.pincode = '',
    this.latitude = 0.0,
    this.longitude = 0.0,
    this.totalMembers = 0,
    this.totalVolunteers = 0,
    this.hasAshram = false,
    this.ashramName = '',
    this.ashramAddress = '',
    this.ashramCapacity = 0,
    this.ashramFacilities = const [],
    this.phoneNumber = '',
    this.alternatePhone = '',
    this.website = '',
    this.facebookUrl = '',
    this.twitterUrl = '',
    this.instagramUrl = '',
    this.category = 'other',
    this.isActive = true,
    this.isVerified = false,
    this.token = '',
  });

  factory Ngo.fromJson(String jsonStr) {
    final map = jsonDecode(jsonStr);
    return Ngo.fromMap(map);
  }

  factory Ngo.fromMap(Map<String, dynamic> map) {
    // ─── EXTRACT NESTED OBJECTS ───
    final location = map['location'] ?? {};

    // ══════════════════════════════════════════════════════════════
    // ✅ FIX: 'coordinates' is INSIDE 'location', NOT at root level
    //
    // MongoDB NGO Schema:
    //   location: {
    //     address, city, state, country, pincode,
    //     coordinates: { latitude, longitude }
    //   }
    //
    // So we must read: location['coordinates'], NOT map['coordinates']
    // ══════════════════════════════════════════════════════════════
    final coordinates = location['coordinates'] ?? {};

    final ashram = map['ashram'] ?? {};
    final socialMedia = map['socialMedia'] ?? {};

    // ─── SAFE PARSING FOR NUMBERS ───
    final lat =
        double.tryParse(coordinates['latitude']?.toString() ?? '0') ?? 0.0;
    final lng =
        double.tryParse(coordinates['longitude']?.toString() ?? '0') ?? 0.0;

    return Ngo(
      id: (map['_id'] ?? '').toString(),
      ngoName: (map['ngoName'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      password: (map['password'] ?? '').toString(),
      registrationNumber: (map['registrationNumber'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      logo: (map['logo'] ?? '').toString(),
      type: (map['type'] ?? 'ngo').toString(),

      // Location fields — from location object
      address: (location['address'] ?? '').toString(),
      city: (location['city'] ?? '').toString(),
      state: (location['state'] ?? '').toString(),
      country: (location['country'] ?? 'India').toString(),
      pincode: (location['pincode'] ?? '').toString(),

      // ✅ Coordinates — now correctly parsed
      latitude: lat,
      longitude: lng,

      totalMembers:
      int.tryParse(map['totalMembers']?.toString() ?? '0') ?? 0,
      totalVolunteers:
      int.tryParse(map['totalVolunteers']?.toString() ?? '0') ?? 0,

      // Ashram fields
      hasAshram: ashram['hasAshram'] ?? (map['type'] == 'ashram'),
      ashramName:
      (ashram['ashramName'] ?? map['ngoName'] ?? '').toString(),
      ashramAddress:
      (ashram['ashramAddress'] ?? location['address'] ?? '').toString(),
      ashramCapacity:
      int.tryParse(ashram['ashramCapacity']?.toString() ?? '0') ?? 0,
      ashramFacilities:
      List<String>.from(ashram['ashramFacilities'] ?? []),

      // Phone numbers
      phoneNumber:
      (map['phoneNumber'] ?? ashram['phoneNumber'] ?? '').toString(),
      alternatePhone:
      (map['alternatePhone'] ?? ashram['alternatePhone'] ?? '').toString(),
      website: (map['website'] ?? '').toString(),

      // Social Media
      facebookUrl: (socialMedia['facebook'] ?? '').toString(),
      twitterUrl: (socialMedia['twitter'] ?? '').toString(),
      instagramUrl: (socialMedia['instagram'] ?? '').toString(),

      category: (map['category'] ?? 'other').toString(),
      isActive: map['isActive'] ?? true,
      isVerified: map['isVerified'] ?? false,
      token: (map['token'] ?? '').toString(),
    );
  }

  // ══════════════════════════════════════════════════════════════
  // ✅ FIX: toMap() must match the MongoDB NGO schema exactly
  //    coordinates goes INSIDE location, not as a sibling
  // ══════════════════════════════════════════════════════════════
  Map<String, dynamic> toMap() {
    return {
      '_id': id,
      'ngoName': ngoName,
      'email': email,
      'password': password,
      'registrationNumber': registrationNumber,
      'description': description,
      'logo': logo,
      'type': type,
      'location': {
        'address': address,
        'city': city,
        'state': state,
        'country': country,
        'pincode': pincode,
        'coordinates': {
          'latitude': latitude,
          'longitude': longitude,
        },
      },
      // ✅ REMOVED the separate top-level 'coordinates' key
      'totalMembers': totalMembers,
      'totalVolunteers': totalVolunteers,
      'ashram': {
        'hasAshram': hasAshram,
        'ashramName': ashramName,
        'ashramAddress': ashramAddress,
        'ashramCapacity': ashramCapacity,
        'ashramFacilities': ashramFacilities,
      },
      'phoneNumber': phoneNumber,
      'alternatePhone': alternatePhone,
      'website': website,
      'socialMedia': {
        'facebook': facebookUrl,
        'twitter': twitterUrl,
        'instagram': instagramUrl,
      },
      'category': category,
      'isActive': isActive,
      'isVerified': isVerified,
      'token': token,
    };
  }

  String toJson() => jsonEncode(toMap());

  Ngo copyWith({
    String? id,
    String? ngoName,
    String? email,
    String? password,
    String? registrationNumber,
    String? description,
    String? logo,
    String? type,
    String? address,
    String? city,
    String? state,
    String? country,
    String? pincode,
    double? latitude,
    double? longitude,
    int? totalMembers,
    int? totalVolunteers,
    bool? hasAshram,
    String? ashramName,
    String? ashramAddress,
    int? ashramCapacity,
    List<String>? ashramFacilities,
    String? phoneNumber,
    String? alternatePhone,
    String? website,
    String? facebookUrl,
    String? twitterUrl,
    String? instagramUrl,
    String? category,
    bool? isActive,
    bool? isVerified,
    String? token,
  }) {
    return Ngo(
      id: id ?? this.id,
      ngoName: ngoName ?? this.ngoName,
      email: email ?? this.email,
      password: password ?? this.password,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      description: description ?? this.description,
      logo: logo ?? this.logo,
      type: type ?? this.type,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      pincode: pincode ?? this.pincode,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      totalMembers: totalMembers ?? this.totalMembers,
      totalVolunteers: totalVolunteers ?? this.totalVolunteers,
      hasAshram: hasAshram ?? this.hasAshram,
      ashramName: ashramName ?? this.ashramName,
      ashramAddress: ashramAddress ?? this.ashramAddress,
      ashramCapacity: ashramCapacity ?? this.ashramCapacity,
      ashramFacilities: ashramFacilities ?? this.ashramFacilities,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      alternatePhone: alternatePhone ?? this.alternatePhone,
      website: website ?? this.website,
      facebookUrl: facebookUrl ?? this.facebookUrl,
      twitterUrl: twitterUrl ?? this.twitterUrl,
      instagramUrl: instagramUrl ?? this.instagramUrl,
      category: category ?? this.category,
      isActive: isActive ?? this.isActive,
      isVerified: isVerified ?? this.isVerified,
      token: token ?? this.token,
    );
  }

  @override
  String toString() {
    return 'Ngo(id: $id, name: $ngoName, lat: $latitude, lng: $longitude)';
  }
}