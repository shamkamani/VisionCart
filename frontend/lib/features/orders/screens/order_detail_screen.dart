import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/helpers.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/widgets/custom_appbar.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/shimmer_loader.dart';
import '../providers/order_provider.dart';

class OrderDetailScreen extends ConsumerWidget {
  final int orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderDetailProvider(orderId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(title: 'Order #$orderId'),
      body: orderAsync.when(
        loading: () => SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Column(
            children: List.generate(3, (_) => const ProductCardShimmer()),
          ),
        ),
        error: (e, _) => Center(
            child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Text(e.toString().replaceFirst('Exception: ', ''),
              textAlign: TextAlign.center),
        )),
        data: (order) {
          final isCard = order.paymentType.toLowerCase() == 'stripe';
          final color = order.statusColor;

          return SingleChildScrollView(
            padding: EdgeInsets.all(20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Status + track ────────────────────────────────────
                _WhiteSection(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        _IconBox(Icons.local_shipping_outlined),
                        10.horizontalSpace,
                        Text('Order Status', style: AppTextStyles.h3),
                        const Spacer(),
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 12.w, vertical: 5.h),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Text(order.statusLabel,
                              style: AppTextStyles.labelMedium
                                  .copyWith(color: color)),
                        ),
                      ]),
                      16.verticalSpace,
                      CustomButton(
                        text: 'Track Order',
                        icon: Icons.timeline_rounded,
                        onTap: () => context.push(
                          AppRoutes.orderTracking,
                          extra: {'orderId': order.id},
                        ),
                      ),
                    ],
                  ),
                ),

                16.verticalSpace,

                // ── Items ─────────────────────────────────────────────
                Row(children: [
                  _IconBox(Icons.shopping_bag_outlined),
                  10.horizontalSpace,
                  Text('Items', style: AppTextStyles.h3),
                ]),
                12.verticalSpace,

                if (order.items.isNotEmpty)
                  ...order.items.map((it) => _ItemTile(
                        title: it.title,
                        sub: '${it.quantity} x ${Helpers.formatPrice(it.unitPrice)}',
                        total: Helpers.formatPrice(it.lineTotal),
                      ))
                else
                  ...order.products.map((p) => _ItemTile(
                        title: p.title,
                        sub: '',
                        total: Helpers.formatPrice(p.effectivePrice),
                      )),

                16.verticalSpace,

                // ── Delivery info ─────────────────────────────────────
                _WhiteSection(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        _IconBox(Icons.person_outline_rounded),
                        10.horizontalSpace,
                        Text('Delivery Info', style: AppTextStyles.h3),
                      ]),
                      14.verticalSpace,
                      _InfoRow('Name', order.fullName),
                      _InfoRow('Email', order.email),
                      _InfoRow('Phone', order.mobileNo),
                      _InfoRow('Address',
                          '${order.address}, ${order.city}, ${order.state}'),
                    ],
                  ),
                ),

                16.verticalSpace,

                // ── Payment summary ───────────────────────────────────
                _WhiteSection(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        _IconBox(Icons.receipt_outlined),
                        10.horizontalSpace,
                        Text('Payment', style: AppTextStyles.h3),
                      ]),
                      14.verticalSpace,
                      _InfoRow('Method', isCard ? 'Card' : 'Cash on Delivery'),
                      _InfoRow('Status', _cap(order.paymentStatus)),
                      Divider(color: AppColors.border),
                      8.verticalSpace,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total', style: AppTextStyles.labelLarge),
                          Text(Helpers.formatPrice(order.totalAmount),
                              style: AppTextStyles.priceLarge),
                        ],
                      ),
                    ],
                  ),
                ),

                20.verticalSpace,
              ],
            ),
          );
        },
      ),
    );
  }

  static String _cap(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1).toLowerCase();
}

class _IconBox extends StatelessWidget {
  final IconData icon;
  const _IconBox(this.icon);

  @override
  Widget build(BuildContext context) => Container(
        width: 32.w,
        height: 32.w,
        decoration: BoxDecoration(
          color: AppColors.primarySurface,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Icon(icon, size: 18.sp, color: AppColors.primary),
      );
}

class _ItemTile extends StatelessWidget {
  final String title, sub, total;
  const _ItemTile(
      {required this.title, required this.sub, required this.total});

  @override
  Widget build(BuildContext context) => Container(
        margin: EdgeInsets.only(bottom: 10.h),
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: AppTextStyles.labelLarge,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                if (sub.isNotEmpty) ...[
                  4.verticalSpace,
                  Text(sub, style: AppTextStyles.bodySmall),
                ],
              ],
            ),
          ),
          12.horizontalSpace,
          Text(total, style: AppTextStyles.priceSmall),
        ]),
      );
}

class _WhiteSection extends StatelessWidget {
  final Widget child;
  const _WhiteSection({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
              color: AppColors.shadow,
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: child,
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label, value;
  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 70.w,
            child: Text(label, style: AppTextStyles.bodySmall),
          ),
          Expanded(
            child: Text(value,
                style: AppTextStyles.labelMedium
                    .copyWith(color: AppColors.textPrimary)),
          ),
        ],
      ),
    );
  }
}