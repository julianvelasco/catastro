import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class SiscatButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final Color? color;
  final bool primary;
  final bool decorative;
  final IconData? icon;

  const SiscatButton({
    Key? key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.color,
    this.primary = true,
    this.decorative = false,
    this.icon,
  }) : super(key: key);

  factory SiscatButton.primary({
    Key? key,
    required String text,
    VoidCallback? onPressed,
    bool loading = false,
    Color? color,
    IconData? icon,
  }) {
    return SiscatButton(
      key: key,
      label: text,
      onPressed: onPressed,
      loading: loading,
      color: color,
      primary: true,
      icon: icon,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = color ?? (primary ? AppColors.primary : Colors.grey);
    return ElevatedButton(
      onPressed: loading == true ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: bgColor,
        foregroundColor: Colors.white,
        disabledBackgroundColor: bgColor.withValues(alpha: 0.5),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
      child: loading
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: Colors.white))
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18),
                  const SizedBox(width: 8),
                ],
                Text(label),
              ],
            ),
    );
  }
}
