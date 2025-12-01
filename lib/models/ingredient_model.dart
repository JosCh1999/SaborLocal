import 'package:cloud_firestore/cloud_firestore.dart';

class IngredientModel {
  final String id;
  final String name;
  final double currentStock;
  final String unit; // 'kg', 'g', 'L', 'ml', 'units', etc.
  final double minimumStock;
  final DateTime lastUpdated;
  final String updatedBy;

  IngredientModel({
    required this.id,
    required this.name,
    required this.currentStock,
    required this.unit,
    required this.minimumStock,
    required this.lastUpdated,
    required this.updatedBy,
  });

  // Check if stock is low
  bool get isLowStock => currentStock <= minimumStock;

  // Stock status color indicator
  String get stockStatus {
    if (currentStock <= 0) return 'out_of_stock';
    if (isLowStock) return 'low_stock';
    return 'in_stock';
  }

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'currentStock': currentStock,
      'unit': unit,
      'minimumStock': minimumStock,
      'lastUpdated': Timestamp.fromDate(lastUpdated),
      'updatedBy': updatedBy,
    };
  }

  // Create from Firestore document
  factory IngredientModel.fromMap(Map<String, dynamic> map, String documentId) {
    return IngredientModel(
      id: documentId,
      name: map['name'] ?? '',
      currentStock: (map['currentStock'] ?? 0).toDouble(),
      unit: map['unit'] ?? 'units',
      minimumStock: (map['minimumStock'] ?? 0).toDouble(),
      lastUpdated: (map['lastUpdated'] as Timestamp).toDate(),
      updatedBy: map['updatedBy'] ?? '',
    );
  }

  // Create from Firestore DocumentSnapshot
  factory IngredientModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return IngredientModel.fromMap(data, doc.id);
  }

  // Copy with method for updates
  IngredientModel copyWith({
    String? id,
    String? name,
    double? currentStock,
    String? unit,
    double? minimumStock,
    DateTime? lastUpdated,
    String? updatedBy,
  }) {
    return IngredientModel(
      id: id ?? this.id,
      name: name ?? this.name,
      currentStock: currentStock ?? this.currentStock,
      unit: unit ?? this.unit,
      minimumStock: minimumStock ?? this.minimumStock,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      updatedBy: updatedBy ?? this.updatedBy,
    );
  }
}
