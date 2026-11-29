import 'package:dio/dio.dart';
import 'package:visioncart/core/network/dio_client.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../models/admin_stats_model.dart';
import '../../models/user_model.dart';
import '../../models/product_model.dart';
import '../../models/order_model.dart';
import '../../models/category_model.dart';
import '../../models/review_model.dart';
import 'order_api.dart' show extractApiMessage;

Map<String, dynamic> _unwrapMap(dynamic data) {
  if (data is Map<String, dynamic>) {
    if (data.containsKey('object') && data['object'] is Map) return data['object'] as Map<String, dynamic>;
    if (data.containsKey('data') && data['data'] is Map) return data['data'] as Map<String, dynamic>;
    return data;
  }
  throw FormatException('Expected a JSON object, got: ${data.runtimeType}');
}

List<dynamic> _unwrapList(dynamic data) {
  if (data is List) return data;
  if (data is Map<String, dynamic>) {
    if (data.containsKey('object') && data['object'] is List) return data['object'] as List;
    if (data.containsKey('data') && data['data'] is List) return data['data'] as List;
  }
  throw FormatException('Expected a JSON array, got: ${data.runtimeType}');
}

/// Dio does not throw on 4xx (validateStatus < 500), so check explicitly.
void _ensureOk(Response res) {
  final code = res.statusCode ?? 200;
  if (code >= 400) {
    throw Exception(code == 401 || code == 403
        ? 'Session expired. Please log in again.'
        : extractApiMessage(res.data));
  }
}

class AdminApi {
  final DioClient _dio;
  const AdminApi(this._dio);

  // ── Dashboard ──────────────────────────────────────────────────────────────
  Future<AdminStatsModel> getStats() async {
    final res = await _dio.get(ApiEndpoints.adminStats);
    return AdminStatsModel.fromJson(_unwrapMap(res.data));
  }

