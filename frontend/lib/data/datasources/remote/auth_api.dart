import '../../../core/network/dio_client.dart';
import '../../../core/network/error_handler.dart';
import '../../../core/constants/api_endpoints.dart';

class AuthApi {
  final DioClient _dio;
  AuthApi(this._dio);

  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String? phone,
  }) async {
    try {
      final res = await _dio.post(ApiEndpoints.register, data: {
        'email':     email,
        'password':  password,
        'firstName': firstName,
        'lastName':  lastName,
        'phone':     phone ?? '',
      });
      return res.data as Map<String, dynamic>;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final res = await _dio.post(ApiEndpoints.login,
          data: {'email': email, 'password': password});
      return res.data as Map<String, dynamic>;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<Map<String, dynamic>> adminLogin({
    required String email,
    required String password,
  }) async {
    try {
      final res = await _dio.post(ApiEndpoints.adminLogin,
          data: {'email': email, 'password': password});
      return res.data as Map<String, dynamic>;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<Map<String, dynamic>> verifySignupOtp(String email, String otp) async {
    try {
      final res = await _dio.post(ApiEndpoints.verifySignupOtp,
          data: {'email': email, 'otp': otp});
      return res.data as Map<String, dynamic>;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<Map<String, dynamic>> resendSignupOtp(String email) async {
    try {
      final res = await _dio.post(ApiEndpoints.resendSignupOtp,
          data: {'email': email});
      return res.data as Map<String, dynamic>;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<Map<String, dynamic>> sendOtp(String email) async {
    try {
      final res = await _dio.post(ApiEndpoints.sendOtp, data: {'email': email});
      return res.data as Map<String, dynamic>;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<Map<String, dynamic>> verifyOtp(String email, String otp) async {
    try {
      final res = await _dio.post(ApiEndpoints.verifyOtp,
          data: {'email': email, 'otp': otp});
      return res.data as Map<String, dynamic>;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<Map<String, dynamic>> resetPassword(
      String email, String newPassword) async {
    try {
      final res = await _dio.post(ApiEndpoints.resetPassword,
          data: {'email': email, 'newPassword': newPassword});
      return res.data as Map<String, dynamic>;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }
}