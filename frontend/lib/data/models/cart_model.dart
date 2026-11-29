import 'product_model.dart';

class CartModel {
  final int id, quantity;
  final double totalPrice, totalOrderPrice;
  final ProductModel? product;

  const CartModel({
    required this.id, required this.quantity,
    required this.totalPrice, required this.totalOrderPrice,
    this.product,
  });

  factory CartModel.fromJson(Map<String, dynamic> j) => CartModel(
        id:             (j['id'] as num).toInt(),
        quantity:       (j['quantity']       as num?)?.toInt()    ?? 1,
        totalPrice:     (j['totalPrice']     as num?)?.toDouble() ?? 0,
        totalOrderPrice:(j['totalOrderPrice'] as num?)?.toDouble() ?? 0,
        product: j['product'] != null
            ? ProductModel.fromJson(j['product'] as Map<String, dynamic>)
            : null,
      );
}