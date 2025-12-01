import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/dish_model.dart';
import '../models/promotion_model.dart';
import '../models/order_model.dart';
import '../models/reservation_model.dart';
import '../models/ingredient_model.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ==================== DISHES ====================

  // Get all dishes
  Stream<List<DishModel>> getDishes() {
    return _firestore
        .collection(Collections.dishes)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => DishModel.fromDocument(doc)).toList(),
        );
  }

  // Get available dishes
  Stream<List<DishModel>> getAvailableDishes() {
    return _firestore
        .collection(Collections.dishes)
        .where('isAvailable', isEqualTo: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => DishModel.fromDocument(doc)).toList(),
        );
  }

  // Get daily specials
  Stream<List<DishModel>> getDailySpecials() {
    return _firestore
        .collection(Collections.dishes)
        .where('isDailySpecial', isEqualTo: true)
        .where('isAvailable', isEqualTo: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => DishModel.fromDocument(doc)).toList(),
        );
  }

  // Get dishes by category
  Stream<List<DishModel>> getDishesByCategory(String category) {
    return _firestore
        .collection(Collections.dishes)
        .where('category', isEqualTo: category)
        .where('isAvailable', isEqualTo: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => DishModel.fromDocument(doc)).toList(),
        );
  }

  // Get single dish
  Future<DishModel?> getDish(String dishId) async {
    try {
      final doc = await _firestore
          .collection(Collections.dishes)
          .doc(dishId)
          .get();

      if (doc.exists) {
        return DishModel.fromDocument(doc);
      }
      return null;
    } catch (e) {
      throw 'Error al obtener plato: $e';
    }
  }

  // Add dish (Admin)
  Future<String> addDish(DishModel dish) async {
    try {
      final docRef = await _firestore
          .collection(Collections.dishes)
          .add(dish.toMap());
      return docRef.id;
    } catch (e) {
      throw 'Error al agregar plato: $e';
    }
  }

  // Update dish (Admin)
  Future<void> updateDish(String dishId, Map<String, dynamic> updates) async {
    try {
      await _firestore
          .collection(Collections.dishes)
          .doc(dishId)
          .update(updates);
    } catch (e) {
      throw 'Error al actualizar plato: $e';
    }
  }

  // Delete dish (Admin)
  Future<void> deleteDish(String dishId) async {
    try {
      await _firestore.collection(Collections.dishes).doc(dishId).delete();
    } catch (e) {
      throw 'Error al eliminar plato: $e';
    }
  }

  // ==================== PROMOTIONS ====================

  // Get active promotions
  Stream<List<PromotionModel>> getActivePromotions() {
    final now = DateTime.now();
    return _firestore
        .collection(Collections.promotions)
        .where('isActive', isEqualTo: true)
        .where('endDate', isGreaterThan: Timestamp.fromDate(now))
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => PromotionModel.fromDocument(doc))
              .where((promo) => promo.isValid)
              .toList(),
        );
  }

  // Get all promotions (Admin)
  Stream<List<PromotionModel>> getAllPromotions() {
    return _firestore
        .collection(Collections.promotions)
        .orderBy('startDate', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => PromotionModel.fromDocument(doc))
              .toList(),
        );
  }

  // Add promotion (Admin)
  Future<String> addPromotion(PromotionModel promotion) async {
    try {
      final docRef = await _firestore
          .collection(Collections.promotions)
          .add(promotion.toMap());
      return docRef.id;
    } catch (e) {
      throw 'Error al agregar promoción: $e';
    }
  }

  // Update promotion (Admin)
  Future<void> updatePromotion(
    String promotionId,
    Map<String, dynamic> updates,
  ) async {
    try {
      await _firestore
          .collection(Collections.promotions)
          .doc(promotionId)
          .update(updates);
    } catch (e) {
      throw 'Error al actualizar promoción: $e';
    }
  }

  // Delete promotion (Admin)
  Future<void> deletePromotion(String promotionId) async {
    try {
      await _firestore
          .collection(Collections.promotions)
          .doc(promotionId)
          .delete();
    } catch (e) {
      throw 'Error al eliminar promoción: $e';
    }
  }

  // ==================== ORDERS ====================

  // Create order
  Future<String> createOrder(OrderModel order) async {
    try {
      final docRef = await _firestore
          .collection(Collections.orders)
          .add(order.toMap());

      // Update user order history
      await _firestore.collection(Collections.users).doc(order.userId).update({
        'orderHistory': FieldValue.arrayUnion([docRef.id]),
      });

      return docRef.id;
    } catch (e) {
      throw 'Error al crear pedido: $e';
    }
  }

  // Get user orders
  Stream<List<OrderModel>> getUserOrders(String userId) {
    return _firestore
        .collection(Collections.orders)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => OrderModel.fromDocument(doc)).toList(),
        );
  }

  // Get all orders (Kitchen/Admin)
  Stream<List<OrderModel>> getAllOrders() {
    return _firestore
        .collection(Collections.orders)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => OrderModel.fromDocument(doc)).toList(),
        );
  }

  // Get pending orders (Kitchen)
  Stream<List<OrderModel>> getPendingOrders() {
    return _firestore
        .collection(Collections.orders)
        .where('status', whereIn: [OrderStatus.pending, OrderStatus.preparing])
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => OrderModel.fromDocument(doc)).toList(),
        );
  }

  // Update order status
  Future<void> updateOrderStatus(String orderId, String status) async {
    try {
      await _firestore.collection(Collections.orders).doc(orderId).update({
        'status': status,
      });
    } catch (e) {
      throw 'Error al actualizar estado del pedido: $e';
    }
  }

  // ==================== RESERVATIONS ====================

  // Create reservation
  Future<String> createReservation(ReservationModel reservation) async {
    try {
      final docRef = await _firestore
          .collection(Collections.reservations)
          .add(reservation.toMap());
      return docRef.id;
    } catch (e) {
      throw 'Error al crear reserva: $e';
    }
  }

  // Get user reservations
  Stream<List<ReservationModel>> getUserReservations(String userId) {
    return _firestore
        .collection(Collections.reservations)
        .where('userId', isEqualTo: userId)
        .orderBy('dateTime', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ReservationModel.fromDocument(doc))
              .toList(),
        );
  }

  // Get all reservations (Kitchen/Admin)
  Stream<List<ReservationModel>> getAllReservations() {
    return _firestore
        .collection(Collections.reservations)
        .orderBy('dateTime', descending: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ReservationModel.fromDocument(doc))
              .toList(),
        );
  }

  // Get pending reservations (Kitchen)
  Stream<List<ReservationModel>> getPendingReservations() {
    return _firestore
        .collection(Collections.reservations)
        .where(
          'status',
          whereIn: [ReservationStatus.pending, ReservationStatus.confirmed],
        )
        .orderBy('dateTime', descending: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ReservationModel.fromDocument(doc))
              .toList(),
        );
  }

  // Update reservation status
  Future<void> updateReservationStatus(
    String reservationId,
    String status,
  ) async {
    try {
      await _firestore
          .collection(Collections.reservations)
          .doc(reservationId)
          .update({'status': status});
    } catch (e) {
      throw 'Error al actualizar estado de la reserva: $e';
    }
  }

  // Update table number
  Future<void> updateTableNumber(
    String reservationId,
    String tableNumber,
  ) async {
    try {
      await _firestore
          .collection(Collections.reservations)
          .doc(reservationId)
          .update({'tableNumber': tableNumber});
    } catch (e) {
      throw 'Error al actualizar número de mesa: $e';
    }
  }

  // ==================== INGREDIENTS ====================

  // Get all ingredients
  Stream<List<IngredientModel>> getIngredients() {
    return _firestore
        .collection(Collections.ingredients)
        .orderBy('name')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => IngredientModel.fromDocument(doc))
              .toList(),
        );
  }

  // Get low stock ingredients
  Stream<List<IngredientModel>> getLowStockIngredients() {
    return _firestore
        .collection(Collections.ingredients)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => IngredientModel.fromDocument(doc))
              .where((ingredient) => ingredient.isLowStock)
              .toList(),
        );
  }

  // Add ingredient
  Future<String> addIngredient(IngredientModel ingredient) async {
    try {
      final docRef = await _firestore
          .collection(Collections.ingredients)
          .add(ingredient.toMap());
      return docRef.id;
    } catch (e) {
      throw 'Error al agregar ingrediente: $e';
    }
  }

  // Update ingredient stock
  Future<void> updateIngredientStock({
    required String ingredientId,
    required double newStock,
    required String updatedBy,
  }) async {
    try {
      await _firestore
          .collection(Collections.ingredients)
          .doc(ingredientId)
          .update({
            'currentStock': newStock,
            'lastUpdated': Timestamp.fromDate(DateTime.now()),
            'updatedBy': updatedBy,
          });
    } catch (e) {
      throw 'Error al actualizar stock: $e';
    }
  }

  // Delete ingredient
  Future<void> deleteIngredient(String ingredientId) async {
    try {
      await _firestore
          .collection(Collections.ingredients)
          .doc(ingredientId)
          .delete();
    } catch (e) {
      throw 'Error al eliminar ingrediente: $e';
    }
  }

  // ==================== ANALYTICS (Manager) ====================

  // Get sales data for date range
  Future<List<OrderModel>> getSalesData({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final snapshot = await _firestore
          .collection(Collections.orders)
          .where('status', whereIn: [OrderStatus.ready, OrderStatus.completed])
          .where(
            'createdAt',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startDate),
          )
          .where('createdAt', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .get();

      return snapshot.docs.map((doc) => OrderModel.fromDocument(doc)).toList();
    } catch (e) {
      throw 'Error al obtener datos de ventas: $e';
    }
  }

  // Get total sales amount
  Future<double> getTotalSales({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final orders = await getSalesData(startDate: startDate, endDate: endDate);
      return orders.fold<double>(0.0, (sum, order) => sum + order.totalAmount);
    } catch (e) {
      throw 'Error al calcular ventas totales: $e';
    }
  }
}
