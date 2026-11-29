import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/product_model.dart';
import '../../../routes/app_routes.dart';
import '../providers/category_provider.dart';
import '../../../features/home/providers/home_provider.dart' hide categoriesProvider;

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);

    final productsAsync = ref.watch(allProductsProvider);
    final products = productsAsync.maybeWhen(
      data: (list) => list,
      orElse: () => const <ProductModel>[],
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text('Categories', style: AppTextStyles.h2),
        centerTitle: true,
        foregroundColor: AppColors.textPrimary,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: categoriesAsync.when(
        loading: () => _CategoriesLoading(),
        error: (e, _) => _CategoriesError(message: e.toString()),
        data: (categories) => categories.isEmpty
            ? _EmptyCategories()
            : _CategoriesGrid(categories: categories, products: products),
      ),
    );
  }
}

class _CategoriesGrid extends StatelessWidget {
  final List<CategoryModel> categories;
  final List<ProductModel> products;
  const _CategoriesGrid({required this.categories, required this.products});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: EdgeInsets.all(16.w),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12.w,
        mainAxisSpacing: 12.h,
        childAspectRatio: 1.1,
      ),
      itemCount: categories.length,
      itemBuilder: (_, i) {
        final cat = categories[i];

        Uint8List? iconBytes;
        for (final p in products) {
          if (p.category?.id == cat.id && p.imageBytes != null) {
            iconBytes = p.imageBytes;
            break;
          }
        }
        iconBytes ??= cat.imageBytes;

        return _CategoryCard(category: cat, iconBytes: iconBytes);
      },
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final CategoryModel category;
  final Uint8List? iconBytes;
  const _CategoryCard({required this.category, required this.iconBytes});

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => context.push(
          AppRoutes.categoryProducts(category.id, category.name),
        ),
        child: Container(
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
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon container — navy tint bg
              Container(
                width: 68.w,
                height: 68.w,
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(color: AppColors.primaryFixed, width: 1),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14.r),
                  child: iconBytes != null
                      ? Image.memory(iconBytes!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Icon(
                              Icons.grid_view_rounded,
                              color: AppColors.primary,
                              size: 30.sp))
                      : Icon(Icons.grid_view_rounded,
                          color: AppColors.primary, size: 30.sp),
                ),
              ),
              12.verticalSpace,
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.w),
                child: Text(
                  category.name,
                  style: AppTextStyles.labelMedium
                      .copyWith(color: AppColors.textPrimary),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoriesLoading extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: EdgeInsets.all(16.w),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12.w,
        mainAxisSpacing: 12.h,
        childAspectRatio: 1.1,
      ),
      itemCount: 6,
      itemBuilder: (_, __) => Container(
        decoration: BoxDecoration(
          color: AppColors.shimmerBase,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: AppColors.border),
        ),
      ),
    );
  }
}

class _CategoriesError extends StatelessWidget {
  final String message;
  const _CategoriesError({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80.w,
            height: 80.w,
            decoration: const BoxDecoration(
              color: AppColors.surfaceVariant,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.error_outline_rounded,
                size: 36.sp, color: AppColors.error),
          ),
          16.verticalSpace,
          Text('Failed to load categories', style: AppTextStyles.labelLarge),
          6.verticalSpace,
          Text(message,
              style: AppTextStyles.bodySmall,
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _EmptyCategories extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80.w,
            height: 80.w,
            decoration: const BoxDecoration(
              color: AppColors.surfaceVariant,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.grid_off_rounded,
                size: 36.sp, color: AppColors.textHint),
          ),
          16.verticalSpace,
          Text('No categories found', style: AppTextStyles.labelLarge),
        ],
      ),
    );
  }
}
