import 'package:cloud_firestore/cloud_firestore.dart';

class SalesPoint {
  final String id;
  final String name;
  final String address;
  final String coordinatorId;
  final double latitude;
  final double longitude;
  final String phone;
  final int maxPreparationCapacity;
  final int currentOrders;
  final bool isOpen;

  SalesPoint({
    required this.id,
    required this.name,
    required this.address,
    required this.coordinatorId,
    required this.latitude,
    required this.longitude,
    required this.phone,
    required this.maxPreparationCapacity,
    this.currentOrders = 0,
    this.isOpen = true,
  });

  // Convert to Map for Firebase
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'coordinatorId': coordinatorId,
      'latitude': latitude,
      'longitude': longitude,
      'phone': phone,
      'maxPreparationCapacity': maxPreparationCapacity,
      'currentOrders': currentOrders,
      'isOpen': isOpen,
    };
  }

  // Create from Firebase Document
  factory SalesPoint.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    return SalesPoint(
      id: data['id'] ?? doc.id,
      name: data['name'] ?? '',
      address: data['address'] ?? '',
      coordinatorId: data['coordinatorId'] ?? '',
      latitude: (data['latitude'] ?? 0.0).toDouble(),
      longitude: (data['longitude'] ?? 0.0).toDouble(),
      phone: data['phone'] ?? '',
      maxPreparationCapacity: data['maxPreparationCapacity'] ?? 0,
      currentOrders: data['currentOrders'] ?? 0,
      isOpen: data['isOpen'] ?? true,
    );
  }

  // Copy with method for updates
  SalesPoint copyWith({
    String? name,
    String? address,
    String? coordinatorId,
    double? latitude,
    double? longitude,
    String? phone,
    int? maxPreparationCapacity,
    int? currentOrders,
    bool? isOpen,
  }) {
    return SalesPoint(
      id: id,
      name: name ?? this.name,
      address: address ?? this.address,
      coordinatorId: coordinatorId ?? this.coordinatorId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      phone: phone ?? this.phone,
      maxPreparationCapacity: maxPreparationCapacity ?? this.maxPreparationCapacity,
      currentOrders: currentOrders ?? this.currentOrders,
      isOpen: isOpen ?? this.isOpen,
    );
  }

  // Helper method to get available menu items using MenuAvailabilityService
  bool get isAtCapacity => currentOrders >= maxPreparationCapacity;

  double get capacityPercentage => maxPreparationCapacity > 0
      ? (currentOrders / maxPreparationCapacity) * 100
      : 0;
}