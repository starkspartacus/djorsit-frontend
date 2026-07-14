import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../app/theme/app_colors.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/neo_container.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models.dart';
import '../../data/providers/app_providers.dart';

/// Onglet Réservations : accès rapides + réservations en cours.
class ReservationsScreen extends ConsumerWidget {
  const ReservationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(bookingsProvider);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          const TitleTopBar(title: 'Mes Réservations', showBack: false),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _QuickAction(
                  icon: Symbols.add_circle,
                  label: 'Nouvelle\nréservation',
                  onTap: () => context.push('/diagnostic'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _QuickAction(
                  icon: Symbols.receipt_long,
                  label: 'Mes\nfactures',
                  onTap: () => context.push('/invoices'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _QuickAction(
                  icon: Symbols.forum,
                  label: 'Mes\ndevis',
                  onTap: () => context.push('/quote/negotiation'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          const SectionHeader(title: 'En cours & à venir'),
          const SizedBox(height: 12),
          bookings.when(
            data: (items) {
              if (items.isEmpty) {
                return const Text(
                  'Aucune réservation active.',
                  style: TextStyle(color: AppColors.onSurfaceVariant),
                );
              }
              return Column(
                children: [
                  for (final b in items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _ReservationTile(booking: b),
                    ),
                ],
              );
            },
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            ),
            error: (_, __) => TextButton(
              onPressed: () => ref.invalidate(bookingsProvider),
              child: const Text('Réessayer'),
            ),
          ),
        ]
            .animate(interval: 60.ms)
            .fadeIn(duration: 280.ms)
            .moveY(begin: 10, end: 0),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return NeoTappable(
      radius: 20,
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
      onTap: onTap,
      child: Column(
        children: [
          NeoIconBadge(icon: icon, size: 44, round: true),
          const SizedBox(height: 10),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.onSurface,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReservationTile extends StatelessWidget {
  const _ReservationTile({required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return NeoTappable(
      radius: 20,
      padding: const EdgeInsets.all(18),
      onTap: () => context.push('/intervention'),
      child: Row(
        children: [
          NeoIconBadge(icon: booking.icon, size: 52, radius: 16),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.title,
                  style: const TextStyle(
                    color: AppColors.onSurface,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  booking.dateLabel,
                  style: const TextStyle(
                    color: AppColors.onSurfaceVariant,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          booking.status == BookingStatus.enCours
              ? StatusBadge.tertiary(booking.status.label)
              : StatusBadge.primary(booking.status.label),
        ],
      ),
    );
  }
}
