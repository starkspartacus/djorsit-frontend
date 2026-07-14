import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/neo.dart';
import 'neo_button.dart';

/// Barre supérieure "salutation" (avatar + nom + cloche notifications).
class GreetingTopBar extends StatelessWidget {
  const GreetingTopBar({
    super.key,
    required this.name,
    this.overline = 'DjorsiT',
    this.onNotifications,
    this.onAvatar,
  });

  final String name;
  final String overline;
  final VoidCallback? onNotifications;
  final VoidCallback? onAvatar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: onAvatar,
            child: const _Avatar(size: 48),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  overline.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.primaryFixedDim,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                  ),
                ),
                Text(
                  'Salut, $name !',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          NeoIconButton(
            icon: Symbols.notifications,
            iconColor: AppColors.onSurface,
            onTap: onNotifications ?? () => context.push('/notifications'),
          ),
        ],
      ),
    );
  }
}

/// Barre supérieure "titre + retour" centrée.
class TitleTopBar extends StatelessWidget {
  const TitleTopBar({
    super.key,
    required this.title,
    this.onBack,
    this.trailing,
    this.showBack = true,
    this.titleColor = AppColors.onSurface,
  });

  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;
  final bool showBack;
  final Color titleColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
      child: Row(
        children: [
          if (showBack)
            NeoIconButton(
              icon: Symbols.arrow_back,
              iconColor: AppColors.primary,
              size: 44,
              onTap: onBack ?? () => _pop(context),
            )
          else
            const SizedBox(width: 44),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: titleColor,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          trailing ?? const SizedBox(width: 44),
        ],
      ),
    );
  }

  void _pop(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({this.size = 48});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: Neo.raised(radius: size / 2).copyWith(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryContainer, AppColors.tertiary],
        ),
      ),
      alignment: Alignment.center,
      child: Icon(Symbols.person, color: Colors.white, size: size * 0.55, fill: 1),
    );
  }
}
