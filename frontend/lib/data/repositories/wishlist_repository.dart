import '../datasources/remote/wishlist_api.dart';
import '../models/wishlist_model.dart';

class WishlistRepository {
  final WishlistApi _api;
  WishlistRepository(this._api);

  Future<void> add(int productId) => _api.addToWishlist(productId);

  Future<List<WishlistModel>> getMyWishlist() async {
    final list = await _api.getMyWishlist();
    return list.map((e) => WishlistModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> remove(int productId) => _api.removeFromWishlist(productId);
  Future<bool> isWishlisted(int productId) => _api.checkWishlisted(productId);
}