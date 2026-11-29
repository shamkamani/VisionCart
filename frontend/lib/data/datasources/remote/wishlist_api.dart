import '../../../core/network/dio_client.dart';
import '../../../core/network/error_handler.dart';
import '../../../core/constants/api_endpoints.dart';

class WishlistApi {
  final DioClient _dio;
  WishlistApi(this._dio);

  Future<void> addToWishlist(int productId) async {
    try {
      await _dio.post(ApiEndpoints.addWishlist(productId));
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<List<dynamic>> getMyWishlist() async {
    try {
      final res = await _dio.get(ApiEndpoints.myWishlist,);
      return res.data as List<dynamic>;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<void> removeFromWishlist(int productId) async {
    try {
      await _dio.delete(ApiEndpoints.removeWishlist(productId));
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<bool> checkWishlisted(int productId) async {
    try {
      final res = await _dio.get(ApiEndpoints.checkWishlist(productId));
      final data = res.data;
      if (data is Map) return data['isWishlisted'] as bool? ?? false;
      return false;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }
}