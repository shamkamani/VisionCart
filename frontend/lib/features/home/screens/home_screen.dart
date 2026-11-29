// ── HOME SCREEN — visual redesign only, all logic/providers preserved ────────
// Changes: glassBackground appbar → white, search bar fill → surfaceVariant,
// blob colors updated, section header link color → primary navy,
// AI recommendation container → clean white card, _IconBtn → surfaceVariant bg.
// ALL providers, refresh logic, routing, and scroll physics unchanged.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../providers/app_providers.dart';
import '../../../routes/app_routes.dart';
import '../../cart/providers/cart_provider.dart';
import '../providers/home_provider.dart';
import '../widgets/banner_slider.dart';
import '../widgets/category_list.dart';
import '../widgets/featured_products.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user      = ref.watch(currentUserProvider);
    final cartCount = ref.watch(cartItemCountProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: false,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top App Bar ──────────────────────────────────────────────
            Material(
              color: AppColors.white,
              elevation: 0,
              child: Container(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: AppColors.border, width: 1),
                  ),
                ),
                padding: EdgeInsets.symmetric(
                    horizontal: 20.w, vertical: 14.h),
                child: Row(
                  children: [
                    // Avatar — navy border circle
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => context.push(AppRoutes.profile),
                      child: Container(
                        width: 40.w,
                        height: 40.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primarySurface,
                          border: Border.all(
                              color: AppColors.primary, width: 1.5),
                        ),
                        child: Center(
                          child: Text(
                            user?.firstName.isNotEmpty == true
                                ? user!.firstName[0].toUpperCase()
                                : 'U',
                            style: AppTextStyles.labelLarge
                                .copyWith(color: AppColors.primary),
                          ),
                        ),
                      ),
                    ),
                    12.horizontalSpace,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hello, ${user?.firstName ?? 'Shopper'} 👋',
                            style: AppTextStyles.h2,
                          ),
                          2.verticalSpace,
                          Text(
                            'Discover your future style today.',
                            style: AppTextStyles.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    _IconBtn(
                      icon: Icons.notifications_outlined,
                      onTap: () {
                        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                          const SnackBar(
                              content: Text('Notifications coming soon')),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            // ── Body ────────────────────────────────────────────────────
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () async {
                  ref.invalidate(filteredProductsProvider);
                },
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  padding: EdgeInsets.only(
                    left: 20.w,
                    right: 20.w,
                    top: 20.h,
                    bottom: 100.h,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Search bar ───────────────────────────────────
                      Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(12.r),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12.r),
                          onTap: () => context.push(AppRoutes.search),
                          child: Container(
                            height: 52.h,
                            decoration: BoxDecoration(
                              // Warm grey fill — no border needed
                              color: AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Row(
                              children: [
                                16.horizontalSpace,
                                Icon(Icons.search_rounded,
                                    color: AppColors.textHint,
                                    size: 22.sp),
                                12.horizontalSpace,
                                Text(
                                  'Search products...',
                                  style: AppTextStyles.hint,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      20.verticalSpace,
                      const BannerSlider(),
                      24.verticalSpace,

                      // ── Categories ───────────────────────────────────
                      _SectionHeader(
                        title: 'Categories',
                        onAction: () => context.push(AppRoutes.categories),
                      ),
                      14.verticalSpace,
                      const CategoryList(),
                      24.verticalSpace,

                      // ── Featured ─────────────────────────────────────
                      _SectionHeader(
                        title: 'Featured',
                        onAction: () => context.push(AppRoutes.search),
                      ),
                      14.verticalSpace,
                      const FeaturedProducts(),
                      24.verticalSpace,

                      // ── AI For You header ─────────────────────────────
                      Row(
                        children: [
                          // Navy container for AI icon
                          Container(
                            width: 32.w,
                            height: 32.w,
                            decoration: BoxDecoration(
                              color: AppColors.primarySurface,
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Icon(Icons.auto_awesome_rounded,
                                size: 18.sp,
                                color: AppColors.primary),
                          ),
                          8.horizontalSpace,
                          Text('AI For You', style: AppTextStyles.h3),
                        ],
                      ),
                      14.verticalSpace,

                      // ── AI Recommendations placeholder ───────────────
                      Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(14.r),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14.r),
                          onTap: () =>
                              context.push(AppRoutes.aiRecommendation),
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(20.w),
                            decoration: BoxDecoration(
                              // Clean white card with navy left accent
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(14.r),
                              border: Border.all(color: AppColors.border),
                              boxShadow: [
                                BoxShadow(
                                    color: AppColors.shadow,
                                    blurRadius: 8,
                                    offset: const Offset(0, 2))
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 52.w,
                                  height: 52.w,
                                  decoration: BoxDecoration(
                                    color: AppColors.primarySurface,
                                    borderRadius:
                                        BorderRadius.circular(12.r),
                                  ),
                                  child: Icon(
                                    Icons.psychology_rounded,
                                    size: 28.sp,
                                    color: AppColors.primary,
                                  ),
                                ),
                                16.horizontalSpace,
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('Get AI Picks',
                                          style: AppTextStyles.labelLarge),
                                      4.verticalSpace,
                                      Text(
                                        'Personalized products curated just for you',
                                        style: AppTextStyles.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(Icons.arrow_forward_ios_rounded,
                                    size: 16.sp,
                                    color: AppColors.textHint),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onAction;
  const _SectionHeader({required this.title, required this.onAction});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: AppTextStyles.h3),
        Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(8.r),
          child: InkWell(
            borderRadius: BorderRadius.circular(8.r),
            onTap: onAction,
            child: Padding(
              padding:
                  EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              child: Text(
                'View All',
                style: AppTextStyles.labelMedium
                    .copyWith(color: AppColors.primary),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _IconBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(10.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(10.r),
        onTap: onTap,
        child: Container(
          width: 40.w,
          height: 40.w,
          decoration: BoxDecoration(
            // Warm grey fill — same as search bar and inputs
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Icon(icon, size: 22.sp, color: AppColors.textSecondary),
        ),
      ),
    );
  }
}
