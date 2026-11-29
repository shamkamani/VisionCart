import '../datasources/remote/admin_api.dart';
import '../models/admin_stats_model.dart';
import '../models/user_model.dart';
import '../models/product_model.dart';
import '../models/order_model.dart';
import '../models/category_model.dart';
import '../models/review_model.dart';
import '../../core/network/error_handler.dart';

class AdminRepository {
  final AdminApi _api;
  const AdminRepository(this._api);

  // ── Dashboard ─────────────────────────────────────────────────────────────
  Future<AdminStatsModel> getStats() =>
      ErrorHandler.guard<AdminStatsModel>(() => _api.getStats());

  // ── Users ─────────────────────────────────────────────────────────────────
  Future<List<UserModel>> getAllUsers({int page = 1, int limit = 20}) =>
      ErrorHandler.guard<List<UserModel>>(
          () => _api.getAllUsers(page: page, limit: limit));

  Future<UserModel> updateUserStatus(int userId, String status) =>
      ErrorHandler.guard<UserModel>(
          () => _api.updateUserStatus(userId, status));

  Future<void> deleteUser(int userId) =>
      ErrorHandler.guard<void>(() => _api.deleteUser(userId));

  // ── Products ──────────────────────────────────────────────────────────────
  Future<ProductModel> createProduct(Map<String, dynamic> data) =>
      ErrorHandler.guard<ProductModel>(() => _api.createProduct(data));

  Future<ProductModel> updateProduct(int id, Map<String, dynamic> data) =>
      ErrorHandler.guard<ProductModel>(() => _api.updateProduct(id, data));

  Future<void> deleteProduct(int id) =>
      ErrorHandler.guard<void>(() => _api.deleteProduct(id));

  Future<ProductModel> toggleProductVisibility(int id, bool isActive) =>
      ErrorHandler.guard<ProductModel>(
          () => _api.toggleProductVisibility(id, isActive));

  // ── Categories ────────────────────────────────────────────────────────────

  // ✅ FIX: getAllCategories now goes through AdminApi (authenticated DioClient)
  // instead of CategoryApi (unauthenticated). The public GET /categories
  // endpoint was returning 401 after admin login, crashing the List cast
  // in CategoryApi and causing the null/num DDC TypeError on refresh().
  Future<List<CategoryModel>> getAllCategories() =>
      ErrorHandler.guard<List<CategoryModel>>(() => _api.getAllCategories());

  Future<CategoryModel> createCategory(String name, {dynamic imageData}) =>
      ErrorHandler.guard<CategoryModel>(
          () => _api.createCategory(name, imageData: imageData));

  Future<CategoryModel> updateCategory(int id, String name) =>
      ErrorHandler.guard<CategoryModel>(() => _api.updateCategory(id, name));

  Future<void> deleteCategory(int id) =>
      ErrorHandler.guard<void>(() => _api.deleteCategory(id));

  // ── Orders ────────────────────────────────────────────────────────────────
  Future<List<OrderModel>> getAllOrders({
    int page = 1,
    int limit = 20,
    String? status,
  }) =>
      ErrorHandler.guard<List<OrderModel>>(
          () => _api.getAllOrders(page: page, limit: limit, status: status));

  Future<OrderModel> getOrderById(int orderId) =>
      ErrorHandler.guard<OrderModel>(() => _api.getOrderById(orderId));

  Future<OrderModel> updateOrderStatus(int orderId, String status) =>
      ErrorHandler.guard<OrderModel>(
          () => _api.updateOrderStatus(orderId, status));

  // ── Reviews ───────────────────────────────────────────────────────────────
  Future<List<ReviewModel>> getAllReviews({int page = 1, int limit = 20}) =>
      ErrorHandler.guard<List<ReviewModel>>(
          () => _api.getAllReviews(page: page, limit: limit));

  Future<void> deleteReview(int reviewId) =>
      ErrorHandler.guard<void>(() => _api.deleteReview(reviewId));
}