  // ── Users ──────────────────────────────────────────────────────────────────
  Future<List<UserModel>> getAllUsers({int page = 1, int limit = 20}) async {
    final res = await _dio.get(ApiEndpoints.adminAllUsers,
        queryParameters: {'page': page, 'limit': limit});
    return _unwrapList(res.data)
        .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<UserModel> updateUserStatus(int userId, String status) async {
    final res = await _dio.patch(ApiEndpoints.adminUpdateUser(userId),
        data: {'status': status});
    return UserModel.fromJson(_unwrapMap(res.data));
  }

  Future<void> deleteUser(int userId) async {
    await _dio.delete(ApiEndpoints.adminDeleteUser(userId));
  }

  // ── Products ───────────────────────────────────────────────────────────────

  /// Create — POST multipart/form-data
  /// Backend: FileFieldsInterceptor([{ name:'image' }, { name:'model' }])
  Future<ProductModel> createProduct(Map<String, dynamic> data) async {
    final formData = FormData.fromMap({
      'title':       data['title'],
      'description': data['description'],
      'price':       data['price'].toString(),
      'stock':       data['stock'].toString(),
      'discount':    data['discount'].toString(),
      'isActive':    data['isActive'].toString(),
      if (data['categoryId'] != null)
        'categoryId': data['categoryId'].toString(),
      if (data['imageBytes'] != null && data['imageFileName'] != null)
        'image': MultipartFile.fromBytes(
          data['imageBytes'] as List<int>,
          filename: data['imageFileName'] as String,
        ),
      if (data['modelBytes'] != null && data['modelFileName'] != null)
        'model': MultipartFile.fromBytes(
          data['modelBytes'] as List<int>,
          filename: data['modelFileName'] as String,
        ),
    });

    final res = await _dio.post(
      ApiEndpoints.adminCreateProduct,
      data: formData,
    );
    return ProductModel.fromJson(_unwrapMap(res.data));
  }

  /// Update — PATCH multipart/form-data
  /// Backend: FileFieldsInterceptor([{ name:'image' }, { name:'model' }])
  Future<ProductModel> updateProduct(int id, Map<String, dynamic> data) async {
    final formData = FormData.fromMap({
      if (data['title'] != null)       'title':       data['title'],
      if (data['description'] != null) 'description': data['description'],
      if (data['price'] != null)       'price':       data['price'].toString(),
      if (data['stock'] != null)       'stock':       data['stock'].toString(),
      if (data['discount'] != null)    'discount':    data['discount'].toString(),
      if (data['isActive'] != null)    'isActive':    data['isActive'].toString(),
      if (data['categoryId'] != null)  'categoryId':  data['categoryId'].toString(),
      if (data['imageBytes'] != null && data['imageFileName'] != null)
        'image': MultipartFile.fromBytes(
          data['imageBytes'] as List<int>,
          filename: data['imageFileName'] as String,
        ),
      if (data['modelBytes'] != null && data['modelFileName'] != null)
        'model': MultipartFile.fromBytes(
          data['modelBytes'] as List<int>,
          filename: data['modelFileName'] as String,
        ),
    });

    final res = await _dio.patch(
      ApiEndpoints.adminUpdateProduct(id),
      data: formData,
    );
    return ProductModel.fromJson(_unwrapMap(res.data));
  }

  Future<void> deleteProduct(int id) async {
    await _dio.delete(ApiEndpoints.adminDeleteProduct(id));
  }

  Future<ProductModel> toggleProductVisibility(int id, bool isActive) async {
    final res = await _dio.patch(ApiEndpoints.adminUpdateProduct(id),
        data: {'isActive': isActive});
    return ProductModel.fromJson(_unwrapMap(res.data));
  }

  // ── Categories ─────────────────────────────────────────────────────────────
  Future<List<CategoryModel>> getAllCategories() async {
    final res = await _dio.get(ApiEndpoints.allCategories);
    return _unwrapList(res.data)
        .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<CategoryModel> createCategory(String name, {dynamic imageData}) async {
    final res = await _dio.post(ApiEndpoints.adminCreateCategory,
        data: {'name': name, if (imageData != null) 'image': imageData});
    return CategoryModel.fromJson(_unwrapMap(res.data));
  }

  Future<CategoryModel> updateCategory(int id, String name) async {
    final res = await _dio.patch(ApiEndpoints.adminUpdateCategory(id),
        data: {'name': name});
    try {
      final map = _unwrapMap(res.data);
      if (map['id'] != null) return CategoryModel.fromJson(map);
    } catch (_) {}
    return CategoryModel(id: id, name: name);
  }

  Future<void> deleteCategory(int id) async {
    await _dio.delete(ApiEndpoints.adminDeleteCategory(id));
  }

  // ── Orders ─────────────────────────────────────────────────────────────────
  Future<List<OrderModel>> getAllOrders(
      {int page = 1, int limit = 20, String? status}) async {
    final res = await _dio.get(ApiEndpoints.adminAllOrders, queryParameters: {
      'page': page,
      'limit': limit,
      if (status != null) 'status': status,
    });
    _ensureOk(res);
    return _unwrapList(res.data)
        .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<OrderModel> getOrderById(int orderId) async {
    final res = await _dio.get(ApiEndpoints.orderById(orderId));
    _ensureOk(res);
    return OrderModel.fromJson(_unwrapMap(res.data));
  }

  /// The server validates the status, writes history, restocks and refunds
  /// on cancel. The PATCH response shape is not relied on: after a successful
  /// change the order is reloaded.
  Future<OrderModel> updateOrderStatus(int orderId, String status) async {
    final res = await _dio.patch(ApiEndpoints.adminUpdateOrder(orderId),
        data: {'status': status});
    _ensureOk(res);
    return getOrderById(orderId);
  }

  // ── Reviews ────────────────────────────────────────────────────────────────
  Future<List<ReviewModel>> getAllReviews({int page = 1, int limit = 20}) async {
    final res = await _dio.get(ApiEndpoints.adminAllReviews,
        queryParameters: {'page': page, 'limit': limit});
    return _unwrapList(res.data)
        .map((e) => ReviewModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> deleteReview(int reviewId) async {
    await _dio.delete(ApiEndpoints.adminDeleteReview(reviewId));
  }
}