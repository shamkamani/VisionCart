import 'package:flutter/material.dart';
import 'product_model.dart';

double _d(dynamic v) =>
    v is num ? v.toDouble() : (double.tryParse('${v ?? ''}') ?? 0);

class OrderItemModel {
  final int productId, quantity;
  final String title;
  final double unitPrice;
  const OrderItemModel({
    required this.productId,
    required this.quantity,
    required this.title,
    required this.unitPrice,
  });

  double get lineTotal => unitPrice * quantity;

  factory OrderItemModel.fromJson(Map<String, dynamic> j) => OrderItemModel(
        productId: (j['productId'] as num?)?.toInt() ?? 0,
        quantity: (j['quantity'] as num?)?.toInt() ?? 1,
        title: j['title'] as String? ?? '',
        unitPrice: _d(j['unitPrice']),
      );
}

class OrderEvent {
  final String status, label;
  final String? note;
  final DateTime? at;
  const OrderEvent(
      {required this.status, required this.label, this.note, this.at});

  factory OrderEvent.fromJson(Map<String, dynamic> j) => OrderEvent(
        status: j['status'] as String? ?? '',
        label: j['label'] as String? ?? (j['status'] as String? ?? ''),
        note: j['note'] as String?,
        at: DateTime.tryParse('${j['at'] ?? j['createdAt'] ?? ''}'),
      );
}

class TrackingStep {
  final String status, label;
  final bool done;
  final DateTime? at;
  const TrackingStep(
      {required this.status,
      required this.label,
      required this.done,
      this.at});

  factory TrackingStep.fromJson(Map<String, dynamic> j) => TrackingStep(
        status: j['status'] as String? ?? '',
        label: j['label'] as String? ?? '',
        done: j['done'] == true,
        at: DateTime.tryParse('${j['at'] ?? ''}'),
      );
}

class OrderTrackingModel {
  final int id;
  final String status, paymentType, paymentStatus;
  final double total;
  final DateTime? createdAt;
  final List<TrackingStep> steps;
  final List<OrderEvent> history;

  const OrderTrackingModel({
    required this.id,
    required this.status,
    required this.paymentType,
    required this.paymentStatus,
    required this.total,
    required this.createdAt,
    required this.steps,
    required this.history,
  });

  bool get isCancelled => status.toLowerCase() == 'cancelled';
  bool get canCancel => status.toLowerCase() == 'pending';

  factory OrderTrackingModel.fromJson(Map<String, dynamic> j) =>
      OrderTrackingModel(
        id: (j['id'] as num).toInt(),
        status: j['status'] as String? ?? 'pending',
        paymentType: j['paymentType'] as String? ?? '',
        paymentStatus: j['paymentStatus'] as String? ?? 'unpaid',
        total: _d(j['total']),
        createdAt: DateTime.tryParse('${j['createdAt'] ?? ''}'),
        steps: (j['steps'] as List<dynamic>? ?? [])
            .map((e) => TrackingStep.fromJson(e as Map<String, dynamic>))
            .toList(),
        history: (j['history'] as List<dynamic>? ?? [])
            .map((e) => OrderEvent.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class OrderModel {
  final int id;
  final String firstName, lastName, email, mobileNo, address,
      city, state, paymentType, status, paymentStatus;
  final List<ProductModel> products; // legacy, may be empty
  final List<OrderItemModel> items;
  final List<OrderEvent> history;
  final double totalAmount;
  final DateTime? createdAt;

  const OrderModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.mobileNo,
    required this.address,
    required this.city,
    required this.state,
    required this.paymentType,
    required this.status,
    required this.products,
    this.paymentStatus = 'unpaid',
    this.items = const [],
    this.history = const [],
    this.totalAmount = 0,
    this.createdAt,
  });

  String get fullName => '$firstName $lastName';
  bool get canCancel => status.toLowerCase() == 'pending';
  bool get isPaid => paymentStatus.toLowerCase() == 'paid';

  Color get statusColor {
    switch (status.toLowerCase()) {
      case 'delivered':  return const Color(0xFF4CAF50);
      case 'cancelled':  return const Color(0xFFE53935);
      case 'shipped':    return const Color(0xFF5B9BD5);
      case 'processing': return const Color(0xFFFF9800);
      default:           return const Color(0xFF7C83FD); // pending
    }
  }

  String get statusLabel => status.isEmpty
      ? 'Pending'
      : status[0].toUpperCase() + status.substring(1).toLowerCase();

  factory OrderModel.fromJson(Map<String, dynamic> j) {
    List<ProductModel> prods = [];
    try {
      prods = (j['products'] as List<dynamic>? ?? [])
          .map((p) => ProductModel.fromJson(p as Map<String, dynamic>))
          .toList();
    } catch (_) {}

    return OrderModel(
      id: (j['id'] as num).toInt(),
      firstName:   j['firstName']   as String? ?? '',
      lastName:    j['lastName']    as String? ?? '',
      email:       j['email']       as String? ?? '',
      mobileNo:    j['mobileNo']    as String? ?? '',
      address:     j['address']     as String? ?? '',
      city:        j['city']        as String? ?? '',
      state:       j['state']       as String? ?? '',
      paymentType: j['paymentType'] as String? ?? 'COD',
      status:      j['status']      as String? ?? 'pending',
      paymentStatus: j['paymentStatus'] as String? ?? 'unpaid',
      products: prods,
      items: (j['items'] as List<dynamic>? ?? [])
          .map((e) => OrderItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      history: (j['statusHistory'] as List<dynamic>? ?? [])
          .map((e) => OrderEvent.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalAmount: _d(j['total'] ?? j['totalAmount']),
      createdAt: DateTime.tryParse('${j['createdAt'] ?? ''}'),
    );
  }

  OrderModel copyWith({String? status, String? paymentStatus}) => OrderModel(
        id: id, firstName: firstName, lastName: lastName,
        email: email, mobileNo: mobileNo, address: address,
        city: city, state: state, paymentType: paymentType,
        status: status ?? this.status,
        paymentStatus: paymentStatus ?? this.paymentStatus,
        products: products, items: items, history: history,
        totalAmount: totalAmount, createdAt: createdAt,
      );
}

class OrderProductDto {
  final int productId, quantity;
  final double totalPrice;
  const OrderProductDto(
      {required this.productId,
      required this.quantity,
      required this.totalPrice});
  Map<String, dynamic> toJson() =>
      {'productId': productId, 'quantity': quantity, 'totalPrice': totalPrice};
}