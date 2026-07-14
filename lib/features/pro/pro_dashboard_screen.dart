import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/neo.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/neo_button.dart';
import '../../core/widgets/neo_container.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models.dart';
import '../../data/providers/app_providers.dart';
import '../auth/auth_controller.dart';
import 'widgets/intervention_type_badge.dart';
import 'widgets/pro_profile_header.dart';

class ProDashboardScreen extends ConsumerWidget {
  const ProDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final stats = ref.watch(bookingStatsProvider);
    final interventions = ref.watch(interventionsProvider);
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          GreetingTopBar(name: user?.firstName ?? 'Pro', overline: 'DjorsiT Pro'),
          const SizedBox(height: 16),
          ProProfileHeader(
            fullName: user?.fullName ?? 'Professionnel',
            avatarUrl: user?.avatarUrl,
            subtitle: user?.jobTitle ?? 'Expert DjorsiT',
          ),
          const SizedBox(height: 20),
          stats.when(
            data: (s) {
              final counts = Map<String, dynamic>.from(
                (s['statusCounts'] as Map?) ?? const {},
              );
              final inProgress = (counts['in_progress'] as num?)?.toInt() ?? 0;
              final completed = (counts['completed'] as num?)?.toInt() ?? 0;
              return Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      stat: ProStat(
                        label: 'En cours',
                        value: '$inProgress',
                        icon: Symbols.pending_actions,
                        badge: inProgress > 0 ? '+$inProgress' : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _StatCard(
                      stat: ProStat(
                        label: 'Terminées',
                        value: '$completed',
                        icon: Symbols.task_alt,
                        badgeTertiary: true,
                      ),
                    ),
                  ),
                ],
              );
            },
            loading: () => const SizedBox(
              height: 88,
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            ),
            error: (_, __) => const SizedBox.shrink(),
          ),
          const SizedBox(height: 16),
          _ActivityCard(),
          const SizedBox(height: 28),
          SectionHeader(
            title: 'Interventions du jour',
            actionLabel: 'Voir tout',
            onAction: () {},
          ),
          const SizedBox(height: 12),
          interventions.when(
            data: (items) {
              if (items.isEmpty) {
                return const Text(
                  'Aucune intervention planifiée.',
                  style: TextStyle(color: AppColors.onSurfaceVariant),
                );
              }
              return Column(
                children: [
                  for (final i in items.take(4))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _InterventionCard(intervention: i),
                    ),
                ],
              );
            },
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            ),
            error: (_, __) => TextButton(
              onPressed: () => ref.invalidate(interventionsProvider),
              child: const Text('Réessayer'),
            ),
          ),
          const SizedBox(height: 8),
          const SectionHeader(title: 'Aperçu de la tournée'),
          const SizedBox(height: 12),
          _TourCard(),
        ]
            .animate(interval: 60.ms)
            .fadeIn(duration: 280.ms)
            .moveY(begin: 12, end: 0),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.stat});
  final ProStat stat;

  @override
  Widget build(BuildContext context) {
    return NeoContainer(
      radius: 20,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              NeoIconBadge(icon: stat.icon, size: 40, radius: 12),
              if (stat.badge != null)
                stat.badgeTertiary
                    ? StatusBadge.tertiary(stat.badge!, )
                    : StatusBadge.primary(stat.badge!),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            stat.value,
            style: const TextStyle(
              color: AppColors.onSurface,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            stat.label,
            style: const TextStyle(
              color: AppColors.onSurfaceVariant,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  static const _bars = [0.4, 0.6, 0.9, 0.5, 0.75, 0.3, 0.65];

  @override
  Widget build(BuildContext context) {
    return NeoContainer(
      radius: 20,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                "Temps d'activité",
                style: TextStyle(
                  color: AppColors.onSurface,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Icon(Symbols.trending_up, color: AppColors.primary),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 64,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (int i = 0; i < _bars.length; i++) ...[
                  Expanded(
                    child: FractionallySizedBox(
                      heightFactor: _bars[i],
                      child: Container(
                        decoration: BoxDecoration(
                          color: i == 2
                              ? AppColors.primary
                              : AppColors.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                  ),
                  if (i < _bars.length - 1) const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            '32.5 heures travaillées',
            style: TextStyle(
              color: AppColors.onSurfaceVariant,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _InterventionCard extends StatelessWidget {
  const _InterventionCard({required this.intervention});
  final Intervention intervention;

  @override
  Widget build(BuildContext context) {
    return NeoContainer(
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    intervention.time,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      intervention.title,
                      style: const TextStyle(
                        color: AppColors.onSurface,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    InterventionTypeBadge(type: intervention.type),
                  ],
                ),
              ),
              const Icon(Symbols.more_vert, color: AppColors.onSurfaceVariant),
            ],
          ),
          if (intervention.address != null) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(Symbols.location_on, size: 16, color: AppColors.onSurfaceVariant),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    intervention.address!,
                    style: const TextStyle(
                      color: AppColors.onSurfaceVariant,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                NeoTextButton(
                  label: 'Itinéraire',
                  icon: Symbols.map,
                  expanded: false,
                  onTap: () {},
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _TourCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return NeoContainer(
      radius: 24,
      padding: const EdgeInsets.all(8),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Container(
          decoration: Neo.pressed(radius: 18).copyWith(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFDDE1EA), Color(0xFFE8EAF0)],
            ),
          ),
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Symbols.near_me, color: AppColors.primary, size: 32, fill: 1),
              SizedBox(height: 8),
              Text(
                '3 arrêts • 12 km',
                style: TextStyle(
                  color: AppColors.onSurfaceVariant,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
