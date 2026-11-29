import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class SurfaceIndicator extends StatelessWidget {
  final bool found;
  const SurfaceIndicator({super.key, required this.found});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        child: found
            ? const _SurfaceFoundIndicator(key: ValueKey('found'))
            : const _SurfaceScanningIndicator(key: ValueKey('scan')),
      ),
    );
  }
}

class _SurfaceScanningIndicator extends StatefulWidget {
  const _SurfaceScanningIndicator({super.key});

  @override
  State<_SurfaceScanningIndicator> createState() =>
      _SurfaceScanningIndicatorState();
}

class _SurfaceScanningIndicatorState extends State<_SurfaceScanningIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _pulse,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: Colors.white24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.radar_rounded, size: 16.sp, color: AppColors.primary),
            6.horizontalSpace,
            Text('Move phone slowly, then tap a surface',
                style: AppTextStyles.labelSmall
                    .copyWith(color: AppColors.white, fontSize: 11.sp)),
          ],
        ),
      ),
    );
  }
}

class _SurfaceFoundIndicator extends StatelessWidget {
  const _SurfaceFoundIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.primary.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle_rounded,
              size: 16.sp, color: AppColors.primary),
          6.horizontalSpace,
          Text('Placed on surface',
              style: AppTextStyles.labelSmall
                  .copyWith(color: AppColors.white, fontSize: 11.sp)),
        ],
      ),
    );
  }
}