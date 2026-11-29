import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/remote/product_api.dart';
import '../../data/repositories/product_repository.dart';
import '../core/dio_provider.dart';

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository(ProductApi(ref.watch(dioClientProvider)));
});