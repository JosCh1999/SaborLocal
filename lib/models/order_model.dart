import 'package:cloud_firestore/cloud_firestore.dart';

class OrderItem {
  final String dishId;
  final String dishName;
  final double price;
  final int quantity;
  final String? specialInstructions;

  OrderItem({
    required this.dishId,
    required this.dishName,
    required this.price,
    required this.quantity,
    this.specialInstructions,
  });

  double get totalPrice => price * quantity;

  Map<String, dynamic> toMap() {
    return {
      'dishId': dishId,
      'dishName': dishName,
      'price': price,
      'quantity': quantity,
      'specialInstructions': specialInstructions,
    };
  }

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      dishId: map['dishId'] ?? '',
      dishName: map['dishName'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      quantity: map['quantity'] ?? 1,
      specialInstructions: map['specialInstructions'],
    );
  }
}

class OrderModel {
  final String id;
  final String userId;
  final String userName;
  final String userPhone;
  final List<OrderItem> items;
  final double totalAmount;
  final String type; // 'takeaway' or 'dine_in'
  final String
  status; // 'pending', 'preparing', 'ready', 'completed', 'cancelled'
  final DateTime createdAt;
  final DateTime? scheduledTime;
  final String? specialInstructions;
  final double? discountAmount;

  OrderModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userPhone,
    required this.items,
    required this.totalAmount,
    required this.type,
    required this.status,
    required this.createdAt,
    this.scheduledTime,
    this.specialInstructions,
    this.discountAmount,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userPhone': userPhone,
      'items': items.map((item) => item.toMap()).toList(),
      'totalAmount': totalAmount,
      'type': type,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'scheduledTime': scheduledTime != null
          ? Timestamp.fromDate(scheduledTime!)
          : null,
      'specialInstructions': specialInstructions,
      'discountAmount': discountAmount,
    };
  }

  // Create from Firestore document
  factory OrderModel.fromMap(Map<String, dynamic> map, String documentId) {
    return OrderModel(
      id: documentId,
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      userPhone: map['userPhone'] ?? '',
      items: (map['items'] as List<dynamic>)
          .map((item) => OrderItem.fromMap(item as Map<String, dynamic>))
          .toList(),
      totalAmount: (map['totalAmount'] ?? 0).toDouble(),
      type: map['type'] ?? 'takeaway',
      status: map['status'] ?? 'pending',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      scheduledTime: map['scheduledTime'] != null
          ? (map['scheduledTime'] as Timestamp).toDate()
          : null,
      specialInstructions: map['specialInstructions'],
      discountAmount: (map['discountAmount'] ?? 0).toDouble(),
    );
  }

  // Create from Firestore DocumentSnapshot
  factory OrderModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return OrderModel.fromMap(data, doc.id);
  }

  // Copy with method for updates
  OrderModel copyWith({
    String? id,
    String? userId,
    String? userName,
    String? userPhone,
    List<OrderItem>? items,
    double? totalAmount,
    String? type,
    String? status,
    DateTime? createdAt,
    DateTime? scheduledTime,
    String? specialInstructions,
    double? discountAmount,
  }) {
    return OrderModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userPhone: userPhone ?? this.userPhone,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      type: type ?? this.type,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      specialInstructions: specialInstructions ?? this.specialInstructions,
      discountAmount: discountAmount ?? this.discountAmount,
    );
  }
}
