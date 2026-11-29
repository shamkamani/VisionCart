import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/helpers.dart';
import '../../../data/models/cart_model.dart';
import '../providers/cart_provider.dart';

class CartItemTile extends ConsumerWidget {
  final CartModel item;
  const CartItemTile({super.key, required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final product = item.product;

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          // Product image — rounded with warm grey bg
          ClipRRect(
            borderRadius: BorderRadius.circular(10.r),
            child: SizedBox(
              width: 80.w,
              height: 80.w,
              child: product?.imageBytes != null
                  ? Image.memory(product!.imageBytes!, fit: BoxFit.cover)
                  : Container(
                      color: AppColors.surfaceVariant,
                      child: Icon(Icons.image_outlined,
                          color: AppColors.textHint, size: 32.sp),
                    ),
            ),
          ),
          14.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product?.title ?? 'Product',
                  style: AppTextStyles.labelLarge,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                6.verticalSpace,
                // Price in navy
                Text(
                  Helpers.formatPrice(item.totalOrderPrice),
                  style: AppTextStyles.priceSmall,
                ),
                10.verticalSpace,
                Row(
                  children: [
                    // Quantity stepper — warm grey circles
                    _QtyButton(
                      icon: Icons.remove,
                      onTap: () => ref
                          .read(cartProvider.notifier)
                          .decrease(item.id),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      child: Text('${item.quantity}',
                          style: AppTextStyles.h3),
                    ),
                    _QtyButton(
                      icon: Icons.add,
                      onTap: () => ref
                          .read(cartProvider.notifier)
                          .increase(item.id),
                    ),
                    const Spacer(),
                    // Delete button — subtle coral
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => ref
                            .read(cartProvider.notifier)
                            .remove(item.id),
                        child: Container(
                          width: 34.w,
                          height: 34.w,
                          decoration: BoxDecoration(
                            color: AppColors.error.withValues(alpha: 0.07),
                            borderRadius: BorderRadius.circular(10.r),
                            border: Border.all(
                                color: AppColors.error
                                    .withValues(alpha: 0.18)),
                          ),
                          child: Icon(Icons.delete_outline_rounded,
                              size: 18.sp, color: AppColors.error),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QtyButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: 30.w,
          height: 30.w,
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.border),
          ),
          child: Icon(icon, size: 14.sp, color: AppColors.primary),
        ),
      ),
    );
  }
}
