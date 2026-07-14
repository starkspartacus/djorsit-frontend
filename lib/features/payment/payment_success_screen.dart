import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/neo.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/neo_button.dart';
import '../../core/widgets/neo_container.dart';
import '../../data/api_mappers.dart';
import '../booking/booking_flow_controller.dart';

class PaymentSuccessScreen extends ConsumerWidget {
  const PaymentSuccessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flow = ref.watch(bookingFlowProvider);
    final refLabel = flow.paymentReference ?? flow.paymentId ?? '—';
    final dateLabel = flow.paidAt != null
        ? ApiMappers.formatDateTime(flow.paidAt)
        : ApiMappers.formatDateTime(DateTime.now());
    final amount = flow.paymentAmount ?? flow.totalAmount;

    final offline = flow.offlineQueued;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 20),
              _SuccessIcon()
                  .animate()
                  .scale(duration: 600.ms, curve: Curves.easeOutBack)
                  .fadeIn(),
              const SizedBox(height: 28),
              Text(
                offline ? 'Commande enregistrée !' : 'Paiement réussi !',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 28,
                    ),
              ).animate().fadeIn(delay: 200.ms),
              const SizedBox(height: 8),
              Text(
                offline
                    ? 'Votre réservation sera synchronisée dès la reconnexion.'
                    : 'Merci de faire confiance à DjorsiT.',
                style: TextStyle(
                  color: AppColors.onSurfaceVariant,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ).animate().fadeIn(delay: 300.ms),
              const SizedBox(height: 32),
              _ReceiptCard(
                reference: refLabel,
                dateLabel: dateLabel,
                amount: amount,
              )
                  .animate()
                  .fadeIn(delay: 400.ms)
                  .moveY(begin: 16, end: 0),
              const SizedBox(height: 24),
              NeoPrimaryButton(
                label: "Retour à l'accueil",
                icon: Symbols.home,
                iconFill: 0,
                onTap: () {
                  ref.read(bookingFlowProvider.notifier).reset();
                  context.go('/home');
                },
              ).animate().fadeIn(delay: 600.ms),
            ],
          ),
        ),
      ),
    );
  }
}

class _SuccessIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 128,
      height: 128,
      decoration: Neo.raised(radius: 64),
      alignment: Alignment.center,
      child: Container(
        width: 80,
        height: 80,
        decoration: Neo.pressed(radius: 40),
        alignment: Alignment.center,
        child: const Icon(Symbols.check_circle, color: AppColors.primary, size: 48, fill: 1),
      ),
    );
  }
}

class _ReceiptCard extends StatelessWidget {
  const _ReceiptCard({
    required this.reference,
    required this.dateLabel,
    required this.amount,
  });

  final String reference;
  final String dateLabel;
  final int amount;

  @override
  Widget build(BuildContext context) {
    return NeoContainer(
      radius: 20,
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          _row('Numéro de transaction', reference),
          const _DashDivider(),
          _row('Date', dateLabel),
          const _DashDivider(),
          Column(
            children: [
              const Text(
                'MONTANT PAYÉ',
                style: TextStyle(
                  color: AppColors.onSurfaceVariant,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                Money.cfa(amount),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.onSurfaceVariant,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: AppColors.onSurface,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      );
}

class _DashDivider extends StatelessWidget {
  const _DashDivider();
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      margin: const EdgeInsets.symmetric(vertical: 16),
      decoration: Neo.pressed(radius: 1),
    );
  }
}
