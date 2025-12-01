import 'package:cloud_firestore/cloud_firestore.dart';

class ReservationModel {
  final String id;
  final String userId;
  final String userName;
  final String phone;
  final int numberOfPeople;
  final DateTime dateTime;
  final String
  status; // 'pending', 'confirmed', 'seated', 'completed', 'cancelled'
  final String? specialRequests;
  final String? tableNumber;
  final DateTime createdAt;

  ReservationModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.phone,
    required this.numberOfPeople,
    required this.dateTime,
    required this.status,
    this.specialRequests,
    this.tableNumber,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'phone': phone,
      'numberOfPeople': numberOfPeople,
      'dateTime': Timestamp.fromDate(dateTime),
      'status': status,
      'specialRequests': specialRequests,
      'tableNumber': tableNumber,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Create from Firestore document
  factory ReservationModel.fromMap(
    Map<String, dynamic> map,
    String documentId,
  ) {
    return ReservationModel(
      id: documentId,
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      phone: map['phone'] ?? '',
      numberOfPeople: map['numberOfPeople'] ?? 1,
      dateTime: (map['dateTime'] as Timestamp).toDate(),
      status: map['status'] ?? 'pending',
      specialRequests: map['specialRequests'],
      tableNumber: map['tableNumber'],
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  // Create from Firestore DocumentSnapshot
  factory ReservationModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ReservationModel.fromMap(data, doc.id);
  }

  // Copy with method for updates
  ReservationModel copyWith({
    String? id,
    String? userId,
    String? userName,
    String? phone,
    int? numberOfPeople,
    DateTime? dateTime,
    String? status,
    String? specialRequests,
    String? tableNumber,
    DateTime? createdAt,
  }) {
    return ReservationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      phone: phone ?? this.phone,
      numberOfPeople: numberOfPeople ?? this.numberOfPeople,
      dateTime: dateTime ?? this.dateTime,
      status: status ?? this.status,
      specialRequests: specialRequests ?? this.specialRequests,
      tableNumber: tableNumber ?? this.tableNumber,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
