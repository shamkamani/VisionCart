import 'user_model.dart';
import 'product_model.dart';

class ReviewModel {
  final int id, rating;
  final String comment;
  final DateTime? createdAt;
  final UserModel? user;
  final ProductModel? product;

  const ReviewModel({
    required this.id,
    required this.rating,
    required this.comment,
    this.createdAt,
    this.user,
    this.product,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> j) => ReviewModel(
        id: (j['id'] as num).toInt(),
        rating:    (j['rating'] as num?)?.toInt() ?? 0,
        comment:   j['comment'] as String? ?? '',
        createdAt: j['createdAt'] != null ? DateTime.tryParse(j['createdAt'].toString()) : null,
        user:      j['user'] != null ? UserModel.fromJson(j['user'] as Map<String, dynamic>) : null,
        product:   j['product'] != null ? ProductModel.fromJson(j['product'] as Map<String, dynamic>) : null,
      );
}