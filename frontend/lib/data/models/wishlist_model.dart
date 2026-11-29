import 'product_model.dart';

class WishlistModel {
  final int id;
  final ProductModel? product;
  final DateTime? addedAt;

  const WishlistModel({required this.id, this.product, this.addedAt});

  factory WishlistModel.fromJson(Map<String, dynamic> j) => WishlistModel(
        id: (j['id'] as num).toInt(),
        product: j['product'] != null
            ? ProductModel.fromJson(j['product'] as Map<String, dynamic>)
            : null,
        addedAt: j['addedAt'] != null
            ? DateTime.tryParse(j['addedAt'].toString())
            : null,
      );
}