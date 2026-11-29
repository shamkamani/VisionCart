import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/remote/cart_api.dart';
import '../../data/repositories/cart_repository.dart';
import '../core/dio_provider.dart';

final cartRepositoryProvider = Provider<CartRepository>((ref) {
  return CartRepository(CartApi(ref.watch(dioClientProvider)));
});