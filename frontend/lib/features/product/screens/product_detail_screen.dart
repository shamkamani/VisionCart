// ── PRODUCT DETAIL — visual redesign only, all logic 100% preserved ──────────
// Fixes vs previous version:
//   • Removed non-existent ReviewSection import/call — uses ReviewTile directly
//   • Removed non-existent review_section.dart import
//   • Restored _WriteReviewCard, _ReviewFormState, _ReviewFormNotifier, SnackBarExtension
//   • glassBackground → white, glassBorder → border, aiGradient kept (navy)
//   • tertiaryFixed → primary on focused border
//   • All logic, providers, routing, state management identical to original

import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:visioncart/providers/repositories/review_repository_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/helpers.dart';
import '../../../data/models/product_model.dart';
import '../../../providers/app_providers.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../cart/providers/cart_provider.dart';
import '../../wishlist/providers/wishlist_provider.dart';
import '../providers/product_provider.dart';
import '../widgets/product_image_slider.dart';
import '../widgets/review_tile.dart';

// ── Review form state — identical to original ────────────────────────────────

class _ReviewFormState {
  final double rating;
  final bool submitting;
  final String? error;
  const _ReviewFormState({
    this.rating = 0,
    this.submitting = false,
    this.error,
  });
  _ReviewFormState copyWith({
    double? rating,
    bool? submitting,
    String? error,
  }) =>
      _ReviewFormState(
        rating: rating ?? this.rating,
        submitting: submitting ?? this.submitting,
        error: error,
      );
}

class _ReviewFormNotifier extends StateNotifier<_ReviewFormState> {
  _ReviewFormNotifier() : super(const _ReviewFormState());
  void setRating(double v)    => state = state.copyWith(rating: v);
  void setSubmitting(bool v)  => state = state.copyWith(submitting: v);
  void setError(String? v)    => state = state.copyWith(error: v);
  void reset()                => state = const _ReviewFormState();
}

final _reviewFormProvider =
    StateNotifierProvider.autoDispose<_ReviewFormNotifier, _ReviewFormState>(
  (_) => _ReviewFormNotifier(),
);

// ── Screen ────────────────────────────────────────────────────────────────────

class ProductDetailScreen extends ConsumerStatefulWidget {
  final int productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  int _quantity = 1;
  bool _addingToCart = false;
  final _commentCtrl = TextEditingController();

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _addToCart(ProductModel product) async {
    setState(() => _addingToCart = true);
    final ok = await ref
        .read(cartProvider.notifier)
        .addItem(product.id, _quantity);
    setState(() => _addingToCart = false);
    if (mounted) {
      context.showSnackBar(
        ok ? 'Added to cart!' : 'Failed to add to cart',
        isError: !ok,
      );
    }
  }

