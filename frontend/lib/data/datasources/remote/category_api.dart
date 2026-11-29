import '../../../core/network/dio_client.dart';
import '../../../core/network/error_handler.dart';
import '../../../core/constants/api_endpoints.dart';

class CategoryApi {
  final DioClient _dio;
  CategoryApi(this._dio);

  Future<List<dynamic>> getAllCategories() async {
    try {
      final res = await _dio.get(ApiEndpoints.allCategories,);
      
      return res.data as List<dynamic>;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<Map<String, dynamic>> getCategoryById(int id) async {
    try {
      final res = await _dio.get(ApiEndpoints.categoryById(id), queryParameters: {});
      return res.data as Map<String, dynamic>;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }
}