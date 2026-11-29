import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/helpers.dart';
import '../../../data/models/order_model.dart';
import '../../../routes/app_routes.dart';

class OrderCard extends StatelessWidget {
  final OrderModel order;
  const OrderCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final color = order.statusColor;
    final itemCount =
        order.items.isNotEmpty ? order.items.length : order.products.length;
    final isCard = order.paymentType.toLowerCase() == 'stripe';
    final payLabel = isCard ? 'Card' : 'Cash on Delivery';

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => context.push(AppRoutes.orderDetail(order.id)),
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Text('Order #${order.id}',
                        style: AppTextStyles.labelLarge),
                    const Spacer(),
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 10.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(order.statusLabel,
                          style: AppTextStyles.labelSmall
                              .copyWith(color: color)),
                    ),
                  ]),
                  10.verticalSpace,
                  Text('$itemCount item(s)', style: AppTextStyles.bodySmall),
                  6.verticalSpace,
                  Text('${order.address}, ${order.city}',
                      style: AppTextStyles.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  12.verticalSpace,
                  Row(children: [
                    Icon(isCard
                            ? Icons.credit_card_rounded
                            : Icons.money_rounded,
                        size: 14.sp,
                        color: AppColors.textHint),
                    6.horizontalSpace,
                    Text(
                        order.paymentStatus == 'unpaid'
                            ? payLabel
                            : '$payLabel, ${order.paymentStatus}',
                        style: AppTextStyles.caption),
                    const Spacer(),
                    Text(Helpers.formatPrice(order.totalAmount),
                        style: AppTextStyles.priceSmall),
                    8.horizontalSpace,
                    Icon(Icons.arrow_forward_ios_rounded,
                        size: 12.sp, color: AppColors.textHint),
                  ]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}