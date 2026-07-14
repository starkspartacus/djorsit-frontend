import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/models.dart';
import '../features/auth/auth_controller.dart';
import '../features/auth/onboarding_screen.dart';
import '../features/auth/splash_screen.dart';
import '../features/booking/agenda_screen.dart';
import '../features/booking/diagnostic_screen.dart';
import '../features/booking/reservations_screen.dart';
import '../features/home/home_screen.dart';
import '../features/intervention/intervention_tracking_screen.dart';
import '../features/invoices/invoices_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/payment/payment_confirmation_screen.dart';
import '../features/payment/payment_success_screen.dart';
import '../features/pro/pro_dashboard_screen.dart';
import '../features/pro/pro_performance_screen.dart';
import '../features/pro/pro_planning_screen.dart';
import '../features/pro/pro_quotes_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/quotes/quote_negotiation_screen.dart';
import '../features/referral/referral_screen.dart';
import 'shell/client_shell.dart';

final _rootKey = GlobalKey<NavigatorState>();
final _clientShellKey = GlobalKey<NavigatorState>();
final _proShellKey = GlobalKey<NavigatorState>();

/// Transition douce (fondu + léger glissement) pour les pages hors shell.
CustomTransitionPage<void> _fade(Widget child, GoRouterState state) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 260),
    transitionsBuilder: (context, animation, secondary, child) {
      return FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, 0.02), end: Offset.zero)
              .animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
          child: child,
        ),
      );
    },
  );
}

/// Routeur applicatif avec garde de session basée sur [authControllerProvider].
final routerProvider = Provider<GoRouter>((ref) {
  // Notifie go_router à chaque changement de statut de session.
  final refresh = ValueNotifier<AuthStatus>(
    ref.read(authControllerProvider).status,
  );
  ref.listen(authControllerProvider, (previous, next) {
    refresh.value = next.status;
  });
  ref.onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final loc = state.matchedLocation;
      final atSplash = loc == '/splash';
      final atOnboarding = loc == '/onboarding';

      // Session en cours de restauration : on reste sur le splash.
      if (auth.status == AuthStatus.unknown) {
        return atSplash ? null : '/splash';
      }

      if (!auth.isAuthenticated) {
        return atOnboarding ? null : '/onboarding';
      }

      // Authentifié : on quitte splash/onboarding vers l'accueil du bon rôle.
      final home = auth.user!.role == UserRole.pro ? '/pro' : '/home';
      if (atSplash || atOnboarding) return home;
      return null;
    },
    routes: [
    GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
    GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),

    // ----- Shell client -----
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => ClientShell(navigationShell: shell),
      branches: [
        StatefulShellBranch(
          navigatorKey: _clientShellKey,
          routes: [GoRoute(path: '/home', builder: (_, __) => const HomeScreen())],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: '/reservations', builder: (_, __) => const ReservationsScreen())],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: '/calendar', builder: (_, __) => const AgendaScreen())],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen())],
        ),
      ],
    ),

    // ----- Shell professionnel -----
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => ProShell(navigationShell: shell),
      branches: [
        StatefulShellBranch(
          navigatorKey: _proShellKey,
          routes: [GoRoute(path: '/pro', builder: (_, __) => const ProDashboardScreen())],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: '/pro/quotes', builder: (_, __) => const ProQuotesScreen())],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: '/pro/planning', builder: (_, __) => const ProPlanningScreen())],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: '/pro/performance', builder: (_, __) => const ProPerformanceScreen())],
        ),
      ],
    ),

    // ----- Pages hors shell -----
    GoRoute(path: '/notifications', parentNavigatorKey: _rootKey, pageBuilder: (c, s) => _fade(const NotificationsScreen(), s)),
    GoRoute(path: '/referral', parentNavigatorKey: _rootKey, pageBuilder: (c, s) => _fade(const ReferralScreen(), s)),
    GoRoute(path: '/invoices', parentNavigatorKey: _rootKey, pageBuilder: (c, s) => _fade(const InvoicesScreen(), s)),
    GoRoute(path: '/diagnostic', parentNavigatorKey: _rootKey, pageBuilder: (c, s) => _fade(const DiagnosticScreen(), s)),
    GoRoute(path: '/booking/agenda', parentNavigatorKey: _rootKey, pageBuilder: (c, s) => _fade(const AgendaScreen(embedded: false), s)),
    GoRoute(path: '/quote/negotiation', parentNavigatorKey: _rootKey, pageBuilder: (c, s) => _fade(const QuoteNegotiationScreen(), s)),
    GoRoute(path: '/intervention', parentNavigatorKey: _rootKey, pageBuilder: (c, s) => _fade(const InterventionTrackingScreen(), s)),
    GoRoute(path: '/payment/confirm', parentNavigatorKey: _rootKey, pageBuilder: (c, s) => _fade(const PaymentConfirmationScreen(), s)),
    GoRoute(path: '/payment/success', parentNavigatorKey: _rootKey, pageBuilder: (c, s) => _fade(const PaymentSuccessScreen(), s)),
    ],
  );
});
