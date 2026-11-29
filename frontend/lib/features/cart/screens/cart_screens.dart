// ── CART SCREEN — visual redesign only, all logic preserved ─────────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/helpers.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/shimmer_loader.dart';
import '../providers/cart_provider.dart';
import '../widgets/cart_item_tile.dart';
import '../widgets/cart_summary.dart';
import 'empty_cart_screen.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartAsync = ref.watch(cartProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => context.go(AppRoutes.home),
            behavior: HitTestBehavior.opaque,
            child: Container(
              margin: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.arrow_back_ios_new_rounded,
                  size: 16.sp, color: AppColors.textPrimary),
            ),
          ),
        ),
        title: Text('My Cart', style: AppTextStyles.h2),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
        actions: [
          if (cartAsync.asData?.value?.isNotEmpty == true)
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      // Clean white dialog — no glass
                      backgroundColor: AppColors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20.r),
                        side: const BorderSide(color: AppColors.border),
                      ),
                      title: Text('Clear Cart?', style: AppTextStyles.h3),
                      content: Text(
                        'Remove all items from your cart?',
                        style: AppTextStyles.bodyMedium
                            .copyWith(color: AppColors.textSecondary),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: Text('Cancel',
                              style: AppTextStyles.labelMedium
                                  .copyWith(color: AppColors.textSecondary)),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: Text('Clear',
                              style: AppTextStyles.labelMedium
                                  .copyWith(color: AppColors.error)),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) ref.read(cartProvider.notifier).clear();
                },
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Text('Clear',
                      style: AppTextStyles.labelMedium
                          .copyWith(color: AppColors.error)),
                ),
              ),
            ),
        ],
      ),
      body: cartAsync.when(
        loading: () => Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
              children: List.generate(4, (_) => const ProductCardShimmer())),
        ),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (items) {
          if (items.isEmpty) return const EmptyCartScreen();
          return Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () => ref.read(cartProvider.notifier).loadCart(),
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
                    children: [
                      ...items.map((i) => CartItemTile(item: i)),
                      14.verticalSpace,
                      const CartSummary(),
                      80.verticalSpace,
                    ],
                  ),
                ),
              ),

              // Checkout sticky bar — white with top border
              Container(
                padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 20.h),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  border: const Border(top: BorderSide(color: AppColors.border)),
                ),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Total', style: AppTextStyles.bodySmall),
                        Text(
                          Helpers.formatPrice(ref.watch(cartTotalProvider)),
                          style: AppTextStyles.priceLarge,
                        ),
                      ],
                    ),
                    16.horizontalSpace,
                    Expanded(
                      child: AppButton(
                        text: 'Checkout',
                        icon: Icons.arrow_forward_rounded,
                        onTap: () => context.push(AppRoutes.checkout),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}