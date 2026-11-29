enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

enum OrderStatus { pending, processing, shipped, delivered, cancelled }

enum PaymentType { cod, card }

enum AccountType { user, admin }

enum UserStatus { active, inactive, banned }

enum ProductSortBy { newest, priceAsc, priceDesc, rating, popular }

enum ArAction { placed, rotated, scaled, removed, screenshot }

enum LoadState { initial, loading, loaded, error }

extension OrderStatusExt on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.pending:    return 'Pending';
      case OrderStatus.processing: return 'Processing';
      case OrderStatus.shipped:    return 'Shipped';
      case OrderStatus.delivered:  return 'Delivered';
      case OrderStatus.cancelled:  return 'Cancelled';
    }
  }

  static OrderStatus fromString(String s) {
    switch (s.toLowerCase()) {
      case 'processing': return OrderStatus.processing;
      case 'shipped':    return OrderStatus.shipped;
      case 'delivered':  return OrderStatus.delivered;
      case 'cancelled':  return OrderStatus.cancelled;
      default:           return OrderStatus.pending;
    }
  }
}

extension PaymentTypeExt on PaymentType {
  String get value => this == PaymentType.cod ? 'cod' : 'card';

  static PaymentType fromString(String s) =>
      s == 'card' ? PaymentType.card : PaymentType.cod;
}