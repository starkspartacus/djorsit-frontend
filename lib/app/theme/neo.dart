import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Fabrique de décorations néomorphiques (Soft UI) réutilisables.
///
/// - [raised] : élément extrudé de la surface (ombre sombre bas-droite,
///   highlight clair haut-gauche).
/// - [pressed] : élément enfoncé (ombres internes) — utilisé pour les champs,
///   les pistes et les états actifs.
class Neo {
  Neo._();

  static const Color _base = AppColors.background;

  /// Surface surélevée.
  static BoxDecoration raised({
    double radius = 20,
    Color? color,
    double intensity = 1,
  }) {
    return BoxDecoration(
      color: color ?? _base,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.08 * intensity),
          offset: Offset(6 * intensity, 6 * intensity),
          blurRadius: 12 * intensity,
        ),
        BoxShadow(
          color: Colors.white.withValues(alpha: 0.65 * intensity),
          offset: Offset(-6 * intensity, -6 * intensity),
          blurRadius: 12 * intensity,
        ),
      ],
    );
  }

  /// Surface surélevée plus marquée (survol / mise en avant).
  static BoxDecoration raisedStrong({double radius = 24, Color? color}) {
    return BoxDecoration(
      color: color ?? _base,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.10),
          offset: const Offset(8, 8),
          blurRadius: 16,
        ),
        BoxShadow(
          color: Colors.white.withValues(alpha: 0.70),
          offset: const Offset(-8, -8),
          blurRadius: 16,
        ),
      ],
    );
  }

  /// Surface enfoncée (inset). Flutter ne supporte pas nativement les ombres
  /// internes : on les simule via un gradient doux + [InnerShadow] au besoin.
  static BoxDecoration pressed({
    double radius = 16,
    Color? color,
    Color? borderColor,
  }) {
    return BoxDecoration(
      color: color ?? _base,
      borderRadius: BorderRadius.circular(radius),
      border: borderColor != null
          ? Border.all(color: borderColor, width: 2)
          : null,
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
          offset: Offset(3, 3),
          blurRadius: 6,
          spreadRadius: -2,
        ),
      ],
    );
  }

  /// Bordure haute épaisse "chunky" (style Duolingo) pour les CTA pleins.
  static BoxDecoration chunkyPrimary({double radius = 18}) {
    return BoxDecoration(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(radius),
      border: const Border(
        bottom: BorderSide(color: AppColors.primaryDark, width: 4),
      ),
      boxShadow: [
        BoxShadow(
          color: AppColors.primary.withValues(alpha: 0.35),
          offset: const Offset(0, 6),
          blurRadius: 16,
        ),
      ],
    );
  }
}
