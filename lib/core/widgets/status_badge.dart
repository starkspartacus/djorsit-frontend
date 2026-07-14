import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

/// Badge de statut avec pastille optionnelle.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.background,
    this.foreground,
    this.dotColor,
    this.uppercase = true,
    this.pulse = false,
  });

  final String label;
  final Color? background;
  final Color? foreground;
  final Color? dotColor;
  final bool uppercase;
  final bool pulse;

  factory StatusBadge.primary(String label, {Color? dot}) => StatusBadge(
        label: label,
        background: AppColors.primaryFixed,
        foreground: AppColors.onPrimaryFixedVariant,
        dotColor: dot,
      );

  factory StatusBadge.tertiary(String label, {Color? dot}) => StatusBadge(
        label: label,
        background: AppColors.tertiaryFixed,
        foreground: AppColors.onTertiaryFixedVariant,
        dotColor: dot,
      );

  factory StatusBadge.neutral(String label, {Color? dot}) => StatusBadge(
        label: label,
        background: AppColors.surfaceContainerHighest,
        foreground: AppColors.onSurfaceVariant,
        dotColor: dot,
      );

  factory StatusBadge.success(String label) => StatusBadge(
        label: label,
        background: AppColors.successContainer,
        foreground: AppColors.success,
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dotColor != null ? 12 : 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: background ?? AppColors.primaryFixed,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dotColor != null) ...[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            uppercase ? label.toUpperCase() : label,
            style: TextStyle(
              color: foreground ?? AppColors.onPrimaryFixedVariant,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
