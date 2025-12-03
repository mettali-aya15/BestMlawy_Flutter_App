import 'package:cloud_firestore/cloud_firestore.dart';

class User {
  final String id;
  final String name;
  final String email;
  final String? phoneNumber;
  final UserRole role;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;

  // Additional personal info
  final String? gender;
  final DateTime? dateOfBirth;
  final String? job;
  final String? country;
  final String? city;
  final String? postalCode;
  final String? address;
  final String? photoUrl;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.phoneNumber,
    this.role = UserRole.client,
    this.isActive = true,
    required this.createdAt,
    this.updatedAt,
    this.gender,
    this.dateOfBirth,
    this.job,
    this.country,
    this.city,
    this.postalCode,
    this.address,
    this.photoUrl,
  });

  // Convert User to Map for Firebase
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phoneNumber': phoneNumber,
      'role': role.toString().split('.').last,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'gender': gender,
      'dateOfBirth': dateOfBirth != null ? Timestamp.fromDate(dateOfBirth!) : null,
      'job': job,
      'country': country,
      'city': city,
      'postalCode': postalCode,
      'address': address,
      'photoUrl': photoUrl,
    };
  }

  // Create User from Firebase Document
  factory User.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    return User(
      id: data['id'] ?? doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phoneNumber: data['phoneNumber'],
      role: _stringToUserRole(data['role'] ?? 'client'),
      isActive: data['isActive'] ?? true,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt'] != null ? (data['updatedAt'] as Timestamp).toDate() : null,
      gender: data['gender'],
      dateOfBirth: data['dateOfBirth'] != null ? (data['dateOfBirth'] as Timestamp).toDate() : null,
      job: data['job'],
      country: data['country'],
      city: data['city'],
      postalCode: data['postalCode'],
      address: data['address'],
      photoUrl: data['photoUrl'],
    );
  }

  // Copy with method for updates
  User copyWith({
    String? name,
    String? email,
    String? phoneNumber,
    UserRole? role,
    bool? isActive,
    DateTime? updatedAt,
    String? gender,
    DateTime? dateOfBirth,
    String? job,
    String? country,
    String? city,
    String? postalCode,
    String? address,
  }) {
    return User(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      gender: gender ?? this.gender,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      job: job ?? this.job,
      country: country ?? this.country,
      city: city ?? this.city,
      postalCode: postalCode ?? this.postalCode,
      address: address ?? this.address,
    );
  }

  // Helper method to convert string to UserRole
  static UserRole _stringToUserRole(String roleString) {
    switch (roleString) {
      case 'client':
        return UserRole.client;
      case 'collaborator':
        return UserRole.collaborator;
      case 'coordinator':
        return UserRole.coordinator;
      case 'deliver':
        return UserRole.deliver;
      case 'manager':
        return UserRole.manager;
      default:
        return UserRole.client;
    }
  }
}

enum UserRole {
  client,
  collaborator,
  coordinator,
  deliver,
  manager
}

class UserAddress {
  final String id;
  final String userId;
  final String title; // Home, Work, etc.
  final String country;
  final String city;
  final String address;
  final String postalCode;
  final double latitude;
  final double longitude;
  final bool isDefault;
  final DateTime createdAt;

  UserAddress({
    required this.id,
    required this.userId,
    this.title = 'Home',
    required this.country,
    required this.city,
    required this.address,
    required this.postalCode,
    this.latitude = 0.0,
    this.longitude = 0.0,
    this.isDefault = false,
    required this.createdAt,
  });

  // Convert to Map for Firebase
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'country': country,
      'city': city,
      'address': address,
      'postalCode': postalCode,
      'latitude': latitude,
      'longitude': longitude,
      'isDefault': isDefault,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Create from Firebase Document
  factory UserAddress.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    return UserAddress(
      id: data['id'] ?? doc.id,
      userId: data['userId'] ?? '',
      title: data['title'] ?? 'Home',
      country: data['country'] ?? '',
      city: data['city'] ?? '',
      address: data['address'] ?? '',
      postalCode: data['postalCode'] ?? '',
      latitude: data['latitude'] ?? 0.0,
      longitude: data['longitude'] ?? 0.0,
      isDefault: data['isDefault'] ?? false,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }
}

// Simplified User for Auth (without sensitive data)
class AuthUser {
  final String id;
  final String email;
  final String name;
  final UserRole role;
  final bool isActive;

  AuthUser({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.isActive = true,
  });

  factory AuthUser.fromFirebase(User user) {
    return AuthUser(
      id: user.id,
      email: user.email,
      name: user.name,
      role: user.role,
      isActive: user.isActive,
    );
  }
}