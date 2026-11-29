import '../../../core/network/dio_client.dart';
import '../../../core/network/error_handler.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../models/ar_session_model.dart';

class ArApi {
  final DioClient _dio;

  ArApi(this._dio);

  Future<void> logSession(CreateArSessionDto dto) async {
    try {
      await _dio.post(
        ApiEndpoints.logArSession,
        data: dto.toJson(),
      );
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<List<dynamic>> getTopArProducts() async {
    try {
      final res = await _dio.get(
        ApiEndpoints.arTopProducts,
        queryParameters: {},
      );

      return res.data as List<dynamic>;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<int> getSessionCount() async {
    try {
      final res = await _dio.get(
        ApiEndpoints.arSessionCount,
        queryParameters: {},
      );

      return (res.data['count'] as num?)?.toInt() ?? 0;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }
}