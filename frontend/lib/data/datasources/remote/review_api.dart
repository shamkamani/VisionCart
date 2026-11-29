import '../../../core/network/dio_client.dart';
import '../../../core/network/error_handler.dart';
import '../../../core/constants/api_endpoints.dart';

class ReviewApi {
  final DioClient _dio;
  ReviewApi(this._dio);

  Future<Map<String, dynamic>> createReview({
    required int userId,
    required int productId,
    required String comment,
    required int rating,
  }) async {
    try {
      final res = await _dio.post(ApiEndpoints.createReview, data: {
        'userId':    userId,
        'productId': productId,
        'comment':   comment,
        'rating':    rating,
      });
      return res.data as Map<String, dynamic>;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<List<dynamic>> getReviewsByProduct(int productId) async {
    try {
      final res = await _dio.get(ApiEndpoints.reviewsByProduct(productId));
      return res.data as List<dynamic>;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<List<dynamic>> getReviewsByUser(int userId) async {
    try {
      final res = await _dio.get(ApiEndpoints.reviewsByUser(userId));
      return res.data as List<dynamic>;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }
}