import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/neo.dart';

/// Bouton icône rond néomorphique.
class NeoIconButton extends StatefulWidget {
  const NeoIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.size = 48,
    this.iconColor = AppColors.onSurface,
    this.fill = 0,
    this.radius = 16,
    this.round = false,
    this.iconSize,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final Color iconColor;
  final double fill;
  final double radius;
  final bool round;
  final double? iconSize;

  @override
  State<NeoIconButton> createState() => _NeoIconButtonState();
}

class _NeoIconButtonState extends State<NeoIconButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final r = widget.round ? widget.size / 2 : widget.radius;
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        width: widget.size,
        height: widget.size,
        alignment: Alignment.center,
        decoration: _down ? Neo.pressed(radius: r) : Neo.raised(radius: r),
        child: Icon(
          widget.icon,
          color: widget.iconColor,
          size: widget.iconSize ?? widget.size * 0.46,
          fill: widget.fill,
        ),
      ),
    );
  }
}

/// CTA principal plein (style Duolingo "chunky").
class NeoPrimaryButton extends StatefulWidget {
  const NeoPrimaryButton({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.iconFill = 1,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final double iconFill;
  final bool expanded;

  @override
  State<NeoPrimaryButton> createState() => _NeoPrimaryButtonState();
}

class _NeoPrimaryButtonState extends State<NeoPrimaryButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final content = Row(
      mainAxisSize: widget.expanded ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            color: AppColors.onPrimary,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (widget.icon != null) ...[
          const SizedBox(width: 10),
          Icon(widget.icon, color: AppColors.onPrimary, size: 22, fill: widget.iconFill),
        ],
      ],
    );

    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        transform: Matrix4.translationValues(0, _down ? 3 : 0, 0),
        padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 24),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(18),
          border: Border(
            bottom: BorderSide(
              color: AppColors.primaryDark,
              width: _down ? 0 : 4,
            ),
          ),
          boxShadow: _down
              ? []
              : [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.30),
                    offset: const Offset(0, 6),
                    blurRadius: 16,
                  ),
                ],
        ),
        child: content,
      ),
    );
  }
}

/// Bouton secondaire néomorphique (surface, texte coloré).
class NeoTextButton extends StatefulWidget {
  const NeoTextButton({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.color = AppColors.primary,
    this.expanded = true,
    this.iconFill = 0,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color color;
  final bool expanded;
  final double iconFill;

  @override
  State<NeoTextButton> createState() => _NeoTextButtonState();
}

class _NeoTextButtonState extends State<NeoTextButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
        decoration: _down ? Neo.pressed(radius: 16) : Neo.raised(radius: 16),
        child: Row(
          mainAxisSize: widget.expanded ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.icon != null) ...[
              Icon(widget.icon, color: widget.color, size: 20, fill: widget.iconFill),
              const SizedBox(width: 8),
            ],
            Text(
              widget.label,
              style: TextStyle(
                color: widget.color,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Petit chip néomorphique (filtre / tag).
class NeoChip extends StatelessWidget {
  const NeoChip({
    super.key,
    required this.label,
    this.icon = Symbols.add,
    this.selected = false,
    this.onTap,
    this.showIcon = false,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback? onTap;
  final bool showIcon;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: selected
            ? Neo.pressed(radius: 999)
            : Neo.raised(radius: 999, intensity: 0.7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showIcon) ...[
              Icon(icon, size: 16, color: AppColors.primary),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                color: selected ? AppColors.primary : AppColors.onSurfaceVariant,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
