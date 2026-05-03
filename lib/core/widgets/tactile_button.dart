import 'package:flutter/material.dart';
import 'package:ecoquest/core/theme/app_colors.dart';
import 'package:ecoquest/core/theme/app_text.dart';

class TactileButton extends StatefulWidget {
  const TactileButton({
    super.key,
    required this.label,
    required this.onTap,
    this.backgroundColor,
    this.foregroundColor,
    this.icon,
    this.width,
  });

  final String label;
  final VoidCallback onTap;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final IconData? icon;
  final double? width;

  @override
  State<TactileButton> createState() => _TactileButtonState();
}

class _TactileButtonState extends State<TactileButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final bg = widget.backgroundColor ?? AppColors.primary;
    final fg = widget.foregroundColor ?? AppColors.onPrimary;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        width: widget.width,
        transform: _pressed
            ? Matrix4.translationValues(0, 3, 0)
            : Matrix4.translationValues(0, 0, 0),
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
            border: Border(
              bottom: BorderSide(
                color: AppColors.onPrimaryContainer,
                width: _pressed ? 0 : 3,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadowAmbient,
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(widget.label, style: AppText.bodyLg(color: fg)),
              if (widget.icon != null) ...[
                const SizedBox(width: 8),
                Icon(widget.icon, color: fg, size: 20),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
