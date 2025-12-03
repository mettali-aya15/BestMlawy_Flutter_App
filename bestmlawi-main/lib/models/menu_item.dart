import 'package:cloud_firestore/cloud_firestore.dart';

class MenuItem {
  final String id;
  final String name;
  final double price;
  String? imageUrl;
  final String category;
  final double rating;
  final String description;
  final String ingredients;
  final DateTime createdAt;

  MenuItem({
    required this.id,
    required this.name,
    required this.price,
    this.imageUrl,
    required this.category,
    this.rating = 0.0,
    this.description = '',
    this.ingredients = '',
    required this.createdAt,
  });

  // Convert to Map for Firebase
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'imageUrl': imageUrl,
      'category': category,
      'rating': rating,
      'description': description,
      'ingredients': ingredients,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Create from Firebase Document
  factory MenuItem.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    return MenuItem(
      id: data['id'] ?? doc.id,
      name: data['name'] ?? '',
      price: (data['price'] ?? 0.0).toDouble(),
      imageUrl: data['imageUrl'],
      category: data['category'] ?? '',
      rating: (data['rating'] ?? 0.0).toDouble(),
      description: data['description'] ?? '',
      ingredients: data['ingredients'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }
}