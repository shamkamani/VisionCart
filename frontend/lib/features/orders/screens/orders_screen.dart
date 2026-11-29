import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/custom_appbar.dart';
import '../../../shared/widgets/shimmer_loader.dart';
import '../providers/order_provider.dart';
import '../widgets/order_card.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(allOrdersProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(title: 'My Orders', showBack: true),
      body: ordersAsync.when(
        loading: () => SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Column(
            children: List.generate(4, (_) => const ProductCardShimmer()),
          ),
        ),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (orders) => orders.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Empty state — white card circle
                    Container(
                      width: 90.w,
                      height: 90.w,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.border),
                        boxShadow: [
                          BoxShadow(
                              color: AppColors.shadow, blurRadius: 8),
                        ],
                      ),
                      child: Icon(Icons.receipt_long_outlined,
                          size: 40.sp, color: AppColors.textHint),
                    ),
                    20.verticalSpace,
                    Text('No orders yet', style: AppTextStyles.h2),
                    8.verticalSpace,
                    Text('Your placed orders will appear here',
                        style: AppTextStyles.bodySmall),
                  ],
                ),
              )
            : RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () async => ref.invalidate(allOrdersProvider),
                child: ListView.builder(
                  padding: EdgeInsets.all(16.w),
                  itemCount: orders.length,
                  itemBuilder: (_, i) => OrderCard(order: orders[i]),
                ),
              ),
      ),
    );
  }
}
