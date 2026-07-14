import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/widgets/offline_banner.dart';
import '../data/providers/app_providers.dart';
import '../data/providers/intervention_providers.dart';
import '../offline/offline_providers.dart';
import 'router.dart';
import 'theme/app_theme.dart';

class DjorsitApp extends ConsumerStatefulWidget {
  const DjorsitApp({super.key});

  @override
  ConsumerState<DjorsitApp> createState() => _DjorsitAppState();
}

class _DjorsitAppState extends ConsumerState<DjorsitApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      registerOfflineSyncInvalidator(() {
        ref.invalidate(bookingsProvider);
        ref.invalidate(notificationsProvider);
        ref.invalidate(invoicesProvider);
        ref.invalidate(quotesProvider);
        ref.invalidate(interventionsProvider);
        ref.invalidate(catalogCategoriesProvider);
        ref.invalidate(referralDashboardProvider);
        ref.invalidate(addressesCountProvider);
        ref.invalidate(bookingStatsProvider);
        ref.invalidate(activeInterventionProvider);
        ref.invalidate(pendingSyncCountProvider);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'DjorsiT',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) {
        return Column(
          children: [
            const OfflineBanner(),
            Expanded(child: child ?? const SizedBox.shrink()),
          ],
        );
      },
    );
  }
}
