import '../datasources/remote/product_api.dart';
import '../models/product_model.dart';

class ProductRepository {
  final ProductApi _api;
  ProductRepository(this._api);

  Future<List<ProductModel>> getAllProducts() async {
    final list = await _api.getAllProducts();
    return list
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ProductModel> getProductById(int id) async {
    final data = await _api.getProductById(id);
    return ProductModel.fromJson(data);
  }

  Future<List<ProductModel>> getProductsByCategory(int categoryId) async {
    final list = await _api.getProductsByCategory(categoryId);
    return list
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<ProductModel>> searchProducts(
      String query, int page, int limit) async {
    final list = await _api.searchProducts(query, page, limit);
    return list
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}