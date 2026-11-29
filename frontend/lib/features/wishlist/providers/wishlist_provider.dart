import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../data/models/wishlist_model.dart';
import '../../../data/repositories/wishlist_repository.dart';
import '../../../providers/repositories/wishlist_repository_provider.dart';

class WishlistNotifier
    extends StateNotifier<AsyncValue<List<WishlistModel>>> {
  final WishlistRepository _repo;

  WishlistNotifier(this._repo) : super(const AsyncValue.loading()) {
    load();
  }

  Future<void> load() async {
    state = const AsyncValue.loading();
    try {
      state = AsyncValue.data(await _repo.getMyWishlist());
    } catch (e, s) {
      state = AsyncValue.error(e, s);
    }
  }

  Future<void> toggle(int productId) async {
    try {
      final currentList = state.asData?.value ?? [];
      final ids = currentList
          .map((e) => e.product?.id)
          .whereType<int>()
          .toSet();

      if (ids.contains(productId)) {
        await _repo.remove(productId);
      } else {
        await _repo.add(productId);
      }
      await load();
    } catch (_) {}
  }
}

final wishlistProvider = StateNotifierProvider<WishlistNotifier,
    AsyncValue<List<WishlistModel>>>(
  (ref) => WishlistNotifier(ref.watch(wishlistRepositoryProvider)),
);

final wishlistProductIdsProvider = Provider<Set<int>>((ref) {
  final asyncVal = ref.watch(wishlistProvider);
  final list = asyncVal.asData?.value ?? [];
  return list.map((e) => e.product?.id ?? -1).toSet();
});