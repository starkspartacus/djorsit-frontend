import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/neo.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/neo_button.dart';
import '../../core/widgets/neo_container.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../auth/auth_controller.dart';

class ProPerformanceScreen extends ConsumerStatefulWidget {
  const ProPerformanceScreen({super.key});

  @override
  ConsumerState<ProPerformanceScreen> createState() => _ProPerformanceScreenState();
}

class _ProPerformanceScreenState extends ConsumerState<ProPerformanceScreen> {
  bool _weekdays = true;
  bool _saturday = false;
  double _radius = 15;
  final _days = {0: true, 1: true, 2: true, 3: true, 4: true, 5: false, 6: false};

  @override
  Widget build(BuildContext context) {
    final pro = ref.watch(currentUserProvider);
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          GreetingTopBar(name: pro?.firstName ?? 'Pro', overline: 'DjorsiT Pro'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ma Performance',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Statistiques détaillées et paramètres du compte.',
                      style: TextStyle(
                        color: AppColors.onSurfaceVariant,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              StatusBadge.success('Disponible'),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _MiniStat(
                  icon: Symbols.star,
                  value: '4.9',
                  label: 'Note moyenne',
                  badge: '+0.2',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _MiniStat(
                  icon: Symbols.task_alt,
                  value: '142',
                  label: 'Interventions',
                  badge: 'Ce mois',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _RevenueCard(),
          const SizedBox(height: 24),
          _AvailabilityCard(
            weekdays: _weekdays,
            saturday: _saturday,
            days: _days,
            onWeekdays: (v) => setState(() => _weekdays = v),
            onSaturday: (v) => setState(() => _saturday = v),
            onDay: (i) => setState(() => _days[i] = !(_days[i] ?? false)),
          ),
          const SizedBox(height: 16),
          _ZonesCard(
            radius: _radius,
            onRadius: (v) => setState(() => _radius = v),
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'Avis clients récents'),
          const SizedBox(height: 12),
          _ReviewCard(),
          const SizedBox(height: 24),
          NeoTextButton(
            label: 'Se déconnecter',
            icon: Symbols.logout,
            color: AppColors.error,
            onTap: () => context.go('/onboarding'),
          ),
        ]
            .animate(interval: 55.ms)
            .fadeIn(duration: 280.ms)
            .moveY(begin: 12, end: 0),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.icon,
    required this.value,
    required this.label,
    required this.badge,
  });
  final IconData icon;
  final String value;
  final String label;
  final String badge;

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
              NeoIconBadge(icon: icon, size: 40, radius: 12),
              StatusBadge.success(badge),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.onSurface,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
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

class _RevenueCard extends StatelessWidget {
  static const _bars = [0.5, 0.75, 0.66, 1.0, 0.8, 0.6, 0.5];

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
            children: [
              const Text(
                'Revenus (période en cours)',
                style: TextStyle(
                  color: AppColors.onSurfaceVariant,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              GestureDetector(
                onTap: () {},
                child: const Text(
                  'Voir détails',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            '3 240 500 F',
            style: TextStyle(
              color: AppColors.onSurface,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            height: 72,
            padding: const EdgeInsets.all(12),
            decoration: Neo.pressed(radius: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (int i = 0; i < _bars.length; i++) ...[
                  Expanded(
                    child: FractionallySizedBox(
                      heightFactor: _bars[i],
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer
                              .withValues(alpha: 0.3 + _bars[i] * 0.6),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  if (i < _bars.length - 1) const SizedBox(width: 6),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AvailabilityCard extends StatelessWidget {
  const _AvailabilityCard({
    required this.weekdays,
    required this.saturday,
    required this.days,
    required this.onWeekdays,
    required this.onSaturday,
    required this.onDay,
  });

  final bool weekdays;
  final bool saturday;
  final Map<int, bool> days;
  final ValueChanged<bool> onWeekdays;
  final ValueChanged<bool> onSaturday;
  final ValueChanged<int> onDay;

  static const _labels = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

  @override
  Widget build(BuildContext context) {
    return NeoContainer(
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Symbols.schedule, color: AppColors.primary),
              SizedBox(width: 10),
              Text(
                'Disponibilités',
                style: TextStyle(
                  color: AppColors.onSurface,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _toggleRow('Lundi - Vendredi', '08:00 - 18:00', weekdays, onWeekdays),
          const SizedBox(height: 12),
          _toggleRow('Samedi', 'Matinée uniquement', saturday, onSaturday),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (int i = 0; i < 7; i++)
                GestureDetector(
                  onTap: () => onDay(i),
                  child: Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: (days[i] ?? false)
                        ? Neo.pressed(radius: 12)
                        : Neo.raised(radius: 12, intensity: 0.6),
                    child: Text(
                      _labels[i],
                      style: TextStyle(
                        color: (days[i] ?? false)
                            ? AppColors.primary
                            : AppColors.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _toggleRow(String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.onSurface,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  color: AppColors.onSurfaceVariant,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        _NeoSwitch(value: value, onChanged: onChanged),
      ],
    );
  }
}

class _NeoSwitch extends StatelessWidget {
  const _NeoSwitch({required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: Container(
        width: 52,
        height: 30,
        decoration: Neo.pressed(radius: 999),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 180),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 24,
            height: 24,
            margin: const EdgeInsets.all(3),
            decoration: Neo.raised(radius: 12, intensity: 0.6).copyWith(
              color: value ? AppColors.primary : AppColors.background,
            ),
          ),
        ),
      ),
    );
  }
}

class _ZonesCard extends StatelessWidget {
  const _ZonesCard({required this.radius, required this.onRadius});
  final double radius;
  final ValueChanged<double> onRadius;

  @override
  Widget build(BuildContext context) {
    return NeoContainer(
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Symbols.distance, color: AppColors.primary),
              SizedBox(width: 10),
              Text(
                "Zones d'intervention",
                style: TextStyle(
                  color: AppColors.onSurface,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: const [
              _Zone('Cocody'),
              _Zone('Plateau'),
              _Zone('Marcory'),
              _Zone('+ Ajouter', add: true),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Rayon d'action",
                style: TextStyle(
                  color: AppColors.onSurfaceVariant,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${radius.round()} km',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: AppColors.surfaceContainerHighest,
              thumbColor: AppColors.primary,
              overlayShape: SliderComponentShape.noOverlay,
              trackHeight: 6,
            ),
            child: Slider(
              value: radius,
              min: 1,
              max: 50,
              onChanged: onRadius,
            ),
          ),
        ],
      ),
    );
  }
}

class _Zone extends StatelessWidget {
  const _Zone(this.label, {this.add = false});
  final String label;
  final bool add;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      decoration: Neo.raised(radius: 999, intensity: 0.6),
      child: Text(
        label,
        style: TextStyle(
          color: add ? AppColors.primary : AppColors.onSurface,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return NeoContainer(
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: Neo.pressed(radius: 20).copyWith(
                  gradient: const LinearGradient(
                    colors: [AppColors.primaryContainer, AppColors.tertiary],
                  ),
                ),
                alignment: Alignment.center,
                child: const Icon(Symbols.person, color: Colors.white, size: 22, fill: 1),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Marie-Claire D.',
                  style: TextStyle(
                    color: AppColors.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Row(
                children: List.generate(
                  5,
                  (i) => Icon(
                    Symbols.star,
                    size: 16,
                    fill: i < 5 ? 1 : 0,
                    color: i < 5 ? AppColors.primary : AppColors.outlineVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Travail impeccable et très professionnel. Je recommande vivement DjorsiT pour l\'entretien régulier !',
            style: TextStyle(
              color: AppColors.onSurfaceVariant,
              fontSize: 13,
              fontWeight: FontWeight.w500,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
