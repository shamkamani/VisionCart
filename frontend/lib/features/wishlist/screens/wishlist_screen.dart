import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/helpers.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/widgets/custom_appbar.dart';
import '../../../shared/widgets/shimmer_loader.dart';
import '../providers/wishlist_provider.dart';

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlistAsync = ref.watch(wishlistProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(title: 'My Wishlist', showBack: false),
      body: wishlistAsync.when(
        loading: () => Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            children: List.generate(5, (_) => const ProductCardShimmer()),
          ),
        ),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (items) => items.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Empty state — warm circle with heart
                    Container(
                      width: 90.w,
                      height: 90.w,
                      decoration: const BoxDecoration(
                        color: AppColors.surfaceVariant,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.favorite_border_rounded,
                          size: 40.sp, color: AppColors.textHint),
                    ),
                    20.verticalSpace,
                    Text('Wishlist is empty', style: AppTextStyles.h2),
                    8.verticalSpace,
                    Text('Save items you love',
                        style: AppTextStyles.bodySmall),
                  ],
                ),
              )
            : ListView.builder(
                padding: EdgeInsets.all(16.w),
                itemCount: items.length,
                itemBuilder: (_, i) {
                  final item    = items[i];
                  final product = item.product;
                  if (product == null) return const SizedBox.shrink();

                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => context.push(
                        AppRoutes.productDetail(product.id)),
                    child: Container(
                      margin: EdgeInsets.only(bottom: 12.h),
                      padding: EdgeInsets.all(14.w),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(color: AppColors.border),
                        boxShadow: [
                          BoxShadow(
                              color: AppColors.shadow,
                              blurRadius: 8,
                              offset: const Offset(0, 2))
                        ],
                      ),
                      child: Row(
                        children: [
                          // Product image
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10.r),
                            child: SizedBox(
                              width: 70.w,
                              height: 70.w,
                              child: product.imageBytes != null
                                  ? Image.memory(product.imageBytes!,
                                      fit: BoxFit.cover)
                                  : Container(
                                      color: AppColors.surfaceVariant,
                                      child: Icon(Icons.image_outlined,
                                          color: AppColors.textHint,
                                          size: 28.sp)),
                            ),
                          ),
                          12.horizontalSpace,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(product.title,
                                    style: AppTextStyles.labelLarge,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis),
                                6.verticalSpace,
                                Text(
                                    Helpers.formatPrice(
                                        product.effectivePrice),
                                    style: AppTextStyles.priceSmall),
                              ],
                            ),
                          ),
                          // Remove button — coral circle
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => ref
                                .read(wishlistProvider.notifier)
                                .toggle(product.id),
                            child: Container(
                              width: 36.w,
                              height: 36.w,
                              decoration: BoxDecoration(
                                color: AppColors.error
                                    .withValues(alpha: 0.07),
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: AppColors.error
                                        .withValues(alpha: 0.18)),
                              ),
                              child: Icon(Icons.favorite_rounded,
                                  size: 18.sp, color: AppColors.error),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
