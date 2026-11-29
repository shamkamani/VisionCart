// ── AI RECOMMENDATION — visual redesign only, all logic preserved ─────────────
// Changes: _RuleEngineCard gradient stays navy (already matches theme),
// secondary → primary for icon colors, aiGlow stays, secondaryContainer → primarySurface.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/custom_appbar.dart';
import '../../../shared/widgets/shimmer_loader.dart';
import '../providers/ai_provider.dart';
import '../widgets/recommendation_card.dart';
import '../widgets/empty_state.dart';

class AiRecommendationScreen extends ConsumerWidget {
  const AiRecommendationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(aiProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(title: 'AI Recommendations'),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => ref.read(aiProvider.notifier).refresh(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _RuleEngineCard(
                activeRule: state.ruleLabel,
                preferences: state.preferences,
              ),
              20.verticalSpace,

              if (state.loading)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14.w,
                    mainAxisSpacing: 14.h,
                    childAspectRatio: 0.58,
                  ),
                  itemCount: 6,
                  itemBuilder: (_, __) => const ProductCardShimmer(),
                )

              else if (state.error != null)
                Center(
                  child: Column(children: [
                    40.verticalSpace,
                    Container(
                      width: 80.w, height: 80.w,
                      decoration: const BoxDecoration(
                        color: AppColors.surfaceVariant, shape: BoxShape.circle),
                      child: Icon(Icons.error_outline_rounded,
                          size: 36.sp, color: AppColors.error),
                    ),
                    16.verticalSpace,
                    Text(state.error!,
                        style: AppTextStyles.bodyMedium, textAlign: TextAlign.center),
                    16.verticalSpace,
                    ElevatedButton(
                      onPressed: () => ref.read(aiProvider.notifier).refresh(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r)),
                      ),
                      child: const Text('Retry'),
                    ),
                  ]),
                )

              else if (state.products.isEmpty)
                const AiEmptyState()

              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Container(
                        padding: EdgeInsets.all(6.w),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primarySurface,
                        ),
                        child: Icon(Icons.auto_awesome_rounded,
                            size: 16.sp, color: AppColors.primary),
                      ),
                      8.horizontalSpace,
                      Text('${state.products.length} picks for you',
                          style: AppTextStyles.bodySmall
                              .copyWith(color: AppColors.textSecondary)),
                    ]),
                    14.verticalSpace,
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 14.w,
                        mainAxisSpacing: 14.h,
                        childAspectRatio: 0.58,
                      ),
                      itemCount: state.products.length,
                      itemBuilder: (_, i) => RecommendationCard(
                        product: state.products[i],
                        rank: i + 1,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RuleEngineCard extends StatelessWidget {
  final String activeRule;
  final List preferences;
  const _RuleEngineCard({required this.activeRule, required this.preferences});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        // Navy gradient — matches primary theme perfectly
        gradient: AppColors.aiGradient,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [
          BoxShadow(color: AppColors.primary.withValues(alpha: 0.18),
              blurRadius: 16, offset: const Offset(0, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(Icons.psychology_rounded,
                  size: 20.sp, color: AppColors.white),
            ),
            10.horizontalSpace,
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('AI Rule Engine',
                    style: AppTextStyles.labelLarge.copyWith(color: AppColors.white)),
                Text(activeRule,
                    style: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.white.withValues(alpha: 0.7))),
              ]),
            ),
          ]),
          if (preferences.isNotEmpty) ...[
            12.verticalSpace,
            Wrap(
              spacing: 6.w, runSpacing: 6.h,
              children: preferences.take(4).map((p) => Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(color: AppColors.white.withValues(alpha: 0.2)),
                    ),
                    child: Text('$p',
                        style: AppTextStyles.labelSmall
                            .copyWith(color: AppColors.white)),
                  )).toList(),
            ),
          ],
        ],
      ),
    );
  }
}