  Future<void> _submitReview() async {
    final formState = ref.read(_reviewFormProvider);
    final comment   = _commentCtrl.text.trim();

    if (formState.rating == 0) {
      ref.read(_reviewFormProvider.notifier).setError('Please select a rating');
      return;
    }
    if (comment.isEmpty) {
      ref.read(_reviewFormProvider.notifier).setError('Please write a comment');
      return;
    }

    final userId = ref.read(currentUserProvider)?.id;
    if (userId == null) {
      ref.read(_reviewFormProvider.notifier)
          .setError('You must be logged in to leave a review');
      return;
    }

    ref.read(_reviewFormProvider.notifier).setSubmitting(true);
    ref.read(_reviewFormProvider.notifier).setError(null);

    try {
      await ref.read(reviewRepositoryProvider).createReview(
            userId:    userId,
            productId: widget.productId,
            rating:    formState.rating.toInt(),
            comment:   comment,
          );
      ref.invalidate(productReviewsProvider(widget.productId));
      _commentCtrl.clear();
      ref.read(_reviewFormProvider.notifier).reset();
      if (mounted) context.showSnackBar('Review submitted!');
    } catch (e) {
      ref.read(_reviewFormProvider.notifier)
          .setError('Failed to submit review. Please try again.');
    } finally {
      ref.read(_reviewFormProvider.notifier).setSubmitting(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(productDetailProvider(widget.productId));
    final reviewsAsync = ref.watch(productReviewsProvider(widget.productId));
    final wishlistIds  = ref.watch(wishlistProductIdsProvider);
    final formState    = ref.watch(_reviewFormProvider);
    final reviews      = reviewsAsync.asData?.value ?? [];
    final avgRating    = reviews.isNotEmpty
        ? reviews.map((r) => r.rating).reduce((a, b) => a + b) / reviews.length
        : 0.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: productAsync.when(
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (product) {
          final isWished = wishlistIds.contains(product.id);

          return Stack(
            children: [
              CustomScrollView(
                slivers: [

                  // ── SliverAppBar with image ─────────────────────────
                  SliverAppBar(
                    expandedHeight: 320.h,
                    pinned: true,
                    // ✅ white instead of glassBackground
                    backgroundColor: AppColors.white,
                    surfaceTintColor: Colors.transparent,
                    elevation: 0,

                    leading: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () => context.pop(),
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          margin: EdgeInsets.all(8.w),
                          decoration: BoxDecoration(
                            // ✅ white circle with border
                            color: AppColors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.border),
                            boxShadow: [
                              BoxShadow(color: AppColors.shadow, blurRadius: 8),
                            ],
                          ),
                          child: Icon(Icons.arrow_back_ios_new_rounded,
                              size: 18.sp, color: AppColors.textPrimary),
                        ),
                      ),
                    ),

                    actions: [
                      MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: () => ref
                              .read(wishlistProvider.notifier)
                              .toggle(product.id),
                          behavior: HitTestBehavior.opaque,
                          child: Container(
                            margin: EdgeInsets.all(8.w),
                            width: 38.w, height: 38.w,
                            decoration: BoxDecoration(
                              // ✅ white circle with border
                              color: AppColors.white,
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.border),
                              boxShadow: [
                                BoxShadow(color: AppColors.shadow, blurRadius: 8),
                              ],
                            ),
                            child: Icon(
                              isWished
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 18.sp,
                              color: isWished
                                  ? AppColors.discountBadge
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ],

                    flexibleSpace: FlexibleSpaceBar(
                      background: ProductImageSlider(product: product),
                    ),
                  ),

                  // ── Body content ────────────────────────────────────
                  SliverToBoxAdapter(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(24.r)),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(20.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            // Category + stock badges
                            Row(children: [
                              if (product.category != null)
                                Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 12.w, vertical: 5.h),
                                  decoration: BoxDecoration(
                                    // ✅ primarySurface tint instead of glass
                                    color: AppColors.primarySurface,
                                    borderRadius: BorderRadius.circular(20.r),
                                    border: Border.all(
                                        color: AppColors.primaryFixed),
                                  ),
                                  child: Text(product.category!.name,
                                      style: AppTextStyles.labelSmall
                                          .copyWith(color: AppColors.primary)),
                                ),
                              const Spacer(),
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 12.w, vertical: 5.h),
                                decoration: BoxDecoration(
                                  color: product.isInStock
                                      ? AppColors.success.withValues(alpha: 0.1)
                                      : AppColors.error.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(20.r),
                                  border: Border.all(
                                    color: product.isInStock
                                        ? AppColors.success.withValues(alpha: 0.3)
                                        : AppColors.error.withValues(alpha: 0.3),
                                  ),
                                ),
                                child: Text(
                                  product.isInStock
                                      ? 'In Stock (${product.stock})'
                                      : 'Out of Stock',
                                  style: AppTextStyles.labelSmall.copyWith(
                                    color: product.isInStock
                                        ? AppColors.success
                                        : AppColors.error,
                                  ),
                                ),
                              ),
                            ]),

                            14.verticalSpace,
                            Text(product.title, style: AppTextStyles.h1),
                            10.verticalSpace,

                            // Average rating
                            Row(children: [
                              RatingBarIndicator(
                                rating: avgRating.toDouble(),
                                itemBuilder: (_, __) => Icon(
                                    Icons.star_rounded,
                                    color: AppColors.starColor),
                                itemSize: 18.sp,
                              ),
                              8.horizontalSpace,
                              Text(
                                '${avgRating.toStringAsFixed(1)} (${reviews.length} reviews)',
                                style: AppTextStyles.bodySmall,
                              ),
                            ]),

                            16.verticalSpace,

                            // Price + quantity — ✅ white card with border
                            Container(
                              padding: EdgeInsets.all(16.w),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(14.r),
                                border: Border.all(color: AppColors.border),
                                boxShadow: [
                                  BoxShadow(
                                      color: AppColors.shadow,
                                      blurRadius: 8,
                                      offset: const Offset(0, 2)),
                                ],
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    Helpers.formatPrice(product.effectivePrice),
                                    style: AppTextStyles.priceLarge,
                                  ),
                                  if (product.hasDiscount) ...[
                                    10.horizontalSpace,
                                    Text(
                                      Helpers.formatPrice(product.price),
                                      style: AppTextStyles.priceStrikethrough,
                                    ),
                                    8.horizontalSpace,
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 8.w, vertical: 3.h),
                                      decoration: BoxDecoration(
                                        color: AppColors.discountBadge,
                                        borderRadius:
                                            BorderRadius.circular(20.r),
                                      ),
                                      child: Text('${product.discount}% OFF',
                                          style: AppTextStyles.badge),
                                    ),
                                  ],
                                  const Spacer(),
                                  // Quantity stepper — surfaceVariant bg
                                  Container(
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceVariant,
                                      borderRadius:
                                          BorderRadius.circular(12.r),
                                    ),
                                    child: Row(children: [
                                      IconButton(
                                        onPressed: () {
                                          if (_quantity > 1) {
                                            setState(() => _quantity--);
                                          }
                                        },
                                        icon: Icon(Icons.remove_rounded,
                                            size: 18.sp,
                                            color: AppColors.primary),
                                        padding: EdgeInsets.all(6.w),
                                        constraints: const BoxConstraints(),
                                      ),
                                      Text('$_quantity',
                                          style: AppTextStyles.labelLarge
                                              .copyWith(
                                                  color: AppColors.primary)),
                                      IconButton(
                                        onPressed: () =>
                                            setState(() => _quantity++),
                                        icon: Icon(Icons.add_rounded,
                                            size: 18.sp,
                                            color: AppColors.primary),
                                        padding: EdgeInsets.all(6.w),
                                        constraints: const BoxConstraints(),
                                      ),
                                    ]),
                                  ),
                                ],
                              ),
                            ),

                            20.verticalSpace,

                            // AR button — ✅ navy gradient (aiGradient = navy)
                            MouseRegion(
                              cursor: SystemMouseCursors.click,
                              child: GestureDetector(
                                onTap: () => context.push(
                                    AppRoutes.arView, extra: product),
                                behavior: HitTestBehavior.opaque,
                                child: Container(
                                  width: double.infinity,
                                  height: 52.h,
                                  decoration: BoxDecoration(
                                    gradient: AppColors.aiGradient,
                                    borderRadius: BorderRadius.circular(14.r),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primary
                                            .withValues(alpha: 0.18),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.view_in_ar_rounded,
                                          color: AppColors.white, size: 22.sp),
                                      10.horizontalSpace,
                                      Text('Try in AR',
                                          style: AppTextStyles.button
                                              .copyWith(color: AppColors.white)),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            12.verticalSpace,

                            // Add to cart button — ✅ outlined navy
                            MouseRegion(
                              cursor: SystemMouseCursors.click,
                              child: GestureDetector(
                                onTap: _addingToCart
                                    ? null
                                    : () => _addToCart(product),
                                behavior: HitTestBehavior.opaque,
                                child: Container(
                                  width: double.infinity,
                                  height: 52.h,
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(14.r),
                                    border: Border.all(
                                        color: AppColors.primary, width: 1.5),
                                  ),
                                  child: Center(
                                    child: _addingToCart
                                        ? SizedBox(
                                            width: 22.w, height: 22.w,
                                            child: CircularProgressIndicator(
                                                color: AppColors.primary,
                                                strokeWidth: 2),
                                          )
                                        : Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(Icons.shopping_cart_outlined,
                                                  color: AppColors.primary,
                                                  size: 20.sp),
                                              8.horizontalSpace,
                                              Text('Add to Cart',
                                                  style: AppTextStyles.button
                                                      .copyWith(
                                                          color: AppColors
                                                              .primary)),
                                            ],
                                          ),
                                  ),
                                ),
                              ),
                            ),

                            24.verticalSpace,

                            // Description
                            Text('Description', style: AppTextStyles.h3),
                            10.verticalSpace,
                            Text(
                              product.description,
                              style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.textSecondary, height: 1.6),
                            ),

                            24.verticalSpace,

                            // Reviews header
                            Row(children: [
                              Text('Reviews', style: AppTextStyles.h3),
                              const Spacer(),
                              Text('${reviews.length} total',
                                  style: AppTextStyles.bodySmall),
                            ]),

                            16.verticalSpace,

                            // Write a review form
                            _WriteReviewCard(
                              commentCtrl: _commentCtrl,
                              formState:   formState,
                              onRatingChanged: (v) => ref
                                  .read(_reviewFormProvider.notifier)
                                  .setRating(v),
                              onSubmit: _submitReview,
                            ),

                            16.verticalSpace,

                            // Reviews list — uses ReviewTile directly (no ReviewSection)
                            if (reviewsAsync.isLoading)
                              const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(16),
                                  child: CircularProgressIndicator(
                                      color: AppColors.primary),
                                ),
                              )
                            else
                              ...reviews.map((r) => Padding(
                                    padding: EdgeInsets.only(bottom: 12.h),
                                    child: ReviewTile(review: r),
                                  )),

                            40.verticalSpace,
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

