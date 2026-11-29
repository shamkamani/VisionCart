import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class TrackingStepper extends StatelessWidget {
  final String currentStatus;
  const TrackingStepper({super.key, required this.currentStatus});

  @override
  Widget build(BuildContext context) {
    final steps = ['pending', 'processing', 'shipped', 'delivered'];
    final currentIdx = steps.indexOf(currentStatus.toLowerCase());

    return Row(
      children: List.generate(steps.length * 2 - 1, (i) {
        if (i.isOdd) {
          // Connector line
          final stepIdx = i ~/ 2;
          final active  = stepIdx < currentIdx;
          return Expanded(
            child: Container(
              height: 2.h,
              color: active ? AppColors.primary : AppColors.border,
            ),
          );
        }
        final stepIdx = i ~/ 2;
        final done    = stepIdx < currentIdx;
        final active  = stepIdx == currentIdx;
        return Column(
          children: [
            Container(
              width: 28.w, height: 28.w,
              decoration: BoxDecoration(
                color: done || active ? AppColors.primary : AppColors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: done || active ? AppColors.primary : AppColors.border,
                  width: 2,
                ),
              ),
              child: done
                  ? Icon(Icons.check_rounded,
                      size: 14.sp, color: AppColors.white)
                  : active
                      ? Container(
                          margin: EdgeInsets.all(5.w),
                          decoration: const BoxDecoration(
                            color: AppColors.white,
                            shape: BoxShape.circle,
                          ),
                        )
                      : null,
            ),
            6.verticalSpace,
            Text(steps[stepIdx].capitalize,
                style: AppTextStyles.labelSmall.copyWith(
                  color: done || active
                      ? AppColors.primary
                      : AppColors.textHint,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                )),
          ],
        );
      }),
    );
  }
}

extension on String {
  String get capitalize =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';
}