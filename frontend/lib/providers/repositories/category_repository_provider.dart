import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/remote/category_api.dart';
import '../../data/repositories/category_repository.dart';
import '../core/dio_provider.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository(CategoryApi(ref.watch(dioClientProvider)));
});