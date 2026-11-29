import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class AiEmptyState extends StatelessWidget {
  const AiEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 100.w, height: 100.w,
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.auto_awesome_rounded,
                size: 48.sp, color: AppColors.primary),
          ),
          24.verticalSpace,
          Text('No Recommendations Yet',
              style: AppTextStyles.h2, textAlign: TextAlign.center),
          12.verticalSpace,
          Text(
            'Start shopping or adding items to your wishlist\nand we\'ll personalize picks just for you.',
            style: AppTextStyles.bodyMedium
                .copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          24.verticalSpace,
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: AppColors.primary),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('How AI Picks Work',
                    style: AppTextStyles.labelLarge
                        .copyWith(color: AppColors.primary)),
                12.verticalSpace,
                _Rule(icon: Icons.shopping_bag_outlined,
                    text: 'R1: Based on your order history'),
                8.verticalSpace,
                _Rule(icon: Icons.favorite_outline_rounded,
                    text: 'R2: Based on your wishlist interests'),
                8.verticalSpace,
                _Rule(icon: Icons.trending_up_rounded,
                    text: 'R3: Excludes products you already bought'),
                8.verticalSpace,
                _Rule(icon: Icons.fiber_new_rounded,
                    text: 'R4: New user? Shows latest in-stock items'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Rule extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Rule({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16.sp, color: AppColors.primary),
        10.horizontalSpace,
        Expanded(
          child: Text(text,
              style: AppTextStyles.bodySmall
                  .copyWith(color: AppColors.textSecondary)),
        ),
      ],
    );
  }
}