import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../api/api.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/neo.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/month_calendar.dart';
import '../../core/widgets/intervention_media_section.dart';
import '../../core/widgets/neo_button.dart';
import '../../core/widgets/neo_container.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models.dart';
import '../../data/providers/app_providers.dart';
import '../../data/providers/intervention_providers.dart';
import 'widgets/intervention_type_badge.dart';

class ProPlanningScreen extends ConsumerStatefulWidget {
  const ProPlanningScreen({super.key});

  @override
  ConsumerState<ProPlanningScreen> createState() => _ProPlanningScreenState();
}

class _ProPlanningScreenState extends ConsumerState<ProPlanningScreen> {
  int _day = DateTime.now().day;

  @override
  Widget build(BuildContext context) {
    final interventions = ref.watch(interventionsProvider);
    final now = DateTime.now();
    final monthLabel =
        '${_monthName(now.month)} ${now.year}';

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          const TitleTopBar(title: 'Calendrier', showBack: false),
          const SizedBox(height: 12),
          NeoContainer(
            radius: 24,
            child: MonthCalendar(
              monthLabel: monthLabel,
              daysInMonth: DateTime(now.year, now.month + 1, 0).day,
              leadingBlanks: DateTime(now.year, now.month, 1).weekday - 1,
              selectedDay: _day,
              eventDays: const {4: AppColors.primary, 6: AppColors.tertiary},
              onSelect: (d) => setState(() => _day = d),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Jour $_day · $monthLabel',
                  style: const TextStyle(
                    color: AppColors.onSurface,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              interventions.maybeWhen(
                data: (items) => StatusBadge.neutral('${items.length} interventions'),
                orElse: () => StatusBadge.neutral('—'),
              ),
            ],
          ),
          const SizedBox(height: 16),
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
                  for (final i in items) _TimelineItem(intervention: i),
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
              onPressed: () => ref.invalidate(interventionsProvider),
              child: const Text('Réessayer'),
            ),
          ),
        ]
            .animate(interval: 60.ms)
            .fadeIn(duration: 280.ms)
            .moveY(begin: 12, end: 0),
      ),
    );
  }

  String _monthName(int month) => const [
        'Janvier',
        'Février',
        'Mars',
        'Avril',
        'Mai',
        'Juin',
        'Juillet',
        'Août',
        'Septembre',
        'Octobre',
        'Novembre',
        'Décembre',
      ][month - 1];
}

class _TimelineItem extends ConsumerWidget {
  const _TimelineItem({required this.intervention});
  final Intervention intervention;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (intervention.type == InterventionSlotType.pause) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            SizedBox(
              width: 52,
              child: Text(
                intervention.time,
                style: const TextStyle(
                  color: AppColors.onSurfaceVariant,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                intervention.title.toUpperCase(),
                style: const TextStyle(
                  color: AppColors.onSurfaceVariant,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final libre = intervention.type == InterventionSlotType.libre;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 52,
            child: Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                intervention.time,
                style: const TextStyle(
                  color: AppColors.onSurface,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: libre ? _freeSlot() : _card(context, ref),
          ),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, WidgetRef ref) {
    final canUpload = intervention.id != null &&
        intervention.status != 'completed' &&
        intervention.status != 'cancelled';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: Neo.raised(radius: 18).copyWith(
        border: Border(left: BorderSide(color: _accent(), width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  intervention.title,
                  style: const TextStyle(
                    color: AppColors.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              InterventionTypeBadge(type: intervention.type),
            ],
          ),
          if (intervention.address != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Symbols.location_on, size: 15, color: AppColors.onSurfaceVariant),
                const SizedBox(width: 4),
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
              ],
            ),
          ],
          if (intervention.client != null) ...[
            const SizedBox(height: 4),
            Text(
              intervention.client!,
              style: const TextStyle(
                color: AppColors.onSurfaceVariant,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (canUpload) ...[
            const SizedBox(height: 12),
            NeoTextButton(
              label: intervention.mediaUrls.isEmpty
                  ? 'Ajouter photos/vidéos'
                  : '${intervention.mediaUrls.length} média(s) · Ajouter',
              icon: Symbols.add_a_photo,
              expanded: false,
              onTap: () => _openMediaSheet(context, ref),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _openMediaSheet(BuildContext context, WidgetRef ref) async {
    final id = intervention.id;
    if (id == null) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.viewInsetsOf(ctx).bottom + 24,
        ),
        child: _InterventionMediaSheet(
          interventionId: id,
          initialMedia: intervention.mediaUrls,
        ),
      ),
    );
  }

  Widget _freeSlot() {
    return DottedBorderBox(
      child: Row(
        children: [
          const Icon(Symbols.add_circle, color: AppColors.outline),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Créneau disponible',
              style: TextStyle(
                color: AppColors.onSurfaceVariant,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          NeoTextButton(label: 'Assigner', expanded: false, onTap: () {}),
        ],
      ),
    );
  }

  Color _accent() => switch (intervention.type) {
        InterventionSlotType.urgent => AppColors.tertiary,
        InterventionSlotType.regulier => AppColors.secondary,
        _ => AppColors.primary,
      };
}

class _InterventionMediaSheet extends ConsumerStatefulWidget {
  const _InterventionMediaSheet({
    required this.interventionId,
    required this.initialMedia,
  });

  final String interventionId;
  final List<String> initialMedia;

  @override
  ConsumerState<_InterventionMediaSheet> createState() =>
      _InterventionMediaSheetState();
}

class _InterventionMediaSheetState extends ConsumerState<_InterventionMediaSheet> {
  late List<String> _media = List.from(widget.initialMedia);
  bool _saving = false;

  Future<void> _onNewMedia(List<String> urls) async {
    if (urls.isEmpty || _saving) return;
    final newOnes = urls.where((u) => !_media.contains(u)).toList();
    if (newOnes.isEmpty) return;

    setState(() => _saving = true);
    try {
      await ref.read(interventionsApiProvider).addMedia(
            widget.interventionId,
            newOnes,
          );
      setState(() => _media = [..._media, ...newOnes]);
      ref.invalidate(interventionsProvider);
      ref.invalidate(activeInterventionProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Médias enregistrés sur l’intervention.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } on ApiException catch (e) {
      if (mounted) _toast(e.message);
    } catch (_) {
      if (mounted) _toast('Impossible d’enregistrer les médias.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Médias d’intervention',
            style: TextStyle(
              color: AppColors.onSurface,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          InterventionMediaSection(
            mediaUrls: _media,
            loading: _saving,
            onMediaAdded: _onNewMedia,
          ),
        ],
      ),
    );
  }
}

class DottedBorderBox extends StatelessWidget {
  const DottedBorderBox({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.outlineVariant,
          width: 1.5,
        ),
      ),
      child: child,
    );
  }
}
