import '../../../core/network/dio_client.dart';
import '../../../core/network/error_handler.dart';
import '../../../core/constants/api_endpoints.dart';

class CartApi {
  final DioClient _dio;
  CartApi(this._dio);

  // Dio is configured with validateStatus < 500, so 4xx responses do not
  // throw. This helper turns them into real errors with the server message.
  void _check(dynamic res, String action) {
    final code = res.statusCode ?? 0;
    if (code < 200 || code >= 300) {
      throw Exception('$action failed ($code): ${res.data}');
    }
  }

  Future<Map<String, dynamic>> addToCart(
      int userId, int productId, int quantity) async {
    try {
      final res = await _dio.post(ApiEndpoints.addToCart,
          data: {'user': userId, 'product': productId, 'quantity': quantity});
      _check(res, 'addToCart');
      return res.data as Map<String, dynamic>;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<List<dynamic>> getCartByUser(int userId) async {
    try {
      final res = await _dio.get(ApiEndpoints.cartByUser(userId));
      _check(res, 'getCartByUser');
      return res.data as List<dynamic>;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<void> increaseQuantity(int cartId) async {
    try {
      final res = await _dio.patch(ApiEndpoints.increaseQty(cartId));
      _check(res, 'increaseQuantity');
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<void> decreaseQuantity(int cartId) async {
    try {
      final res = await _dio.patch(ApiEndpoints.decreaseQty(cartId));
      _check(res, 'decreaseQuantity');
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<void> removeItem(int cartId) async {
    try {
      final res = await _dio.delete(ApiEndpoints.removeCart(cartId));
      _check(res, 'removeItem');
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<void> clearCart(int userId) async {
    try {
      final res = await _dio.delete(ApiEndpoints.clearCart(userId));
      _check(res, 'clearCart');
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }
}