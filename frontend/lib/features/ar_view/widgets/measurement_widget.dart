import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../providers/ar_providers.dart';

class MeasurementWidget extends ConsumerWidget {
  const MeasurementWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final arState = ref.watch(arProvider);

    if (!arState.active || arState.product == null) {
      return const SizedBox.shrink();
    }

    // Placeholder dimensions — replace with real product dims when available
    const width  = '45 cm';
    const height = '90 cm';
    const depth  = '30 cm';

    return Positioned(
      left: 16.w,
      top: MediaQuery.of(context).size.height * 0.35,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Colors.white12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dimensions',
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.primaryLight,
                  fontSize: 10.sp,
                )),
            8.verticalSpace,
            _MeasurementRow(icon: Icons.swap_horiz_rounded, label: 'W', value: width),
            4.verticalSpace,
            _MeasurementRow(icon: Icons.swap_vert_rounded,  label: 'H', value: height),
            4.verticalSpace,
            _MeasurementRow(icon: Icons.open_in_full_rounded, label: 'D', value: depth),
          ],
        ),
      ),
    );
  }
}

class _MeasurementRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _MeasurementRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12.sp, color: AppColors.white),
        4.horizontalSpace,
        Text('$label: ',
            style: AppTextStyles.labelSmall.copyWith(
              color: Colors.white60,
              fontSize: 10.sp,
            )),
        Text(value,
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.white,
              fontSize: 10.sp,
            )),
      ],
    );
  }
}