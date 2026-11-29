import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../providers/search_provider.dart';

class RecentSearchTile extends ConsumerWidget {
  final String query;
  final VoidCallback onTap;

  const RecentSearchTile({
    super.key,
    required this.query,
    required this.onTap,
  });

  void _remove(WidgetRef ref) {
    final list = [...ref.read(recentSearchesProvider)];
    list.remove(query);
    ref.read(recentSearchesProvider.notifier).state = list;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 6.h),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(Icons.history_rounded,
                size: 18.sp, color: AppColors.primary),
            12.horizontalSpace,
            Expanded(
              child: Text(query,
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.textPrimary)),
            ),
            GestureDetector(
              onTap: () => _remove(ref),
              child: Icon(Icons.close_rounded,
                  size: 16.sp, color: AppColors.textHint),
            ),
          ],
        ),
      ),
    );
  }
}