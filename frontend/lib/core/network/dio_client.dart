import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:visioncart/core/services/secure_storage_service.dart';
import '../config/env.dart';

class DioClient {
  late final Dio _dio;
  final _logger = Logger();
  final SecureStorageService _storage;

  DioClient(this._storage, {String? token}) {
    _dio = Dio(BaseOptions(
      baseUrl: Env.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      validateStatus: (s) => s != null && s < 500,
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
  final storedToken = await _storage.getToken();
  if (storedToken != null) {
    options.headers['Authorization'] = 'Bearer $storedToken';
  }
  handler.next(options);
},

      onResponse: (response, handler) {
        _logger.i('← ${response.statusCode} ${response.requestOptions.path}');
        handler.next(response);
      },
      onError: (err, handler) {
  _logger.e('✗ ${err.type} | ${err.requestOptions.uri} | ${err.error}');
  handler.next(err);
},
    ));
  }

  Dio get dio => _dio;

  void setToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  void clearToken() {
    _dio.options.headers.remove('Authorization');
  }

  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _dio.get(
      path,
      queryParameters: queryParameters,
      options: options,
    );
  }

  Future<Response> post(String path, {dynamic data, Options? options}) =>
      _dio.post(path, data: data, options: options);

  Future<Response> patch(String path, {dynamic data}) =>
      _dio.patch(path, data: data);

  Future<Response> delete(String path, {dynamic data}) =>
      _dio.delete(path, data: data);
}