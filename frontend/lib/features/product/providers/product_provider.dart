import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/product_model.dart';
import '../../../data/models/review_model.dart';
import '../../../providers/repositories/product_repository_provider.dart';
import '../../../providers/repositories/review_repository_provider.dart';

final productDetailProvider =
    FutureProvider.family<ProductModel, int>((ref, id) =>
        ref.watch(productRepositoryProvider).getProductById(id));

final productReviewsProvider =
    FutureProvider.family<List<ReviewModel>, int>((ref, pid) =>
        ref.watch(reviewRepositoryProvider).getReviewsByProduct(pid));