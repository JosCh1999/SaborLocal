// User Roles
class UserRole {
  static const String customer = 'customer';
  static const String admin = 'admin';
  static const String kitchen = 'kitchen';
  static const String employee = 'employee';
  static const String manager = 'manager';
}

// Order Status
class OrderStatus {
  static const String pending = 'pending';
  static const String preparing = 'preparing';
  static const String ready = 'ready';
  static const String completed = 'completed';
  static const String cancelled = 'cancelled';
}

// Order Type
class OrderType {
  static const String takeaway = 'takeaway';
  static const String dineIn = 'dine_in';
}

// Reservation Status
class ReservationStatus {
  static const String pending = 'pending';
  static const String confirmed = 'confirmed';
  static const String seated = 'seated';
  static const String completed = 'completed';
  static const String cancelled = 'cancelled';
}

// App Colors
class AppColors {
  static const primaryColor = 0xFFD84315; // Deep Orange
  static const secondaryColor = 0xFFFF6F00; // Amber
  static const accentColor = 0xFF558B2F; // Green
  static const backgroundColor = 0xFFFAFAFA;
  static const cardColor = 0xFFFFFFFF;
  static const textPrimary = 0xFF212121;
  static const textSecondary = 0xFF757575;
  static const errorColor = 0xFFD32F2F;
  static const successColor = 0xFF388E3C;
  static const warningColor = 0xFFF57C00;
}

// Collection Names
class Collections {
  static const String users = 'users';
  static const String dishes = 'dishes';
  static const String promotions = 'promotions';
  static const String orders = 'orders';
  static const String reservations = 'reservations';
  static const String ingredients = 'ingredients';
  static const String categories = 'categories';
}
