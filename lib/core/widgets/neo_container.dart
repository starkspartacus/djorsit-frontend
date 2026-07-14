import 'package:flutter/material.dart';

import '../../app/theme/neo.dart';

/// Conteneur néomorphique de base.
class NeoContainer extends StatelessWidget {
  const NeoContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.radius = 20,
    this.pressed = false,
    this.color,
    this.width,
    this.height,
    this.margin,
    this.alignment,
    this.borderColor,
    this.intensity = 1,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool pressed;
  final Color? color;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? margin;
  final AlignmentGeometry? alignment;
  final Color? borderColor;
  final double intensity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      padding: padding,
      alignment: alignment,
      decoration: pressed
          ? Neo.pressed(radius: radius, color: color, borderColor: borderColor)
          : Neo.raised(radius: radius, color: color, intensity: intensity),
      child: child,
    );
  }
}

/// Conteneur néomorphique cliquable avec effet d'enfoncement au tap.
class NeoTappable extends StatefulWidget {
  const NeoTappable({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(20),
    this.radius = 20,
    this.color,
    this.width,
    this.height,
    this.alignment,
    this.selected = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;
  final double? width;
  final double? height;
  final AlignmentGeometry? alignment;
  final bool selected;

  @override
  State<NeoTappable> createState() => _NeoTappableState();
}

class _NeoTappableState extends State<NeoTappable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final isInset = _down || widget.selected;
    return GestureDetector(
      onTapDown: widget.onTap == null ? null : (_) => setState(() => _down = true),
      onTapUp: widget.onTap == null ? null : (_) => setState(() => _down = false),
      onTapCancel: widget.onTap == null ? null : () => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.98 : 1,
        duration: const Duration(milliseconds: 120),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: widget.width,
          height: widget.height,
          padding: widget.padding,
          alignment: widget.alignment,
          decoration: isInset
              ? Neo.pressed(radius: widget.radius, color: widget.color)
              : Neo.raised(radius: widget.radius, color: widget.color),
          child: widget.child,
        ),
      ),
    );
  }
}
