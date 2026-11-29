import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/review_model.dart';
import '../providers/admin_reviews_provider.dart';

class AdminReviewsScreen extends ConsumerWidget {
  const AdminReviewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviewsAsync = ref.watch(adminReviewsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Reviews'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () =>
                ref.read(adminReviewsProvider.notifier).refresh(),
          ),
        ],
      ),
      body: reviewsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline,
                  color: AppColors.error, size: 48),
              const SizedBox(height: 12),
              Text(e.toString(), textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () =>
                    ref.read(adminReviewsProvider.notifier).refresh(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        // ✅ FIX: capture stable context before itemBuilder
        data: (reviews) {
          final stableCtx = context;
          return reviews.isEmpty
              ? const Center(child: Text('No reviews found.'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: reviews.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final r = reviews[i];
                    return _ReviewTile(
                      review: r,
                      onDelete: () async {
                        final ok = await _confirmDelete(stableCtx);
                        if (ok) {
                          ref
                              .read(adminReviewsProvider.notifier)
                              .deleteReview(r.id);
                        }
                      },
                    );
                  },
                );
        },
      ),
    );
  }

  Future<bool> _confirmDelete(BuildContext ctx) async {
    return await showDialog<bool>(
          context: ctx,
          // ✅ FIX: use dialogCtx for Navigator.pop
          builder: (dialogCtx) => AlertDialog(
            title: const Text('Delete Review'),
            content:
                const Text('Delete this review? This cannot be undone.'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(dialogCtx, false),
                  child: const Text('Cancel')),
              TextButton(
                  onPressed: () => Navigator.pop(dialogCtx, true),
                  child: const Text('Delete',
                      style: TextStyle(color: AppColors.error))),
            ],
          ),
        ) ??
        false;
  }
}

class _ReviewTile extends StatelessWidget {
  final ReviewModel review;
  final VoidCallback onDelete;

  const _ReviewTile({required this.review, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: AppColors.cardShadow, blurRadius: 6),
        ],
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: review.product?.imageBytes != null
              ? Image.memory(
                  review.product!.imageBytes!,
                  width: 44,
                  height: 44,
                  fit: BoxFit.cover,
                )
              : Container(
                  width: 44,
                  height: 44,
                  color: AppColors.surface,
                  child: const Icon(Icons.shopping_bag_rounded,
                      size: 20, color: AppColors.textSecondary),
                ),
        ),
        title: Text(
          review.comment,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              review.product?.title ?? 'Unknown product',
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(
                5,
                (s) => Icon(
                  s < review.rating
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  color: AppColors.starColor,
                  size: 13,
                ),
              ),
            ),
            Text(
              'By: ${review.user?.fullName ?? 'Anonymous'}',
              style: const TextStyle(
                  fontSize: 11, color: AppColors.textSecondary),
            ),
          ],
        ),
        isThreeLine: true,
        trailing: IconButton(
          icon: const Icon(Icons.delete_rounded,
              color: AppColors.error, size: 20),
          onPressed: onDelete,
          tooltip: 'Delete',
        ),
      ),
    );
  }
}