import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

/// En-tête de section avec titre et action optionnelle ("Voir tout").
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.uppercase = false,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool uppercase;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, right: 4, bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            uppercase ? title.toUpperCase() : title,
            style: TextStyle(
              color: uppercase ? AppColors.onSurfaceVariant : AppColors.onSurface,
              fontSize: uppercase ? 12 : 17,
              fontWeight: uppercase ? FontWeight.w700 : FontWeight.w600,
              letterSpacing: uppercase ? 1 : 0,
            ),
          ),
          if (actionLabel != null)
            GestureDetector(
              onTap: onAction,
              child: Text(
                actionLabel!,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Icône néomorphique enfoncée (carré/rond) — motif récurrent de la maquette.
class NeoIconBadge extends StatelessWidget {
  const NeoIconBadge({
    super.key,
    required this.icon,
    this.color = AppColors.primary,
    this.size = 48,
    this.radius = 14,
    this.round = false,
    this.fill = 1,
    this.iconSize,
  });

  final IconData icon;
  final Color color;
  final double size;
  final double radius;
  final bool round;
  final double fill;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(round ? size / 2 : radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.black.withValues(alpha: 0.05),
            Colors.white.withValues(alpha: 0.35),
          ],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            offset: Offset(2, 2),
            blurRadius: 5,
            spreadRadius: -1,
          ),
        ],
      ),
      child: Icon(icon, color: color, size: iconSize ?? size * 0.5, fill: fill),
    );
  }
}
