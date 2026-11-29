import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class PasswordStrengthIndicator extends StatelessWidget {
  final String password;
  const PasswordStrengthIndicator({super.key, required this.password});

  int get _strength {
    int s = 0;
    if (password.length >= 8) s++;
    if (password.contains(RegExp(r'[A-Z]'))) s++;
    if (password.contains(RegExp(r'[0-9]'))) s++;
    if (password.contains(RegExp(r'[@$!%*?&#]'))) s++;
    return s;
  }

  Color get _color {
    final s = _strength;
    if (s <= 1) return AppColors.error;
    if (s == 2) return AppColors.warning;
    if (s == 3) return Colors.lightGreen;
    return AppColors.success;
  }

  String get _label {
    final s = _strength;
    if (s <= 1) return 'Weak';
    if (s == 2) return 'Fair';
    if (s == 3) return 'Good';
    return 'Strong';
  }

  @override
  Widget build(BuildContext context) {
    if (password.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        4.verticalSpace,
        Row(
          children: List.generate(4, (i) {
            return Expanded(
              child: Container(
                height: 4.h,
                margin: EdgeInsets.only(right: i < 3 ? 4.w : 0),
                decoration: BoxDecoration(
                  color: i < _strength ? _color : AppColors.border,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            );
          }),
        ),
        4.verticalSpace,
        Text(_label,
            style: AppTextStyles.caption.copyWith(color: _color)),
      ],
    );
  }
}