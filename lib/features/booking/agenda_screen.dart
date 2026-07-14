import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../app/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/neo_button.dart';
import '../../core/widgets/neo_container.dart';
import '../../core/widgets/month_calendar.dart';
import '../../core/widgets/section_header.dart';
import 'booking_flow_controller.dart';

/// Onglet Calendrier / Réservation : sélection date + heure + devis estimatif.
class AgendaScreen extends ConsumerStatefulWidget {
  const AgendaScreen({super.key, this.embedded = true});

  final bool embedded;

  @override
  ConsumerState<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends ConsumerState<AgendaScreen> {
  late int _day;
  int _slot = 1;

  static const _slots = ['09:00', '10:30', '14:00'];

  @override
  void initState() {
    super.initState();
    _day = DateTime.now().day;
  }

  DateTime _selectedDateTime() {
    final now = DateTime.now();
    final parts = _slots[_slot].split(':');
    return DateTime(
      now.year,
      now.month,
      _day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );
  }

  void _validate() {
    ref.read(bookingFlowProvider.notifier).setSchedule(
          scheduledAt: _selectedDateTime(),
        );
    context.push('/payment/confirm');
  }

  @override
  Widget build(BuildContext context) {
    final flow = ref.watch(bookingFlowProvider);
    final now = DateTime.now();
    final monthLabel =
        '${_monthName(now.month)} ${now.year}';

    final content = ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        if (widget.embedded)
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: TitleTopBar(title: 'Réservation', showBack: false),
          )
        else
          const TitleTopBar(title: 'Réservation'),
        const SizedBox(height: 12),
        const SectionHeader(title: 'Sélectionnez la date', uppercase: true),
        const SizedBox(height: 12),
        NeoContainer(
          radius: 24,
          child: MonthCalendar(
            monthLabel: monthLabel,
            daysInMonth: DateTime(now.year, now.month + 1, 0).day,
            leadingBlanks: DateTime(now.year, now.month, 1).weekday - 1,
            selectedDay: _day,
            eventDays: const {4: AppColors.primary, 9: AppColors.tertiary},
            onSelect: (d) => setState(() => _day = d),
          ),
        ),
        const SizedBox(height: 24),
        const SectionHeader(title: 'Heure souhaitée', uppercase: true),
        const SizedBox(height: 12),
        Row(
          children: [
            for (int i = 0; i < _slots.length; i++) ...[
              Expanded(
                child: NeoTappable(
                  selected: i == _slot,
                  radius: 16,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  alignment: Alignment.center,
                  onTap: () => setState(() => _slot = i),
                  child: Text(
                    _slots[i],
                    style: TextStyle(
                      color: i == _slot ? AppColors.primary : AppColors.onSurface,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
              if (i < _slots.length - 1) const SizedBox(width: 12),
            ],
          ],
        ),
        const SizedBox(height: 24),
        const SectionHeader(title: 'Devis estimatif', uppercase: true),
        const SizedBox(height: 12),
        _QuoteCard(amount: flow.basePrice, serviceName: flow.serviceName),
        const SizedBox(height: 24),
        NeoPrimaryButton(
          label: 'Valider le devis',
          icon: Symbols.check_circle,
          onTap: _validate,
        ),
      ]
          .animate(interval: 50.ms)
          .fadeIn(duration: 260.ms)
          .moveY(begin: 10, end: 0),
    );

    if (widget.embedded) {
      return SafeArea(bottom: false, child: content);
    }
    return Scaffold(body: SafeArea(child: content));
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

class _QuoteCard extends StatelessWidget {
  const _QuoteCard({required this.amount, required this.serviceName});
  final int amount;
  final String serviceName;

  @override
  Widget build(BuildContext context) {
    return NeoContainer(
      radius: 24,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  serviceName,
                  style: const TextStyle(
                    color: AppColors.onSurface,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                Money.cfaShort(amount),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Montant indicatif — le total final sera confirmé à la réservation.',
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
