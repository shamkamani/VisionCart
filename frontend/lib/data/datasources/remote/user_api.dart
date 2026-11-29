import '../../../core/network/dio_client.dart';
import '../../../core/network/error_handler.dart';
import '../../../core/constants/api_endpoints.dart';

class UserApi {
  final DioClient _dio;
  UserApi(this._dio);

  Future<Map<String, dynamic>> getUserById(int id) async {
    try {
      final res = await _dio.get(ApiEndpoints.userById(id));
      return res.data as Map<String, dynamic>;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<Map<String, dynamic>> updateUser(
      int id, Map<String, dynamic> data) async {
    try {
      final res =
          await _dio.patch(ApiEndpoints.updateUser(id), data: data);
      return res.data as Map<String, dynamic>;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<void> deleteUser(int id) async {
    try {
      await _dio.delete(ApiEndpoints.deleteUser(id));
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }
}