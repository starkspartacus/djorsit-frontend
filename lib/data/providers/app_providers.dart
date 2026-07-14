import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../api/api.dart';
import '../../features/auth/auth_controller.dart';
import '../models.dart';
import '../paginated.dart';

/// Catégories du catalogue (endpoint public).
final catalogCategoriesProvider =
    FutureProvider.autoDispose<List<ServiceCategory>>((ref) async {
  ref.watch(authControllerProvider.select((s) => s.status));
  final raw = await ref.read(catalogApiProvider).categories();
  final list = raw
      .map((e) => ServiceCategory.fromApi(Map<String, dynamic>.from(e as Map)))
      .toList();
  return [
    for (var i = 0; i < list.length; i++)
      ServiceCategory(
        id: list[i].id,
        name: list[i].name,
        subtitle: list[i].subtitle,
        icon: list[i].icon,
        iconKey: list[i].iconKey,
        large: i == 0,
        accentTertiary: i == 2,
      ),
  ];
});

/// Réservations de l'utilisateur connecté.
final bookingsProvider = FutureProvider.autoDispose<List<Booking>>((ref) async {
  ref.watch(authControllerProvider.select((s) => s.status));
  final raw = await ref.read(bookingsApiProvider).list(query: {'limit': 20});
  final page = Paginated.fromJson(raw, Booking.fromApi);
  return page.items;
});

/// Notifications de l'utilisateur.
final notificationsProvider =
    AsyncNotifierProvider.autoDispose<NotificationsNotifier, List<AppNotification>>(
  NotificationsNotifier.new,
);

class NotificationsNotifier extends AsyncNotifier<List<AppNotification>> {
  @override
  Future<List<AppNotification>> build() async => _load();

  Future<List<AppNotification>> _load() async {
    final raw =
        await ref.read(notificationsApiProvider).list(query: {'limit': 30});
    final page = Paginated.fromJson(raw, AppNotification.fromApi);
    return page.items;
  }

  Future<void> refreshList() async {
    state = const AsyncLoading();
    state = AsyncData(await _load());
  }

  Future<void> markAllAsRead() async {
    await ref.read(notificationsApiProvider).markAllAsRead();
    await refreshList();
  }
}

/// Tableau de bord parrainage.
final referralDashboardProvider =
    FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
  ref.watch(authControllerProvider.select((s) => s.user?.id));
  return ref.read(referralsApiProvider).me();
});

/// Factures + résumé paiements.
final invoicesProvider = FutureProvider.autoDispose<InvoicesBundle>((ref) async {
  ref.watch(authControllerProvider.select((s) => s.status));
  final api = ref.read(invoicesApiProvider);
  final results = await Future.wait([
    api.list(query: {'limit': 30}),
    api.summary(),
  ]);
  final page = Paginated.fromJson(results[0], Invoice.fromApi);
  final summary = Map<String, dynamic>.from(results[1] as Map);
  return InvoicesBundle(
    invoices: page.items,
    paidTotal: ((summary['paid'] ?? 0) as num).toInt(),
    pendingTotal: ((summary['pending'] ?? 0) as num).toInt(),
  );
});

class InvoicesBundle {
  const InvoicesBundle({
    required this.invoices,
    required this.paidTotal,
    required this.pendingTotal,
  });

  final List<Invoice> invoices;
  final int paidTotal;
  final int pendingTotal;
}

/// Devis (client ou pro).
final quotesProvider = FutureProvider.autoDispose<List<Quote>>((ref) async {
  ref.watch(authControllerProvider.select((s) => s.status));
  final raw = await ref.read(quotesApiProvider).list(query: {'limit': 30});
  final page = Paginated.fromJson(raw, Quote.fromApi);
  return page.items;
});

/// Interventions (planning pro).
final interventionsProvider =
    FutureProvider.autoDispose<List<Intervention>>((ref) async {
  ref.watch(authControllerProvider.select((s) => s.status));
  final raw =
      await ref.read(interventionsApiProvider).list(query: {'limit': 30});
  final page = Paginated.fromJson(raw, Intervention.fromApi);
  return page.items;
});

/// Adresses enregistrées (compteur profil).
final addressesCountProvider = FutureProvider.autoDispose<int>((ref) async {
  ref.watch(authControllerProvider.select((s) => s.status));
  final raw = await ref.read(addressesApiProvider).list();
  return raw.length;
});

/// Statistiques réservations (tableau de bord pro simplifié).
final bookingStatsProvider =
    FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
  ref.watch(authControllerProvider.select((s) => s.status));
  return ref.read(bookingsApiProvider).stats();
});
