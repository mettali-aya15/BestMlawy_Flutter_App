
import 'package:cloud_firestore/cloud_firestore.dart';

class CartLineItem {
  final String? id;
  final String userId;
  final String menuItemId;
  int quantity;

  CartLineItem({
    this.id,
    required this.userId,
    required this.menuItemId,
    required this.quantity,
  });


  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'menuItemId': menuItemId,
      'quantity': quantity,
    };
  }

  // Create User from Firebase Document
  factory CartLineItem.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    return CartLineItem(
      id: data['id'] ?? doc.id,
      userId: data['userId'] ?? '',
      menuItemId: data['menuItemId'] ?? '',
      quantity: data['quantity'] ?? 0,

    );
  }

  // Copy with method for updates
  CartLineItem copyWith({
    String? userId,
    String? menuItemId,
    int? quantity,
  }) {
    return CartLineItem(
      id: id,
      userId: userId ?? this.userId,
      menuItemId: menuItemId ?? this.menuItemId,
      quantity: quantity ?? this.quantity,
    );
  }

  void increaseQuantity() {
      quantity++;
  }

  void decreaseQuantity() {
      quantity--;
  }
}
