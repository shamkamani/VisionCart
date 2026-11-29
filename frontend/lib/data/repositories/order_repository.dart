import '../datasources/remote/order_api.dart';
import '../models/order_model.dart';

class OrderRepository {
  final OrderApi _api;
  OrderRepository(this._api);

  Future<OrderModel> createOrder(CreateOrderDto dto) async {
    final data = await _api.createOrder(dto);
    final orderMap = data['order'] as Map<String, dynamic>? ?? data;
    return OrderModel.fromJson(orderMap);
  }

  Future<List<OrderModel>> getAllOrders() async {
    final list = await _api.getAllOrders();
    return list
        .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<OrderModel>> getUserOrders(int userId) async {
    final list = await _api.getUserOrders(userId);
    return list
        .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<OrderModel> getOrderById(int id) async {
    final data = await _api.getOrderById(id);
    return OrderModel.fromJson(data);
  }

  Future<OrderTrackingModel> getTracking(int id) async {
    final data = await _api.getTracking(id);
    return OrderTrackingModel.fromJson(data);
  }

  Future<void> cancelOrder(int id, int userId) =>
      _api.cancelOrder(id, userId);

  Future<void> updateStatus(int id, String status, {String? note}) =>
      _api.updateStatus(id, status, note: note);

  Future<OrderModel> updateOrder(int id, Map<String, dynamic> data) async {
    final res = await _api.updateOrder(id, data);
    return OrderModel.fromJson(res['order'] as Map<String, dynamic>? ?? res);
  }
}

class CreateOrderDto {
  final String firstName;
  final String lastName;
  final String email;
  final String mobileNo;
  final String address;
  final String city;
  final String state;
  final String paymentType; // 'Stripe' | 'COD'
  final String? paymentIntentId; // required for Stripe
  final int userId;
  final List<Map<String, dynamic>> products; // {productId, quantity}

  CreateOrderDto({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.mobileNo,
    required this.address,
    required this.city,
    required this.state,
    required this.paymentType,
    required this.userId,
    required this.products,
    this.paymentIntentId,
  });

  Map<String, dynamic> toJson() => {
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'mobileNo': mobileNo,
        'address': address,
        'city': city,
        'state': state,
        'paymentType': paymentType,
        if (paymentIntentId != null) 'paymentIntentId': paymentIntentId,
        'userId': userId,
        'products': products,
      };
}