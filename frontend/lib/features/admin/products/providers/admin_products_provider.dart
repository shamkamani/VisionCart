import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/product_model.dart';
import '../../../../providers/repositories/admin_repository_provider.dart';
import '../../../../providers/repositories/product_repository_provider.dart';

final adminProductListProvider =
    FutureProvider.autoDispose<List<ProductModel>>((ref) async {
  return ref.read(productRepositoryProvider).getAllProducts();
});

class AdminProductsNotifier extends AsyncNotifier<List<ProductModel>> {
  @override
  Future<List<ProductModel>> build() =>
      ref.read(productRepositoryProvider).getAllProducts();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
        () => ref.read(productRepositoryProvider).getAllProducts());
  }

  Future<void> createProduct(Map<String, dynamic> data) async {
    final newProduct =
        await ref.read(adminRepositoryProvider).createProduct(data);
    state = AsyncData([...state.asData?.value ?? <ProductModel>[], newProduct]);
  }

  Future<void> updateProduct(int id, Map<String, dynamic> data) async {
    final updated =
        await ref.read(adminRepositoryProvider).updateProduct(id, data);
    state = AsyncData(
      (state.asData?.value ?? <ProductModel>[])
          .map((p) => p.id == id ? updated : p)
          .toList(),
    );
  }

  Future<void> deleteProduct(int id) async {
    await ref.read(adminRepositoryProvider).deleteProduct(id);
    state = AsyncData(
        (state.asData?.value ?? <ProductModel>[])
            .where((p) => p.id != id)
            .toList());
  }

  Future<void> toggleVisibility(int id, bool isActive) async {
    final updated = await ref
        .read(adminRepositoryProvider)
        .toggleProductVisibility(id, isActive);
    state = AsyncData(
      (state.asData?.value ?? <ProductModel>[])
          .map((p) => p.id == id ? updated : p)
          .toList(),
    );
  }
}

final adminProductsProvider =
    AsyncNotifierProvider<AdminProductsNotifier, List<ProductModel>>(
        AdminProductsNotifier.new);