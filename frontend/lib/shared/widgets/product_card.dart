import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/helpers.dart';
import '../../data/models/product_model.dart';
import '../../features/wishlist/providers/wishlist_provider.dart';
import '../../routes/app_routes.dart';

class ProductCard extends ConsumerWidget {
  final ProductModel product;
  final double? width;
  const ProductCard({super.key, required this.product, this.width});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishedIds = ref.watch(wishlistProductIdsProvider);
    final isWished  = wishedIds.contains(product.id);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => context.push(AppRoutes.productDetail(product.id)),
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: width ?? 160.w,
          decoration: BoxDecoration(
            // Clean white card — not glass, not tinted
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(14.r)),
                    child: SizedBox(
                      height: 126.h,
                      width: double.infinity,
                      child: product.imageBytes != null
                          ? Image.memory(product.imageBytes!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => _placeholder())
                          : _placeholder(),
                    ),
                  ),
                  // Discount badge — coral red pill
                  if (product.hasDiscount)
                    Positioned(
                      top: 8.h, left: 8.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 7.w, vertical: 3.h),
                        decoration: BoxDecoration(
                            color: AppColors.discountBadge,
                            borderRadius: BorderRadius.circular(6.r)),
                        child: Text('${product.discount}% OFF',
                            style: AppTextStyles.badge),
                      ),
                    ),
                  // AR badge — navy
                  if (product.hasAr)
                    Positioned(
                      top: 8.h, right: 36.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 6.w, vertical: 3.h),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.view_in_ar_rounded,
                                  size: 10.sp, color: AppColors.white),
                              3.horizontalSpace,
                              Text('AR',
                                  style: AppTextStyles.badge
                                      .copyWith(fontSize: 9.sp)),
                            ]),
                      ),
                    ),
                  // Wishlist heart — white circle with soft shadow
                  Positioned(
                    top: 6.h, right: 6.w,
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () => ref
                            .read(wishlistProvider.notifier)
                            .toggle(product.id),
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          width: 30.w, height: 30.w,
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                  color: AppColors.shadow,
                                  blurRadius: 6)
                            ],
                          ),
                          child: Icon(
                            isWished
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 15.sp,
                            color: isWished
                                ? AppColors.discountBadge
                                : AppColors.textHint,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsets.all(10.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Category label above title — subtle uppercase
                    if (product.category != null) ...[
                      Text(product.category!.name.toUpperCase(),
                          style: AppTextStyles.labelSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      3.verticalSpace,
                    ],
                    Text(product.title,
                        style: AppTextStyles.labelLarge,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                    8.verticalSpace,
                    Row(children: [
                      Flexible(
                        child: Text(
                            Helpers.formatPrice(product.effectivePrice),
                            style: AppTextStyles.priceSmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ),
                      if (product.hasDiscount) ...[
                        6.horizontalSpace,
                        Flexible(
                          child: Text(Helpers.formatPrice(product.price),
                              style: AppTextStyles.priceStrikethrough,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                        ),
                      ],
                    ]),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeholder() => Container(
        color: AppColors.surfaceVariant,
        child: Center(
            child: Icon(Icons.image_outlined,
                size: 36.sp, color: AppColors.textHint)),
      );
}
