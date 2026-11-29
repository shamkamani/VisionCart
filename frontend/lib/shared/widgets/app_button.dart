import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class AppButton extends StatefulWidget {
  final String text;
  final VoidCallback? onTap;
  final bool loading;
  final bool outlined;
  final double? width;
  final double height;
  final IconData? icon;
  final Color? backgroundColor;

  const AppButton({
    super.key,
    required this.text,
    this.onTap,
    this.loading        = false,
    this.outlined       = false,
    this.width,
    this.height         = 52,
    this.icon,
    this.backgroundColor,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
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
          child: widget.outlined ? _outlinedBody() : _filledBody(),
        ),
      ),
    );
  }

  Widget _filledBody() => Container(
        width: widget.width ?? double.infinity,
        height: widget.height.h,
        decoration: BoxDecoration(
          // Solid navy — no gradient, clean and modern
          color: widget.backgroundColor ?? AppColors.primary,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.18),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(child: _child(AppColors.white)),
      );

  Widget _outlinedBody() => Container(
        width: widget.width ?? double.infinity,
        height: widget.height.h,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: AppColors.primary, width: 1.5),
        ),
        child: Center(child: _child(AppColors.primary)),
      );

  Widget _child(Color color) {
    if (widget.loading) {
      return SizedBox(
        width: 22.w,
        height: 22.w,
        child: CircularProgressIndicator(strokeWidth: 2, color: color),
      );
    }
    if (widget.icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(widget.icon, size: 18.sp, color: color),
          8.horizontalSpace,
          Text(widget.text,
              style: AppTextStyles.button.copyWith(color: color)),
        ],
      );
    }
    return Text(widget.text,
        style: AppTextStyles.button.copyWith(color: color));
  }
}
