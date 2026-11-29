import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../providers/app_providers.dart';
import '../../cart/providers/cart_provider.dart';
import '../../wishlist/providers/wishlist_provider.dart';

class ProfileHeader extends ConsumerWidget {
  const ProfileHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user      = ref.watch(currentUserProvider);
    final cartCount = ref.watch(cartItemCountProvider);
    final wishCount = ref.watch(wishlistProvider)
            .whenOrNull(data: (v) => v)?.length ?? 0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 32.h, horizontal: 20.w),
      // Warm light grey bg — not a gradient, just a clean surface tint
      decoration: const BoxDecoration(
        color: AppColors.surfaceVariant,
      ),
      child: Column(
        children: [
          // Avatar circle — navy border
          Container(
            width: 88.w,
            height: 88.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.white,
              border: Border.all(color: AppColors.primary, width: 2),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Text(
                user?.firstName.isNotEmpty == true
                    ? user!.firstName[0].toUpperCase()
                    : 'U',
                style: AppTextStyles.displayMedium
                    .copyWith(color: AppColors.primary),
              ),
            ),
          ),
          16.verticalSpace,
          Text(user?.fullName ?? 'User', style: AppTextStyles.h2),
          6.verticalSpace,
          Text(
            user?.email ?? '',
            style: AppTextStyles.bodySmall,
          ),
          20.verticalSpace,

          // Stats row — white card with border
          Container(
            padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 24.w),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(color: AppColors.shadow, blurRadius: 8),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _Stat('$cartCount', 'In Cart'),
                Container(
                  width: 1,
                  height: 36.h,
                  color: AppColors.border,
                ),
                _Stat('$wishCount', 'Wishlist'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String count, label;
  const _Stat(this.count, this.label);

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(count, style: AppTextStyles.h2),
          4.verticalSpace,
          Text(
            label,
            style: AppTextStyles.bodySmall,
          ),
        ],
      );
}
