import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/product_model.dart';
import '../../../data/models/category_model.dart';
import '../../../providers/repositories/product_repository_provider.dart';
import '../../../providers/repositories/category_repository_provider.dart';

final categoriesProvider = FutureProvider<List<CategoryModel>>(
    (ref) => ref.read(categoryRepositoryProvider).getAllCategories());

final allProductsProvider = FutureProvider<List<ProductModel>>(
    (ref) => ref.read(productRepositoryProvider).getAllProducts());

// FIX: Replaced StateProvider<int?> with NotifierProvider
class SelectedCategoryNotifier extends Notifier<int?> {
  @override
  int? build() => null;

  void select(int? id) => state = id;
  void clear() => state = null;
}

final selectedCategoryIdProvider =
    NotifierProvider<SelectedCategoryNotifier, int?>(
        SelectedCategoryNotifier.new);

final filteredProductsProvider = FutureProvider<List<ProductModel>>((ref) {
  final catId = ref.watch(selectedCategoryIdProvider);
  final repo  = ref.read(productRepositoryProvider);
  if (catId == null) return repo.getAllProducts();
  return repo.getProductsByCategory(catId);
});