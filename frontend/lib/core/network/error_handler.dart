import 'package:dio/dio.dart';

class AppException implements Exception {
  final String message;
  final int? statusCode;

  const AppException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  const NetworkException(super.message, [super.statusCode]);
}

class AuthException extends AppException {
  const AuthException(super.message, [super.statusCode]);
}

class ServerException extends AppException {
  const ServerException(super.message, [super.statusCode]);
}

class ErrorHandler {
  static AppException handle(dynamic error) {
    if (error is DioException) return _handleDio(error);
    if (error is AppException) return error;
    return AppException(error.toString());
  }

  static AppException _handleDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkException(
            'Connection timed out. Check your internet.');

      case DioExceptionType.connectionError:
        return const NetworkException(
            'Cannot reach server. Check URL, backend, or internet connection.');

      case DioExceptionType.badResponse:
        final code = e.response?.statusCode;
        final data = e.response?.data;
        final msg = data is Map
            ? (data['message'] ?? data['error'] ?? 'Server error')
            : 'Server error ($code)';

        if (code == 401) return AuthException(msg.toString(), code);
        if (code == 403) return AuthException('Access denied.', code);
        if (code == 404) return ServerException('Resource not found.', code);
        if (code == 400) return AppException(msg.toString(), code);
        return ServerException(msg.toString(), code);

      case DioExceptionType.cancel:
        return const AppException('Request cancelled.');

      default:
        return AppException(e.message ?? 'Unexpected error.');
    }
  }

  // ✅ Generic guard — works for any return type including void
  static Future<T> guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } catch (e) {
      throw handle(e);
    }
  }
}