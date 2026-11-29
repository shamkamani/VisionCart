import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/product_card.dart';
import '../../../shared/widgets/shimmer_loader.dart';
import '../providers/home_provider.dart';

class FeaturedProducts extends ConsumerWidget {
  const FeaturedProducts({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(filteredProductsProvider);

    return productsAsync.when(
      loading: () => SizedBox(
        height: 300.h,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 4,
          itemBuilder: (_, __) => Padding(
            padding: EdgeInsets.only(right: 14.w),
            child: const ProductCardShimmer(),
          ),
        ),
      ),
      error: (e, _) => _FeaturedError(message: e.toString(), ref: ref),
      data: (products) {
        if (products.isEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(24.w),
              child: Text('No products found',
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.textSecondary)),
            ),
          );
        }
        return SizedBox(
          height: 300.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const ClampingScrollPhysics(),
            itemCount: products.length,
            itemBuilder: (_, i) => Padding(
              padding: EdgeInsets.only(right: 14.w),
              child: ProductCard(product: products[i]),
            ),
          ),
        );
      },
    );
  }
}

class _FeaturedError extends StatelessWidget {
  final String message;
  final WidgetRef ref;
  const _FeaturedError({required this.message, required this.ref});

  @override
  Widget build(BuildContext context) {
    return Container(
      // No fixed height: the box now sizes itself to its content,
      // so it can never overflow.
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Coral error icon in white circle
          Container(
            width: 44.w,
            height: 44.w,
            decoration: BoxDecoration(
              color: AppColors.error.withValues(alpha: 0.08),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
            ),
            child: Icon(Icons.error_outline_rounded,
                size: 24.sp, color: AppColors.error),
          ),
          8.verticalSpace,
          Text('Could not load products', style: AppTextStyles.labelLarge),
          4.verticalSpace,
          Text(
            message,
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textHint),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          6.verticalSpace,
          TextButton.icon(
            onPressed: () => ref.invalidate(filteredProductsProvider),
            icon: Icon(Icons.refresh_rounded,
                size: 16.sp, color: AppColors.primary),
            label: Text('Retry',
                style: AppTextStyles.labelSmall
                    .copyWith(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }
}