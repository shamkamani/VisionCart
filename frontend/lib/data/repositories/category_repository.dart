import '../datasources/remote/category_api.dart';
import '../models/category_model.dart';

class CategoryRepository {
  final CategoryApi _api;
  CategoryRepository(this._api);

  Future<List<CategoryModel>> getAllCategories() async {
    final list = await _api.getAllCategories();
    return list
        .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<CategoryModel> getCategoryById(int id) async {
    final data = await _api.getCategoryById(id);
    return CategoryModel.fromJson(data);
  }
}