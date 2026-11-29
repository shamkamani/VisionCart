import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/widgets/custom_button.dart';
import '../providers/checkout_provider.dart';

class OrderSuccessScreen extends ConsumerWidget {
  const OrderSuccessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(checkoutProvider).order;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned(
            top: -80, left: -80,
            child: Container(
              width: 280.w, height: 280.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primarySurface.withValues(alpha: 0.5),
              ),
            ),
          ),
          Positioned(
            bottom: -80, right: -60,
            child: Container(
              width: 260.w, height: 260.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surfaceVariant.withValues(alpha: 0.9),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(32.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 120.w,
                    height: 120.w,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primary, width: 2.5),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.12),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Icon(Icons.check_rounded,
                        size: 56.sp, color: AppColors.success),
                  ),
                  36.verticalSpace,
                  Text('Order Placed!',
                      style: AppTextStyles.displayMedium,
                      textAlign: TextAlign.center),
                  14.verticalSpace,
                  if (order != null) ...[
                    Text('Order #${order.id}',
                        style: AppTextStyles.h3, textAlign: TextAlign.center),
                    8.verticalSpace,
                    Text(
                      order.isPaid
                          ? 'Payment received. Rs. ${order.totalAmount.toStringAsFixed(0)}'
                          : 'Pay Rs. ${order.totalAmount.toStringAsFixed(0)} on delivery',
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.textSecondary),
                      textAlign: TextAlign.center,
                    ),
                    8.verticalSpace,
                  ],
                  Text(
                    'We\'ll notify you once it\'s on the way.',
                    style: AppTextStyles.bodyMedium
                        .copyWith(color: AppColors.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                  48.verticalSpace,
                  CustomButton(
                    text: 'Track My Order',
                    icon: Icons.local_shipping_outlined,
                    onTap: () => order != null
                        ? context.go(AppRoutes.orders)
                        : context.go(AppRoutes.orders),
                  ),
                  14.verticalSpace,
                  CustomButton(
                    text: 'Continue Shopping',
                    outlined: true,
                    onTap: () => context.go(AppRoutes.home),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}