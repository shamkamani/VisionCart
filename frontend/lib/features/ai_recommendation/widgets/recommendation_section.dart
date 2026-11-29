import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/widgets/shimmer_loader.dart';
import '../providers/ai_provider.dart';
import '../widgets/recommendation_card.dart';

class RecommendationSection extends ConsumerWidget {
  const RecommendationSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(aiProvider); // ← fixed: was aiNotifierProvider! (always null)

    if (state.loading) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(context, ''),
          14.verticalSpace,
          // FIX: 260.h left no margin for a card whose title wraps to 2
          // lines (now capped, see recommendation_card.dart), so it was
          // overflowing under realistic content. Bumping for safety.
          SizedBox(
            height: 280.h,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 3,
              itemBuilder: (_, __) => Padding(
                padding: EdgeInsets.only(right: 14.w),
                child: const ProductCardShimmer(),
              ),
            ),
          ),
        ],
      );
    }

    if (state.error != null || state.products.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _header(context, state.ruleLabel),
        14.verticalSpace,
        SizedBox(
          height: 280.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: state.products.length,
            itemBuilder: (_, i) => Padding(
              padding: EdgeInsets.only(right: 14.w),
              child: RecommendationCard(
                product: state.products[i],
                rank: i + 1,
              ),
            ),
          ),
        ),
        if (state.preferences.isNotEmpty) ...[
          14.verticalSpace,
          _PreferenceChips(preferences: state.preferences),
        ],
      ],
    );
  }

  Widget _header(BuildContext context, String ruleLabel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(6.w),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Icon(Icons.auto_awesome_rounded,
                      size: 16.sp, color: AppColors.white),
                ),
                10.horizontalSpace,
                Text('AI Recommendations', style: AppTextStyles.h3),
              ],
            ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => context.push(AppRoutes.aiRecommendation),
              child: Text('View All',
                  style: AppTextStyles.labelMedium
                      .copyWith(color: AppColors.primary)),
            ),
          ],
        ),
        if (ruleLabel.isNotEmpty) ...[
          6.verticalSpace,
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.info_outline_rounded,
                    size: 12.sp, color: AppColors.primary),
                6.horizontalSpace,
                Text(ruleLabel,
                    style: AppTextStyles.caption
                        .copyWith(color: AppColors.primary)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _PreferenceChips extends StatelessWidget {
  final List preferences;
  const _PreferenceChips({required this.preferences});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Your Taste Profile', style: AppTextStyles.labelMedium),
        8.verticalSpace,
        Wrap(
          spacing: 8.w,
          runSpacing: 6.h,
          children: preferences.take(5).map((p) {
            return Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(color: AppColors.primaryLight),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.favorite_rounded,
                      size: 12.sp, color: AppColors.primary),
                  6.horizontalSpace,
                  Text(
                    '${p.category} (${p.count}x)',
                    style: AppTextStyles.labelSmall
                        .copyWith(color: AppColors.primary),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}