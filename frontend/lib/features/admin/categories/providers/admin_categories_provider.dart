import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/category_model.dart';
import '../../../../providers/repositories/admin_repository_provider.dart';

class AdminCategoriesNotifier extends AsyncNotifier<List<CategoryModel>> {
  @override
  Future<List<CategoryModel>> build() => _fetchAll();

  Future<List<CategoryModel>> _fetchAll() =>
      ref.read(adminRepositoryProvider).getAllCategories();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetchAll);
  }

  Future<void> delete(int id) async {
    final previous = state.asData?.value ?? <CategoryModel>[];
    state = AsyncData(previous.where((x) => x.id != id).toList());
    try {
      await ref.read(adminRepositoryProvider).deleteCategory(id);
    } catch (_) {
      state = AsyncData(previous);
      rethrow;
    }
  }

  Future<void> create(String name) async {
    await ref.read(adminRepositoryProvider).createCategory(name);
    await refresh();
  }

  Future<void> updateCategory(int id, String name) async {
    await ref.read(adminRepositoryProvider).updateCategory(id, name);
    await refresh();
  }
}

final adminCategoriesProvider =
    AsyncNotifierProvider<AdminCategoriesNotifier, List<CategoryModel>>(
        AdminCategoriesNotifier.new);