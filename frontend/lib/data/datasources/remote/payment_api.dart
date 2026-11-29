import '../../../core/network/dio_client.dart';
import '../../../core/network/error_handler.dart';
import '../../../core/constants/api_endpoints.dart';

class PaymentApi {
  final DioClient _dio;
  PaymentApi(this._dio);

  Future<Map<String, dynamic>> createPaymentIntent({
    required int amount,
    required int userId,
  }) async {
    try {
      final res = await _dio.post(ApiEndpoints.createPaymentIntent,
          data: {'amount': amount, 'userId': userId});
      return res.data as Map<String, dynamic>;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<List<dynamic>> getAllPayments() async {
    try {
      final res = await _dio.get(ApiEndpoints.allPayments, queryParameters: {});
      return res.data as List<dynamic>;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }
}