import 'package:cloud_firestore/cloud_firestore.dart';

class MenuAvailability {
  final String id;
  final String menuItemId;
  final String salesPointId;
  final bool isAvailable;

  MenuAvailability({
    required this.id,
    required this.menuItemId,
    required this.salesPointId,
    required this.isAvailable,
  });

  // Convert to Map for Firebase
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'menuItemId': menuItemId,
      'salesPointId': salesPointId,
      'isAvailable': isAvailable,
    };
  }

  // Create from Firebase Document
  factory MenuAvailability.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    return MenuAvailability(
      id: data['id'] ?? doc.id,
      menuItemId: data['menuItemId'] ?? '',
      salesPointId: data['salesPointId'] ?? '',
      isAvailable: data['isAvailable'] ?? false,
    );
  }
}