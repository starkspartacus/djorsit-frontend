import 'package:flutter/material.dart';

/// Palette DjorsiT — issue de la maquette (néomorphique / Soft UI).
/// Toutes les surfaces partagent la même couleur : la profondeur vient
/// uniquement des ombres claires/sombres.
class AppColors {
  AppColors._();

  // Surfaces
  static const Color background = Color(0xFFE8EAF0);
  static const Color surface = Color(0xFFE8EAF0);
  static const Color surfaceBright = Color(0xFFEDEEF4);
  static const Color surfaceContainer = Color(0xFFE2E4EA);
  static const Color surfaceContainerLow = Color(0xFFE5E7ED);
  static const Color surfaceContainerLowest = Color(0xFFF0F2F8);
  static const Color surfaceContainerHigh = Color(0xFFDCDEE4);
  static const Color surfaceContainerHighest = Color(0xFFD6D8DE);
  static const Color surfaceDim = Color(0xFFD4D6DC);
  static const Color surfaceVariant = Color(0xFFDCDEE4);

  // Textes
  static const Color onSurface = Color(0xFF2E3040);
  static const Color onSurfaceVariant = Color(0xFF585A68);
  static const Color onBackground = Color(0xFF2E3040);

  // Primaire (indigo)
  static const Color primary = Color(0xFF6366F1);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFF818CF8);
  static const Color primaryFixed = Color(0xFFE0E2FF);
  static const Color primaryFixedDim = Color(0xFFA5B4FC);
  static const Color onPrimaryFixed = Color(0xFF1E1B4B);
  static const Color onPrimaryFixedVariant = Color(0xFF4338CA);
  static const Color primaryDark = Color(0xFF4F46E5);

  // Tertiaire (violet)
  static const Color tertiary = Color(0xFF7C3AED);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFFA78BFA);
  static const Color tertiaryFixed = Color(0xFFEDE9FE);
  static const Color tertiaryFixedDim = Color(0xFFC4B5FD);
  static const Color onTertiaryFixed = Color(0xFF2E1065);
  static const Color onTertiaryFixedVariant = Color(0xFF5B21B6);

  // Secondaire
  static const Color secondary = Color(0xFF6C6E7E);
  static const Color secondaryFixed = Color(0xFFD8DAE6);

  // Contours
  static const Color outline = Color(0xFF8A8C9A);
  static const Color outlineVariant = Color(0xFFD0D2DC);

  // Sémantique
  static const Color error = Color(0xFFDC2626);
  static const Color errorContainer = Color(0xFFFEE2E2);
  static const Color onErrorContainer = Color(0xFF991B1B);
  static const Color success = Color(0xFF047857);
  static const Color successContainer = Color(0xFFD1FAE5);
  static const Color warning = Color(0xFFB45309);

  // Ombres néomorphiques
  static const Color shadowDark = Color(0x14000000); // rgba(0,0,0,0.08)
  static const Color shadowLight = Color(0x99FFFFFF); // rgba(255,255,255,0.6)
  static const Color shadowDarkInset = Color(0x0F000000); // rgba(0,0,0,0.06)
  static const Color shadowLightInset = Color(0x80FFFFFF); // rgba(255,255,255,0.5)
}
