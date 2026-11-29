import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// A tappable text link with hand cursor + darkening on hover/press.
class AppLink extends StatefulWidget {
  final String text;
  final VoidCallback onTap;
  final TextStyle? style;

  const AppLink({
    super.key,
    required this.text,
    required this.onTap,
    this.style,
  });

  @override
  State<AppLink> createState() => _AppLinkState();
}

class _AppLinkState extends State<AppLink> {
  bool _hovered  = false;
  bool _pressed  = false;

  @override
  Widget build(BuildContext context) {
    final base = widget.style ??
        AppTextStyles.labelLarge.copyWith(color: AppColors.primary);

    final color = (_pressed || _hovered)
        ? (base.color ?? AppColors.primary).withOpacity(0.5)
        : (base.color ?? AppColors.primary);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter:  (_) => setState(() => _hovered = true),
      onExit:   (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp:   (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 120),
          style: base.copyWith(color: color),
          child: Text(widget.text),
        ),
      ),
    );
  }
}