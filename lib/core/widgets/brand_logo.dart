import 'package:flutter/material.dart';

/// Logo officiel DjorsiT (mascotte + typographie) utilisé dans toute l'app.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 128});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
    );
  }
}
