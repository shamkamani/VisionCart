import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../providers/ar_providers.dart';

class ArControls extends ConsumerWidget {
  const ArControls({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final arState = ref.watch(arProvider);

    return Positioned(
      right: 16.w,
      top: MediaQuery.of(context).size.height * 0.35,
      child: Column(
        children: [
          _ControlButton(
            icon: Icons.rotate_left_rounded,
            label: 'Rotate',
            onTap: arState.active ? () {} : null,
          ),
          12.verticalSpace,
          _ControlButton(
            icon: Icons.zoom_in_rounded,
            label: 'Scale',
            onTap: arState.active ? () {} : null,
          ),
          12.verticalSpace,
          _ControlButton(
            icon: Icons.flip_rounded,
            label: 'Flip',
            onTap: arState.active ? () {} : null,
          ),
          12.verticalSpace,
          _ControlButton(
            icon: Icons.restart_alt_rounded,
            label: 'Reset',
            onTap: arState.active
                ? () => ref.read(arProvider.notifier).startSession(arState.product!)
                : null,
          ),
        ],
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _ControlButton({
    required this.icon,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 52.w,
        height: 52.w,
        decoration: BoxDecoration(
          color: onTap != null ? Colors.black54 : Colors.black26,
          shape: BoxShape.circle,
          border: Border.all(
            color: onTap != null
                ? AppColors.primary.withOpacity(0.6)
                : Colors.white24,
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                color: onTap != null ? AppColors.white : Colors.white38,
                size: 18.sp),
            2.verticalSpace,
            Text(label,
                style: AppTextStyles.labelSmall.copyWith(
                  color: onTap != null ? AppColors.white : Colors.white38,
                  fontSize: 8.sp,
                )),
          ],
        ),
      ),
    );
  }
}