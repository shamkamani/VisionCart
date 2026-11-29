// ── CATEGORY PRODUCTS — visual redesign only, all logic preserved ────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/helpers.dart';
import '../../../data/models/product_model.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/widgets/shimmer_loader.dart';
import '../../home/providers/home_provider.dart';

class CategoryProductsScreen extends ConsumerWidget {
  final int categoryId;
  final String categoryName;
  const CategoryProductsScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(allProductsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(categoryName, style: AppTextStyles.h2),
        centerTitle: true,
        foregroundColor: AppColors.textPrimary,
        leading: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => context.pop(),
            child: Container(
              margin: EdgeInsets.all(10.w),
              decoration: BoxDecoration(color: AppColors.surfaceVariant, shape: BoxShape.circle),
              child: Icon(Icons.arrow_back_ios_new_rounded, size: 16.sp, color: AppColors.textPrimary),
            ),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: productsAsync.when(
        loading: () => _ProductsLoading(),
        error: (e, _) => _ProductsError(message: e.toString()),
        data: (allProducts) {
          final filtered = allProducts.where((p) => p.category?.id == categoryId).toList();
          if (filtered.isEmpty) return _EmptyProducts(categoryName: categoryName);
          return GridView.builder(
            padding: EdgeInsets.all(16.w),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12.w,
              mainAxisSpacing: 12.h,
              childAspectRatio: 0.72, // ✅ slightly taller cards
            ),
            itemCount: filtered.length,
            itemBuilder: (_, i) => _ProductCard(product: filtered[i]),
          );
        },
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final ProductModel product;
  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => context.push(AppRoutes.productDetail(product.id)),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: AppColors.border),
            boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: const Offset(0, 2))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(14.r)),
                    child: SizedBox(
                      height: 130.h, // ✅ reduced from 160.h
                      width: double.infinity,
                      child: product.imageBytes != null
                          ? Image.memory(product.imageBytes!, fit: BoxFit.cover)
                          : Container(
                              color: AppColors.surfaceVariant,
                              child: Icon(Icons.image_outlined, size: 32.sp, color: AppColors.textHint),
                            ),
                    ),
                  ),
                  if (product.hasDiscount)
                    Positioned(
                      top: 8.h, left: 8.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
                        decoration: BoxDecoration(color: AppColors.discountBadge, borderRadius: BorderRadius.circular(6.r)),
                        child: Text('${product.discount}% OFF', style: AppTextStyles.badge),
                      ),
                    ),
                ],
              ),
              Padding(
                padding: EdgeInsets.all(8.w), // ✅ reduced from 10.w
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.title, style: AppTextStyles.labelLarge, maxLines: 2, overflow: TextOverflow.ellipsis),
                    3.verticalSpace,
                    if (product.category != null)
                      Text(product.category!.name, style: AppTextStyles.labelSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                    6.verticalSpace,
                    Text(Helpers.formatPrice(product.effectivePrice), style: AppTextStyles.priceSmall),
                    if (product.hasDiscount) ...[
                      2.verticalSpace,
                      Text(Helpers.formatPrice(product.price), style: AppTextStyles.priceStrike),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductsLoading extends StatelessWidget {
  @override
  Widget build(BuildContext context) => GridView.builder(
        padding: EdgeInsets.all(16.w),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, crossAxisSpacing: 12.w, mainAxisSpacing: 12.h, childAspectRatio: 0.72,
        ),
        itemCount: 6,
        itemBuilder: (_, __) => Container(
          decoration: BoxDecoration(color: AppColors.shimmerBase, borderRadius: BorderRadius.circular(14.r)),
        ),
      );
}

class _ProductsError extends StatelessWidget {
  final String message;
  const _ProductsError({required this.message});
  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 80.w, height: 80.w,
              decoration: const BoxDecoration(color: AppColors.surfaceVariant, shape: BoxShape.circle),
              child: Icon(Icons.error_outline_rounded, size: 36.sp, color: AppColors.error)),
          16.verticalSpace,
          Text('Failed to load', style: AppTextStyles.labelLarge),
          6.verticalSpace,
          Text(message, style: AppTextStyles.bodySmall, textAlign: TextAlign.center),
        ]),
      );
}

class _EmptyProducts extends StatelessWidget {
  final String categoryName;
  const _EmptyProducts({required this.categoryName});
  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 80.w, height: 80.w,
              decoration: const BoxDecoration(color: AppColors.surfaceVariant, shape: BoxShape.circle),
              child: Icon(Icons.inventory_2_outlined, size: 36.sp, color: AppColors.textHint)),
          16.verticalSpace,
          Text('No products in $categoryName', style: AppTextStyles.labelLarge),
        ]),
      );
}