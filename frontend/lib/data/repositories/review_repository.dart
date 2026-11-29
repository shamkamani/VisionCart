import '../datasources/remote/review_api.dart';
import '../models/review_model.dart';

class ReviewRepository {
  final ReviewApi _api;
  ReviewRepository(this._api);

  Future<ReviewModel> createReview({
    required int userId,
    required int productId,
    required String comment,
    required int rating,
  }) async {
    final data = await _api.createReview(
      userId: userId,
      productId: productId,
      comment: comment,
      rating: rating,
    );
    return ReviewModel.fromJson(data);
  }

  Future<List<ReviewModel>> getReviewsByProduct(int productId) async {
    final list = await _api.getReviewsByProduct(productId);
    return list.map((e) => ReviewModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<ReviewModel>> getReviewsByUser(int userId) async {
    final list = await _api.getReviewsByUser(userId);
    return list.map((e) => ReviewModel.fromJson(e as Map<String, dynamic>)).toList();
  }
}