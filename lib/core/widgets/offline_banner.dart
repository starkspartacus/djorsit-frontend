import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../app/theme/app_colors.dart';
import '../../offline/offline_providers.dart';

/// Bannière affichée en mode hors ligne ou sync en attente.
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(connectivityProvider).maybeWhen(
          data: (v) => v,
          orElse: () => true,
        );
    final pending = ref.watch(pendingSyncCountProvider).maybeWhen(
          data: (c) => c,
          orElse: () => 0,
        );

    if (online && pending == 0) return const SizedBox.shrink();

    final offline = !online;
    final label = offline
        ? (pending > 0
            ? 'Hors ligne · $pending action(s) en attente'
            : 'Mode hors ligne — données locales')
        : '$pending action(s) à synchroniser';

    return Material(
      color: offline ? AppColors.tertiaryFixed : AppColors.primaryFixed,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Icon(
                offline ? Symbols.cloud_off : Symbols.sync,
                size: 18,
                color: offline
                    ? AppColors.onTertiaryFixedVariant
                    : AppColors.onPrimaryFixedVariant,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: offline
                        ? AppColors.onTertiaryFixedVariant
                        : AppColors.onPrimaryFixedVariant,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (!offline && pending > 0)
                TextButton(
                  onPressed: () => ref.read(syncNowProvider)(),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.onPrimaryFixedVariant,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Sync',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
