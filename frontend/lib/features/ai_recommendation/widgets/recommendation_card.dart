import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/helpers.dart';
import '../../../data/models/product_model.dart';
import '../../../routes/app_routes.dart';

class RecommendationCard extends StatelessWidget {
  final ProductModel product;
  final int rank;

  const RecommendationCard({
    super.key,
    required this.product,
    required this.rank,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.push(AppRoutes.productDetail(product.id)),
      child: Container(
        width: 160.w,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(16.r)),
                  child: SizedBox(
                    height: 130.h,
                    width: double.infinity,
                    child: product.imageBytes != null
                        ? Image.memory(product.imageBytes!,
                            fit: BoxFit.cover)
                        : Container(
                            color: AppColors.primarySurface,
                            child: Icon(Icons.image_outlined,
                                size: 32.sp,
                                color: AppColors.primary),
                          ),
                  ),
                ),
                // AI rank badge
                Positioned(
                  top: 8.h, left: 8.w,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: 8.w, vertical: 3.h),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.auto_awesome_rounded,
                            size: 10.sp, color: AppColors.white),
                        3.horizontalSpace,
                        Text('AI Pick',
                            style: AppTextStyles.badge
                                .copyWith(fontSize: 9.sp)),
                      ],
                    ),
                  ),
                ),
                if (product.hasDiscount)
                  Positioned(
                    top: 8.h, right: 8.w,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 6.w, vertical: 3.h),
                      decoration: BoxDecoration(
                        color: AppColors.discountBadge,
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Text('${product.discount}% OFF',
                          style: AppTextStyles.badge),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: EdgeInsets.all(10.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    style: AppTextStyles.labelLarge,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  4.verticalSpace,
                  if (product.category != null)
                    Text(
                      product.category!.name,
                      style: AppTextStyles.labelSmall,
                      // FIX: this had no maxLines/overflow set, so a longer
                      // category name (e.g. "Bathroom Accessories") could
                      // wrap to a second line and push the card past the
                      // fixed height its parent list/grid allots it. That,
                      // combined with a 2-line title, is what produced the
                      // "BOTTOM OVERFLOWED BY n PIXELS" warnings. Capping
                      // it at one line makes card height predictable again.
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  8.verticalSpace,
                  Text(
                    Helpers.formatPrice(product.effectivePrice),
                    style: AppTextStyles.priceSmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}