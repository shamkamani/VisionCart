import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/repositories/category_repository_provider.dart';
import '../../../data/models/category_model.dart';

final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) async {
  final repo = ref.read(categoryRepositoryProvider);
  return repo.getAllCategories();
});