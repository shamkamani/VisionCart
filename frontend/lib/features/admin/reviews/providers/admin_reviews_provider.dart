import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/review_model.dart';
import '../../../../providers/repositories/admin_repository_provider.dart';

class AdminReviewsNotifier extends AsyncNotifier<List<ReviewModel>> {
  @override
  Future<List<ReviewModel>> build() =>
      ref.read(adminRepositoryProvider).getAllReviews();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
        () => ref.read(adminRepositoryProvider).getAllReviews());
  }

  Future<void> deleteReview(int id) async {
    await ref.read(adminRepositoryProvider).deleteReview(id);
    state = AsyncData(
        (state.asData?.value ?? <ReviewModel>[])
            .where((r) => r.id != id)
            .toList());
  }
}

// ✅ No extension block

final adminReviewsProvider =
    AsyncNotifierProvider<AdminReviewsNotifier, List<ReviewModel>>(
        AdminReviewsNotifier.new);