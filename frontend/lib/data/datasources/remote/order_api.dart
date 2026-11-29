import 'package:dio/dio.dart';
import 'package:visioncart/data/repositories/order_repository.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/network/error_handler.dart';
import '../../../core/constants/api_endpoints.dart';

/// Error carrying the server's message (Dio does not throw on 4xx).
class OrderApiException implements Exception {
  final String message;
  OrderApiException(this.message);
  @override
  String toString() => message;
}

String extractApiMessage(dynamic d) {
  if (d is Map && d['message'] != null) {
    final m = d['message'];
    return m is List ? m.join('\n') : m.toString();
  }
  return 'Something went wrong. Please try again.';
}

class OrderApi {
  final DioClient _dio;
  OrderApi(this._dio);

  static String _byUser(int uid) => '/order/user/$uid';
  static String _tracking(int id) => '/order/$id/tracking';
  static String _cancel(int id) => '/order/$id/cancel';
  static String _status(int id) => '/order/$id/status';

  dynamic _unwrap(Response res) {
    final code = res.statusCode ?? 200;
    if (code >= 400) throw OrderApiException(extractApiMessage(res.data));
    return res.data;
  }

  Future<Map<String, dynamic>> createOrder(CreateOrderDto dto) async {
    try {
      final res = await _dio.post(ApiEndpoints.createOrder, data: dto.toJson());
      return _unwrap(res) as Map<String, dynamic>;
    } on OrderApiException {
      rethrow;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<List<dynamic>> getAllOrders() async {
    try {
      final res = await _dio.get(ApiEndpoints.allOrders);
      return _unwrap(res) as List<dynamic>;
    } on OrderApiException {
      rethrow;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<List<dynamic>> getUserOrders(int userId) async {
    try {
      final res = await _dio.get(_byUser(userId));
      return _unwrap(res) as List<dynamic>;
    } on OrderApiException {
      rethrow;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<Map<String, dynamic>> getOrderById(int id) async {
    try {
      final res = await _dio.get(ApiEndpoints.orderById(id));
      return _unwrap(res) as Map<String, dynamic>;
    } on OrderApiException {
      rethrow;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<Map<String, dynamic>> getTracking(int id) async {
    try {
      final res = await _dio.get(_tracking(id));
      return _unwrap(res) as Map<String, dynamic>;
    } on OrderApiException {
      rethrow;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<Map<String, dynamic>> cancelOrder(int id, int userId) async {
    try {
      final res = await _dio.post(_cancel(id), data: {'userId': userId});
      return _unwrap(res) as Map<String, dynamic>;
    } on OrderApiException {
      rethrow;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<Map<String, dynamic>> updateStatus(int id, String status,
      {String? note}) async {
    try {
      final res = await _dio.patch(_status(id),
          data: {'status': status, if (note != null) 'note': note});
      return _unwrap(res) as Map<String, dynamic>;
    } on OrderApiException {
      rethrow;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<Map<String, dynamic>> updateOrder(
      int id, Map<String, dynamic> data) async {
    try {
      final res = await _dio.patch(ApiEndpoints.updateOrder(id), data: data);
      return _unwrap(res) as Map<String, dynamic>;
    } on OrderApiException {
      rethrow;
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }
}