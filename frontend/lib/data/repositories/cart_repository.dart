import '../datasources/remote/cart_api.dart';
import '../models/cart_model.dart';

class CartRepository {
  final CartApi _api;
  CartRepository(this._api);

  Future<CartModel> addToCart(int userId, int productId, int quantity) async {
    final data = await _api.addToCart(userId, productId, quantity);
    return CartModel.fromJson(data);
  }

  Future<List<CartModel>> getCartByUser(int userId) async {
    final list = await _api.getCartByUser(userId);
    return list.map((e) => CartModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> increaseQuantity(int cartId) => _api.increaseQuantity(cartId);
  Future<void> decreaseQuantity(int cartId) => _api.decreaseQuantity(cartId);
  Future<void> removeItem(int cartId) => _api.removeItem(cartId);
  Future<void> clearCart(int userId) => _api.clearCart(userId);
}