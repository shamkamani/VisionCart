import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/product_model.dart';
import '../providers/home_provider.dart';
import '../../../shared/widgets/shimmer_loader.dart';

class CategoryList extends ConsumerWidget {
  const CategoryList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final selected = ref.watch(selectedCategoryIdProvider);

    final productsAsync = ref.watch(allProductsProvider);
    final products = productsAsync.maybeWhen(
      data: (list) => list,
      orElse: () => const <ProductModel>[],
    );

    const double listHeight = 128;

    return categoriesAsync.when(
      loading: () => SizedBox(
        height: listHeight.h,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: 5,
          itemBuilder: (_, index) => Padding(
            padding: EdgeInsets.only(right: 12.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ShimmerBox(width: 56.w, height: 56.w, radius: 28),
                6.verticalSpace,
                ShimmerBox(width: 50.w, height: 10.h),
              ],
            ),
          ),
        ),
      ),

      error: (_, __) => const SizedBox.shrink(),

      data: (cats) => SizedBox(
        height: listHeight.h,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: cats.length + 1,
          itemBuilder: (_, i) {
            if (i == 0) {
              final isAll = selected == null;
              return MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () =>
                      ref.read(selectedCategoryIdProvider.notifier).clear(),
                  child: Padding(
                    padding: EdgeInsets.only(right: 12.w),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Active = solid navy, inactive = warm grey fill
                        Container(
                          width: 56.w,
                          height: 56.w,
                          decoration: BoxDecoration(
                            color: isAll
                                ? AppColors.primary
                                : AppColors.surfaceVariant,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isAll
                                  ? Colors.transparent
                                  : AppColors.border,
                            ),
                          ),
                          child: Icon(
                            Icons.apps_rounded,
                            size: 24.sp,
                            color: isAll
                                ? AppColors.white
                                : AppColors.textSecondary,
                          ),
                        ),
                        6.verticalSpace,
                        Text(
                          'All',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: isAll
                                ? AppColors.primary
                                : AppColors.textSecondary,
                            fontWeight: isAll
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            final cat = cats[i - 1];

            Uint8List? iconBytes;
            for (final p in products) {
              if (p.category?.id == cat.id && p.imageBytes != null) {
                iconBytes = p.imageBytes;
                break;
              }
            }
            iconBytes ??= cat.imageBytes;

            return _CategoryChip(
              category: cat,
              iconBytes: iconBytes,
              selected: selected == cat.id,
              onTap: () =>
                  ref.read(selectedCategoryIdProvider.notifier).select(cat.id),
            );
          },
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final CategoryModel category;
  final Uint8List? iconBytes;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.category,
    required this.iconBytes,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.only(right: 12.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56.w,
                height: 56.w,
                decoration: BoxDecoration(
                  color: selected ? AppColors.primary : AppColors.surfaceVariant,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? Colors.transparent : AppColors.border,
                  ),
                ),
                child: iconBytes != null
                    ? ClipOval(
                        child: Image.memory(
                          iconBytes!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              _fallbackIcon(selected),
                        ),
                      )
                    : _fallbackIcon(selected),
              ),
              6.verticalSpace,
              SizedBox(
                width: 60.w,
                child: Text(
                  category.name,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: selected
                        ? AppColors.primary
                        : AppColors.textSecondary,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fallbackIcon(bool selected) => Icon(
        Icons.category_outlined,
        size: 24.sp,
        color: selected ? AppColors.white : AppColors.textSecondary,
      );
}