// ── Write a review card — ✅ white card, primary focus border ─────────────────

class _WriteReviewCard extends StatelessWidget {
  final TextEditingController commentCtrl;
  final _ReviewFormState formState;
  final ValueChanged<double> onRatingChanged;
  final VoidCallback onSubmit;

  const _WriteReviewCard({
    required this.commentCtrl,
    required this.formState,
    required this.onRatingChanged,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        // ✅ white card instead of glass
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
              color: AppColors.shadow,
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Write a Review', style: AppTextStyles.labelLarge),
          12.verticalSpace,

          RatingBar.builder(
            initialRating: formState.rating,
            minRating: 1,
            itemCount: 5,
            itemSize: 32.sp,
            glow: false,
            itemBuilder: (_, __) =>
                Icon(Icons.star_rounded, color: AppColors.starColor),
            onRatingUpdate: onRatingChanged,
          ),

          12.verticalSpace,

          TextFormField(
            controller: commentCtrl,
            maxLines: 3,
            style: AppTextStyles.bodyMedium,
            cursorColor: AppColors.primary,
            decoration: InputDecoration(
              hintText: 'Share your experience...',
              filled: true,
              // ✅ surfaceVariant fill (consistent with all other inputs)
              fillColor: AppColors.surfaceVariant,
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide.none,
              ),
              // ✅ primary focus border (was tertiaryFixed — undefined)
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide:
                    const BorderSide(color: AppColors.primary, width: 1.5),
              ),
            ),
          ),

          if (formState.error != null) ...[
            8.verticalSpace,
            Text(formState.error!,
                style: AppTextStyles.bodySmall
                    .copyWith(color: AppColors.error)),
          ],

          14.verticalSpace,

          SizedBox(
            width: double.infinity,
            child: CustomButton(
              text: 'Submit Review',
              loading: formState.submitting,
              icon: Icons.rate_review_outlined,
              onTap: formState.submitting ? null : onSubmit,
            ),
          ),
        ],
      ),
    );
  }
}

// ── SnackBar extension — identical to original ────────────────────────────────

extension SnackBarExtension on BuildContext {
  void showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}