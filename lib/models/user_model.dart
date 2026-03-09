import 'dart:convert';

class User {
  final String id;
  final String name;
  final String email;
  final String password;
  final String district;
  final String occupation;
  final String type;
  final String token;
  final String contact;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.district,
    required this.occupation,
    required this.type,
    required this.token,
    required this.contact,
  });

  Map<String, dynamic> toMap() {
    return {
      '_id': id,
      'name': name,
      'email': email,
      'password': password,
      'district': district,
      'occupation': occupation,
      'contact': contact,
      'type': type,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['_id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      password: '',
      district: map['district'] ?? '',
      occupation: map['occupation'] ?? '',
      type: map['type'] ?? 'donor',
      token: map['token'] ?? '',
      contact: map['contact'] ?? '',
    );
  }

  String toJson() => jsonEncode(toMap());

  factory User.fromJson(String source) => User.fromMap(jsonDecode(source));

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? password,
    String? district,
    String? occupation,
    String? type,
    String? token,
    String? contact,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      district: district ?? this.district,
      occupation: occupation ?? this.occupation,
      type: type ?? this.type,
      token: token ?? this.token,
      contact: contact ?? this.contact,
    );
  }
}
