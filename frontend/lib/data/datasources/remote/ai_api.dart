import '../../../core/network/dio_client.dart';
import '../../../core/network/error_handler.dart';
import '../../../core/constants/api_endpoints.dart';

class AiApi {
  final DioClient _dio;

  AiApi(this._dio);

  Future<List<dynamic>> getRecommendations({int limit = 10}) async {
    try {
      final res = await _dio.get(
        ApiEndpoints.aiRecommendations,
        queryParameters: {'limit': limit},
      );

      return res.data as List<dynamic>;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<List<dynamic>> getPreferences() async {
    try {
      final res = await _dio.get(
        ApiEndpoints.aiPreferences,
        queryParameters: {},
      );

      return res.data as List<dynamic>;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  /// GET /ai/rules returns { "rules": ["R1", "R2", ...] }.
  /// Returns the inner list so the repository can map it to strings.
  Future<List<dynamic>> getRules({int limit = 10}) async {
    try {
      final res = await _dio.get(
        ApiEndpoints.aiRules,
        queryParameters: {'limit': limit},
      );

      final data = res.data;
      if (data is Map<String, dynamic>) {
        return (data['rules'] as List<dynamic>?) ?? <dynamic>[];
      }
      return data as List<dynamic>;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }
}