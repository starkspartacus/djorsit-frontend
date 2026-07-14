import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/neo.dart';

/// Champ de saisie néomorphique (inset), icône optionnelle à gauche.
class NeoTextField extends StatelessWidget {
  const NeoTextField({
    super.key,
    this.controller,
    this.hint,
    this.icon,
    this.keyboardType,
    this.prefixText,
    this.maxLines = 1,
    this.radius = 16,
    this.obscureText = false,
  });

  final TextEditingController? controller;
  final String? hint;
  final IconData? icon;
  final TextInputType? keyboardType;
  final String? prefixText;
  final int maxLines;
  final double radius;
  final bool obscureText;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: Neo.pressed(radius: radius),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        obscureText: obscureText,
        style: const TextStyle(
          color: AppColors.onSurface,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: AppColors.outline,
            fontWeight: FontWeight.w500,
          ),
          prefixIcon: icon != null
              ? Icon(icon, color: AppColors.outline, size: 22)
              : null,
          prefixText: prefixText,
          prefixStyle: const TextStyle(
            color: AppColors.onSurfaceVariant,
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: icon != null ? 8 : 18,
            vertical: maxLines > 1 ? 16 : 18,
          ),
        ),
      ),
    );
  }
}
