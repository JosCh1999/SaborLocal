import 'package:cloud_firestore/cloud_firestore.dart';

class PromotionModel {
  final String id;
  final String title;
  final String description;
  final double discountPercent;
  final List<String> applicableDishes;
  final DateTime startDate;
  final DateTime endDate;
  final String imageUrl;
  final bool isActive;

  PromotionModel({
    required this.id,
    required this.title,
    required this.description,
    required this.discountPercent,
    required this.applicableDishes,
    required this.startDate,
    required this.endDate,
    this.imageUrl = '',
    this.isActive = true,
  });

  // Check if promotion is currently valid
  bool get isValid {
    final now = DateTime.now();
    return isActive && now.isAfter(startDate) && now.isBefore(endDate);
  }

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'discountPercent': discountPercent,
      'applicableDishes': applicableDishes,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'imageUrl': imageUrl,
      'isActive': isActive,
    };
  }

  // Create from Firestore document
  factory PromotionModel.fromMap(Map<String, dynamic> map, String documentId) {
    return PromotionModel(
      id: documentId,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      discountPercent: (map['discountPercent'] ?? 0).toDouble(),
      applicableDishes: List<String>.from(map['applicableDishes'] ?? []),
      startDate: (map['startDate'] as Timestamp).toDate(),
      endDate: (map['endDate'] as Timestamp).toDate(),
      imageUrl: map['imageUrl'] ?? '',
      isActive: map['isActive'] ?? true,
    );
  }

  // Create from Firestore DocumentSnapshot
  factory PromotionModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PromotionModel.fromMap(data, doc.id);
  }

  // Copy with method for updates
  PromotionModel copyWith({
    String? id,
    String? title,
    String? description,
    double? discountPercent,
    List<String>? applicableDishes,
    DateTime? startDate,
    DateTime? endDate,
    String? imageUrl,
    bool? isActive,
  }) {
    return PromotionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      discountPercent: discountPercent ?? this.discountPercent,
      applicableDishes: applicableDishes ?? this.applicableDishes,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      imageUrl: imageUrl ?? this.imageUrl,
      isActive: isActive ?? this.isActive,
    );
  }
}
