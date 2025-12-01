import 'package:cloud_firestore/cloud_firestore.dart';

class DishModel {
  final String id;
  final String name;
  final String description;
  final double price;
  final String category;
  final List<String> ingredients;
  final String origin;
  final String imageUrl;
  final bool isAvailable;
  final bool isDailySpecial;
  final Map<String, dynamic>? nutritionalInfo;

  DishModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.ingredients,
    required this.origin,
    this.imageUrl = '',
    this.isAvailable = true,
    this.isDailySpecial = false,
    this.nutritionalInfo,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'category': category,
      'ingredients': ingredients,
      'origin': origin,
      'imageUrl': imageUrl,
      'isAvailable': isAvailable,
      'isDailySpecial': isDailySpecial,
      'nutritionalInfo': nutritionalInfo,
    };
  }

  // Create from Firestore document
  factory DishModel.fromMap(Map<String, dynamic> map, String documentId) {
    return DishModel(
      id: documentId,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      category: map['category'] ?? '',
      ingredients: List<String>.from(map['ingredients'] ?? []),
      origin: map['origin'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      isAvailable: map['isAvailable'] ?? true,
      isDailySpecial: map['isDailySpecial'] ?? false,
      nutritionalInfo: map['nutritionalInfo'],
    );
  }

  // Create from Firestore DocumentSnapshot
  factory DishModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return DishModel.fromMap(data, doc.id);
  }

  // Copy with method for updates
  DishModel copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    String? category,
    List<String>? ingredients,
    String? origin,
    String? imageUrl,
    bool? isAvailable,
    bool? isDailySpecial,
    Map<String, dynamic>? nutritionalInfo,
  }) {
    return DishModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      category: category ?? this.category,
      ingredients: ingredients ?? this.ingredients,
      origin: origin ?? this.origin,
      imageUrl: imageUrl ?? this.imageUrl,
      isAvailable: isAvailable ?? this.isAvailable,
      isDailySpecial: isDailySpecial ?? this.isDailySpecial,
      nutritionalInfo: nutritionalInfo ?? this.nutritionalInfo,
    );
  }
}
