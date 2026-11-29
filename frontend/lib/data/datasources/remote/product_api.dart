import '../../../core/network/dio_client.dart';
import '../../../core/network/error_handler.dart';
import '../../../core/constants/api_endpoints.dart';

class ProductApi {
  final DioClient _dio;
  ProductApi(this._dio);

  Future<List<dynamic>> getAllProducts() async {
    try {
      final res = await _dio.get(ApiEndpoints.allProducts);
      return (res.data as List<dynamic>?) ?? [];
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<Map<String, dynamic>> getProductById(int id) async {
    try {
      final res = await _dio.get(ApiEndpoints.productById(id));
      return res.data as Map<String, dynamic>;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<List<dynamic>> getProductsByCategory(int categoryId) async {
    try {
      final res = await _dio.get(ApiEndpoints.productsByCategory(categoryId));
      return (res.data as List<dynamic>?) ?? [];
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<List<dynamic>> searchProducts(
    String query,
    int page,
    int limit,
  ) async {
    try {
      final res = await _dio.get(
        ApiEndpoints.searchProducts,
        queryParameters: {
          'search': query,
          'page': page,
          'limit': limit,
        },
      );

      // FIX: Backend may return either a plain List or a paginated Map
      // like { "data": [...], "total": 42 }. Both cases are handled safely.
      final raw = res.data;
      if (raw == null) return [];
      if (raw is List) return raw;
      if (raw is Map<String, dynamic>) {
        // Try common envelope keys: data, results, items, products
        for (final key in ['data', 'results', 'items', 'products']) {
          if (raw[key] is List) return raw[key] as List<dynamic>;
        }
        // If none matched, return empty rather than crash
        return [];
      }
      return [];
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }
}