import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../providers/ar_providers.dart';

class ArObjectOverlay extends ConsumerWidget {
  const ArObjectOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final arState = ref.watch(arProvider);

    if (!arState.active || arState.product == null) {
      return const SizedBox.shrink();
    }

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Product 3D placeholder frame
          Container(
            width: 200.w,
            height: 200.w,
            decoration: BoxDecoration(
              border: Border.all(
                color: AppColors.primary.withOpacity(0.8),
                width: 2,
              ),
              borderRadius: BorderRadius.circular(12.r),
              color: Colors.white10,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Corner markers
                ..._buildCornerMarkers(),
                // Product image preview
                if (arState.product!.imageBytes != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10.r),
                    child: Image.memory(
                      arState.product!.imageBytes!,
                      width: 120.w,
                      height: 120.w,
                      fit: BoxFit.contain,
                    ),
                  )
                else
                  Icon(Icons.view_in_ar_rounded,
                      size: 60.sp, color: AppColors.primary),
              ],
            ),
          ),
          12.verticalSpace,
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.85),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              arState.product!.title,
              style: AppTextStyles.labelSmall.copyWith(color: AppColors.white),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildCornerMarkers() {
    const size = 16.0;
    const thickness = 2.0;
    final color = AppColors.primary;

    Widget corner(AlignmentGeometry alignment, double rotateAngle) {
      return Align(
        alignment: alignment,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: SizedBox(
            width: size,
            height: size,
            child: CustomPaint(
              painter: _CornerPainter(color: color, thickness: thickness),
            ),
          ),
        ),
      );
    }

    return [
      corner(Alignment.topLeft, 0),
      corner(Alignment.topRight, 90),
      corner(Alignment.bottomLeft, 270),
      corner(Alignment.bottomRight, 180),
    ];
  }
}

class _CornerPainter extends CustomPainter {
  final Color color;
  final double thickness;

  _CornerPainter({required this.color, required this.thickness});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = thickness
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset.zero, Offset(size.width, 0), paint);
    canvas.drawLine(Offset.zero, Offset(0, size.height), paint);
  }

  @override
  bool shouldRepaint(_CornerPainter old) => false;
}