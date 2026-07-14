import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../api/api.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/neo.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/neo_button.dart';
import '../../core/widgets/neo_container.dart';
import '../../core/widgets/section_header.dart';
import '../../data/providers/app_providers.dart';
import '../booking/booking_flow_controller.dart';

class PaymentConfirmationScreen extends ConsumerStatefulWidget {
  const PaymentConfirmationScreen({super.key});

  @override
  ConsumerState<PaymentConfirmationScreen> createState() =>
      _PaymentConfirmationScreenState();
}

class _PaymentConfirmationScreenState
    extends ConsumerState<PaymentConfirmationScreen> {
  int _method = 0;
  bool _loading = false;
  String? _error;

  static const _methods = [
    ('Wave', Symbols.account_balance_wallet, AppColors.primary),
    ('Orange Money', Symbols.payments, Color(0xFFF97316)),
    ('Carte Bancaire', Symbols.credit_card, AppColors.onSurfaceVariant),
  ];

  Future<void> _pay() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final queued = await ref.read(bookingFlowProvider.notifier).checkout(
            paymentMethod: paymentMethodApiValues[_method],
          );
      ref.invalidate(bookingsProvider);
      ref.invalidate(invoicesProvider);
      ref.invalidate(pendingSyncCountProvider);
      if (mounted) {
        if (queued) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(offlineQueuedMessage('/bookings')),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        context.push('/payment/success');
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Le paiement a échoué. Réessayez.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final flow = ref.watch(bookingFlowProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: TitleTopBar(title: 'Confirmation'),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  const SectionHeader(title: 'Récapitulatif de commande', uppercase: true),
                  const SizedBox(height: 12),
                  _RecapCard(flow: flow),
                  const SizedBox(height: 24),
                  const SectionHeader(title: 'Mode de paiement sécurisé', uppercase: true),
                  const SizedBox(height: 12),
                  for (int i = 0; i < _methods.length; i++) ...[
                    _MethodTile(
                      label: _methods[i].$1,
                      icon: _methods[i].$2,
                      color: _methods[i].$3,
                      selected: i == _method,
                      onTap: () => setState(() => _method = i),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (_error != null)
                    Text(
                      _error!,
                      style: const TextStyle(
                        color: AppColors.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ]
                    .animate(interval: 50.ms)
                    .fadeIn(duration: 260.ms)
                    .moveY(begin: 10, end: 0),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: NeoPrimaryButton(
                label: _loading ? 'Traitement...' : 'Payer et Confirmer',
                icon: Symbols.chevron_right,
                onTap: _loading ? null : _pay,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecapCard extends StatelessWidget {
  const _RecapCard({required this.flow});
  final BookingFlowState flow;

  @override
  Widget build(BuildContext context) {
    return NeoContainer(
      radius: 20,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      flow.serviceName,
                      style: const TextStyle(
                        color: AppColors.onSurface,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Symbols.location_on,
                            size: 15, color: AppColors.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            flow.address,
                            style: const TextStyle(
                              color: AppColors.onSurfaceVariant,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              NeoIconBadge(icon: Symbols.cleaning_services, size: 48, radius: 12),
            ],
          ),
          const SizedBox(height: 18),
          Container(height: 1, color: AppColors.surfaceContainerHigh),
          const SizedBox(height: 16),
          _line('Prestation DjorsiT', Money.cfa(flow.basePrice)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total à payer',
                style: TextStyle(
                  color: AppColors.onSurface,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                Money.cfa(flow.totalAmount),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _line(String label, String amount) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.onSurfaceVariant,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            amount,
            style: const TextStyle(
              color: AppColors.onSurface,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      );
}

class _MethodTile extends StatelessWidget {
  const _MethodTile({
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(16),
        decoration: selected
            ? Neo.pressed(radius: 16, borderColor: AppColors.primary)
            : Neo.raised(radius: 16),
        child: Row(
          children: [
            NeoIconBadge(icon: icon, size: 44, radius: 12, color: color, fill: 0),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: AppColors.onSurface,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Container(
              width: 24,
              height: 24,
              decoration: Neo.pressed(radius: 12),
              alignment: Alignment.center,
              child: selected
                  ? Container(
                      width: 12,
                      height: 12,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
