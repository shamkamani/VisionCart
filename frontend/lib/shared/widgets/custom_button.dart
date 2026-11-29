import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class CustomButton extends StatefulWidget {
  final String text;
  final VoidCallback? onTap;
  final bool loading;
  final bool outlined;
  final double? width;
  final double height;
  final IconData? icon;
  final Color? color;

  const CustomButton({
    super.key,
    required this.text,
    this.onTap,
    this.loading  = false,
    this.outlined = false,
    this.width,
    this.height   = 52,
    this.icon,
    this.color,
  });

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> {
  bool _hovered = false;
  bool _pressed = false;

  double get _opacity {
    if (widget.loading || widget.onTap == null) return 0.6;
    if (_pressed) return 0.78;
    if (_hovered) return 0.90;
    return 1.0;
  }

  @override
  Widget build(BuildContext context) {
    final bg = widget.color ?? AppColors.primary;

    return MouseRegion(
      cursor: widget.loading || widget.onTap == null
          ? SystemMouseCursors.basic
          : SystemMouseCursors.click,
      onEnter:  (_) => setState(() => _hovered = true),
      onExit:   (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.loading ? null : widget.onTap,
        onTapDown:   (_) => setState(() => _pressed = true),
        onTapUp:     (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 120),
          opacity: _opacity,
          child: widget.outlined ? _outlinedBody(bg) : _filledBody(bg),
        ),
      ),
    );
  }

  Widget _filledBody(Color bg) => Container(
        width: widget.width ?? double.infinity,
        height: widget.height.h,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: bg.withValues(alpha: 0.2),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: widget.loading
              ? SizedBox(
                  width: 22.w,
                  height: 22.w,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: AppColors.white))
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(widget.icon, size: 18.sp, color: AppColors.white),
                      8.horizontalSpace,
                    ],
                    Text(widget.text,
                        style: AppTextStyles.button
                            .copyWith(color: AppColors.white)),
                  ],
                ),
        ),
      );

  Widget _outlinedBody(Color bg) => Container(
        width: widget.width ?? double.infinity,
        height: widget.height.h,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: bg, width: 1.5),
        ),
        child: Center(
          child: widget.loading
              ? SizedBox(
                  width: 20.w,
                  height: 20.w,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.w, color: bg))
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(widget.icon, size: 18.sp, color: bg),
                      8.horizontalSpace,
                    ],
                    Text(widget.text,
                        style: AppTextStyles.button.copyWith(color: bg)),
                  ],
                ),
        ),
      );
}
