import 'package:flutter/foundation.dart';
import 'dish_model.dart';

class CartItem {
  final DishModel dish;
  int quantity;
  String specialInstructions;

  CartItem({
    required this.dish,
    required this.quantity,
    this.specialInstructions = '',
  });

  double get totalPrice => dish.price * quantity;
}

class CartModel extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  double _discountPercent = 0.0;
  String? _promotionCode;

  double get discountPercent => _discountPercent;
  String? get promotionCode => _promotionCode;

  double get subtotal => _items.fold(0.0, (sum, item) => sum + item.totalPrice);

  double get discountAmount => subtotal * (_discountPercent / 100);

  double get totalAmount => subtotal - discountAmount;

  void applyDiscount(double percent, {String? code}) {
    _discountPercent = percent;
    _promotionCode = code;
    notifyListeners();
  }

  void removeDiscount() {
    _discountPercent = 0.0;
    _promotionCode = null;
    notifyListeners();
  }

  void addItem(DishModel dish, int quantity, String instructions) {
    // Check if item already exists with same instructions
    final existingIndex = _items.indexWhere(
      (item) =>
          item.dish.id == dish.id && item.specialInstructions == instructions,
    );

    if (existingIndex >= 0) {
      _items[existingIndex].quantity += quantity;
    } else {
      _items.add(
        CartItem(
          dish: dish,
          quantity: quantity,
          specialInstructions: instructions,
        ),
      );
    }
    notifyListeners();
  }

  void removeItem(CartItem item) {
    _items.remove(item);
    // Optional: remove discount if cart becomes empty?
    if (_items.isEmpty) {
      removeDiscount();
    }
    notifyListeners();
  }

  void updateQuantity(CartItem item, int newQuantity) {
    if (newQuantity <= 0) {
      removeItem(item);
    } else {
      item.quantity = newQuantity;
      notifyListeners();
    }
  }

  void clear() {
    _items.clear();
    removeDiscount();
    notifyListeners();
  }
}
