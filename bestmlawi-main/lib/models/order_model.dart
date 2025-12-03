import 'package:cloud_firestore/cloud_firestore.dart';

class Order {
  String? id;
  final String userId;
  String? salesPointId;
  String? driverId;
  final String? status;
  final String address;
  final DateTime orderDate;

  String getStatus() {
    if (status == 'En cours') {
      return 'Order Placed';
    } else if (status == 'Prêt') {
      return 'Order Ready';
    } else if (status == 'Annulé') {
      return 'Order Rejected';
    } else if (status == 'Livré') {
      return 'Order Delivered';
    } else {
      return 'Order Status Unknown';
    }
  }

  Order({
    this.id,
    required this.userId,
    this.salesPointId,
    this.driverId,
    required this.status,
    required this.orderDate,
    required this.address,

  });




  // Convert User to Map for Firebase
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'sales_point_id': salesPointId,
      'driverId': driverId,
      'status': status,
      'orderDate': orderDate,
      'address': address,
    };
  }


  // Create Order from Firebase Document
  factory Order.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Order(
      id: doc.id,
      userId: data['user_id'],
      salesPointId: data['sales_point_id'],
      driverId: data['driverId'],
      status: data['status'],
      orderDate: data['orderDate'].toDate(),
      address: data['address'],
    );
  }
}

class OrderItem {
  String? id;
  final String menuItemId;
  final String? orderId;
  int quantity;

  OrderItem({
    this.id,
    required this.menuItemId,
    required this.orderId,
    required this.quantity,
  });

  // Convert User to Map for Firebase
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'menuItemId': menuItemId,
      'orderId': orderId,
      'quantity': quantity,
    };
  }

  factory OrderItem.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return OrderItem(
      id: doc.id,
      menuItemId: data['menuItemId'],
      orderId: data['orderId'],
      quantity: data['quantity'],
    );
  }

}
