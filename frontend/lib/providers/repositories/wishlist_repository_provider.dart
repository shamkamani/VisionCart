import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/remote/wishlist_api.dart';
import '../../data/repositories/wishlist_repository.dart';
import '../core/dio_provider.dart';

final wishlistRepositoryProvider = Provider<WishlistRepository>((ref) {
  return WishlistRepository(WishlistApi(ref.watch(dioClientProvider)));
});