import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/neo.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/neo_container.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models.dart';
import '../../data/providers/app_providers.dart';
import '../auth/auth_controller.dart';
import '../booking/booking_flow_controller.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final categories = ref.watch(catalogCategoriesProvider);
    final bookings = ref.watch(bookingsProvider);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          GreetingTopBar(name: user?.firstName ?? 'Client'),
          const SizedBox(height: 20),
          _SearchBar(),
          const SizedBox(height: 28),
          const SectionHeader(title: 'Services DjorsiT'),
          const SizedBox(height: 12),
          categories.when(
            data: (items) => items.isEmpty
                ? const _EmptyHint('Aucun service disponible pour le moment.')
                : _ServicesGrid(
                    categories: items,
                    onCategoryTap: (cat) {
                      ref.read(bookingFlowProvider.notifier).setService(
                            serviceName: cat.name,
                            serviceId: cat.id,
                            categoryName: cat.name,
                            icon: cat.iconKey,
                          );
                      context.push('/diagnostic');
                    },
                  ),
            loading: () => const _InlineLoader(),
            error: (_, __) => const _EmptyHint('Impossible de charger les services.'),
          ),
          const SizedBox(height: 28),
          SectionHeader(
            title: 'Réservations DjorsiT',
            actionLabel: 'Voir tout',
            onAction: () => context.go('/reservations'),
          ),
          const SizedBox(height: 12),
          bookings.when(
            data: (items) {
              if (items.isEmpty) {
                return const _EmptyHint('Aucune réservation pour le moment.');
              }
              return Column(
                children: [
                  for (final b in items.take(3))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _BookingCard(booking: b),
                    ),
                ],
              );
            },
            loading: () => const _InlineLoader(),
            error: (_, __) => const _EmptyHint('Impossible de charger les réservations.'),
          ),
        ]
            .animate(interval: 60.ms)
            .fadeIn(duration: 300.ms)
            .moveY(begin: 12, end: 0),
      ),
    );
  }
}

class _InlineLoader extends StatelessWidget {
  const _InlineLoader();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(strokeWidth: 2.6, color: AppColors.primary),
        ),
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.onSurfaceVariant,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: Neo.pressed(radius: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: const [
          Icon(Symbols.search, color: AppColors.onSurfaceVariant),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Que voulez-vous nettoyer ?',
              style: TextStyle(
                color: AppColors.onSurfaceVariant,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ServicesGrid extends StatelessWidget {
  const _ServicesGrid({required this.categories, required this.onCategoryTap});
  final List<ServiceCategory> categories;
  final void Function(ServiceCategory cat) onCategoryTap;

  @override
  Widget build(BuildContext context) {
    final large = categories.first;
    final small = categories.length > 1
        ? categories.skip(1).take(2).toList()
        : <ServiceCategory>[];
    return Column(
      children: [
        _LargeServiceCard(category: large, onTap: () => onCategoryTap(large)),
        if (small.isNotEmpty) ...[
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _SmallServiceCard(category: small[0], onTap: () => onCategoryTap(small[0]))),
              if (small.length > 1) ...[
                const SizedBox(width: 16),
                Expanded(child: _SmallServiceCard(category: small[1], onTap: () => onCategoryTap(small[1]))),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _LargeServiceCard extends StatelessWidget {
  const _LargeServiceCard({required this.category, required this.onTap});
  final ServiceCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return NeoTappable(
      radius: 24,
      onTap: onTap,
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                category.name,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                category.subtitle,
                style: const TextStyle(
                  color: AppColors.onSurfaceVariant,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          NeoIconBadge(
            icon: category.icon,
            round: true,
            size: 64,
            color: AppColors.primary,
          ),
        ],
      ),
    );
  }
}

class _SmallServiceCard extends StatelessWidget {
  const _SmallServiceCard({required this.category, required this.onTap});
  final ServiceCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return NeoTappable(
      radius: 20,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
      child: Column(
        children: [
          NeoIconBadge(
            icon: category.icon,
            round: true,
            size: 48,
            color: category.accentTertiary ? AppColors.tertiary : AppColors.primary,
          ),
          const SizedBox(height: 12),
          Text(
            category.name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.onSurface,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return NeoTappable(
      radius: 20,
      onTap: () => context.push('/intervention'),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              NeoIconBadge(icon: booking.icon, size: 56, radius: 16),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.title,
                      style: const TextStyle(
                        color: AppColors.onSurface,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Symbols.calendar_today,
                            size: 14, color: AppColors.onSurfaceVariant),
                        const SizedBox(width: 4),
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
                  ],
                ),
              ),
              _statusBadge(booking.status),
            ],
          ),
          if (booking.status == BookingStatus.enCours) ...[
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  booking.progressLabel,
                  style: const TextStyle(
                    color: AppColors.onSurfaceVariant,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${(booking.progress * 100).round()}%',
                  style: const TextStyle(
                    color: AppColors.onSurfaceVariant,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _ProgressBar(value: booking.progress),
          ],
        ],
      ),
    );
  }

  Widget _statusBadge(BookingStatus status) {
    return switch (status) {
      BookingStatus.enCours => StatusBadge.tertiary(status.label),
      BookingStatus.planifie => StatusBadge.primary(status.label),
      BookingStatus.termine => StatusBadge.success(status.label),
      BookingStatus.annule => StatusBadge.neutral(status.label),
    };
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value});
  final double value;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 12,
      decoration: Neo.pressed(radius: 999),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: value.clamp(0.02, 1),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
      ),
    );
  }
}
