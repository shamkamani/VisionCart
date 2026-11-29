import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../data/models/cart_model.dart';
import '../../../data/repositories/cart_repository.dart';
import '../../../providers/repositories/cart_repository_provider.dart';
import '../../../providers/app_providers.dart';

class CartNotifier extends StateNotifier<AsyncValue<List<CartModel>>> {
  final CartRepository _repo;
  final Ref _ref;

  CartNotifier(this._repo, this._ref)
      : super(const AsyncValue.loading()) {
    loadCart();
  }

  Future<void> loadCart() async {
    final uid = _ref.read(currentUserIdProvider);

    if (uid == null) { state = const AsyncValue.data([]); return; }
    try {
      state = AsyncValue.data(await _repo.getCartByUser(uid));
    } catch (e, s) {
      state = AsyncValue.error(e, s);
    }
  }

  Future<bool> addItem(int productId, int qty) async {
    final uid = _ref.read(currentUserIdProvider);
    debugPrint('addItem: uid=$uid productId=$productId qty=$qty');
    if (uid == null) return false;
    try {
      await _repo.addToCart(uid, productId, qty);
      await loadCart();
      return true;
    } catch (e, s) {
      debugPrint('addItem error: $e\n$s');
      return false;
    }
  }

  Future<void> increase(int id) async { await _repo.increaseQuantity(id); await loadCart(); }
  Future<void> decrease(int id) async { await _repo.decreaseQuantity(id); await loadCart(); }
  Future<void> remove(int id)   async { await _repo.removeItem(id);       await loadCart(); }

  Future<void> clear() async {
    final uid = _ref.read(currentUserIdProvider);
    if (uid == null) return;
    await _repo.clearCart(uid);
    state = const AsyncValue.data([]);
  }
}

final cartProvider =
    StateNotifierProvider<CartNotifier, AsyncValue<List<CartModel>>>(
        (ref) {
      ref.watch(currentUserIdProvider);
      return CartNotifier(ref.watch(cartRepositoryProvider), ref);
    });

final cartItemCountProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).whenData((v) => v).value?.length ?? 0;
});

final cartTotalProvider = Provider<double>((ref) {
  final items = ref.watch(cartProvider).whenData((v) => v).value ?? [];
  return items.fold(0.0, (sum, i) => sum + i.totalOrderPrice);
});