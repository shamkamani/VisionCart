import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_colors.dart';

class ColorSelector extends StatefulWidget {
  final List<Color> colors;
  final ValueChanged<Color> onSelected;
  const ColorSelector({super.key, required this.colors, required this.onSelected});

  @override
  State<ColorSelector> createState() => _ColorSelectorState();
}

class _ColorSelectorState extends State<ColorSelector> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10.w,
      children: List.generate(widget.colors.length, (i) {
        final isSelected = _selected == i;
        return GestureDetector(
          onTap: () {
            setState(() => _selected = i);
            widget.onSelected(widget.colors[i]);
          },
          child: Container(
            width: 32.w, height: 32.w,
            decoration: BoxDecoration(
              color: widget.colors[i],
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? AppColors.primary : Colors.transparent,
                width: 2.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: widget.colors[i].withOpacity(0.4),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: isSelected
                ? Icon(Icons.check_rounded,
                    size: 16.sp,
                    color: widget.colors[i].computeLuminance() > 0.5
                        ? Colors.black
                        : Colors.white)
                : null,
          ),
        );
      }),
    );
  }
}