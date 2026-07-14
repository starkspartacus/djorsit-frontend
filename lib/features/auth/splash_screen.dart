import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../app/theme/app_colors.dart';
import '../../core/widgets/brand_logo.dart';

/// Écran d'accueil affiché pendant la restauration de la session.
/// La navigation est gérée par le `redirect` du routeur (voir router.dart).
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BrandLogo(size: 168)
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .scale(
                  duration: 1400.ms,
                  begin: const Offset(1, 1),
                  end: const Offset(1.04, 1.04),
                  curve: Curves.easeInOut,
                ),
            const SizedBox(height: 16),
            Text(
              'La propreté à portée de main.',
              style: TextStyle(
                color: AppColors.onSurfaceVariant,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 36),
            const SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(
                strokeWidth: 2.6,
                color: AppColors.primary,
              ),
            ).animate().fadeIn(delay: 400.ms),
          ],
        ),
      ),
    );
  }
}
