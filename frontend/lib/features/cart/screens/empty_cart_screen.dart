import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/widgets/custom_button.dart';

class EmptyCartScreen extends StatelessWidget {
  const EmptyCartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 110.w, height: 110.w,
              decoration: const BoxDecoration(
                color: AppColors.primarySurface,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.shopping_cart_outlined,
                  size: 50.sp, color: AppColors.primary),
            ),
            28.verticalSpace,
            Text('Your cart is empty', style: AppTextStyles.h2),
            10.verticalSpace,
            Text(
              "Looks like you haven't added anything yet.\nStart shopping now!",
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            32.verticalSpace,
            CustomButton(
              text: 'Shop Now',
              icon: Icons.shopping_bag_outlined,
              width: 200.w,
              onTap: () => context.go(AppRoutes.home),
            ),
          ],
        ),
      ),
    );
  }
}
