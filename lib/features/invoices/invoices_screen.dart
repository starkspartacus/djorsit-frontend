import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/neo.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/neo_container.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models.dart';
import '../../data/providers/app_providers.dart';

class InvoicesScreen extends ConsumerWidget {
  const InvoicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(invoicesProvider);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: TitleTopBar(title: 'Mes Factures'),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  Container(
                    decoration: Neo.pressed(radius: 16),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(
                      children: const [
                        Icon(Symbols.search, color: AppColors.onSurfaceVariant),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Rechercher une facture...',
                            style: TextStyle(
                              color: AppColors.onSurfaceVariant,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Icon(Symbols.tune, color: AppColors.primaryContainer),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  data.when(
                    loading: () => const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: CircularProgressIndicator(color: AppColors.primary),
                      ),
                    ),
                    error: (_, __) => Center(
                      child: TextButton(
                        onPressed: () => ref.invalidate(invoicesProvider),
                        child: const Text('Réessayer'),
                      ),
                    ),
                    data: (bundle) => Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _StatCard(
                                label: 'Total Payé',
                                value: Money.cfaShort(bundle.paidTotal),
                                tertiary: false,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _StatCard(
                                label: 'En attente',
                                value: Money.cfaShort(bundle.pendingTotal),
                                tertiary: true,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        const SectionHeader(title: 'Historique des factures'),
                        const SizedBox(height: 12),
                        if (bundle.invoices.isEmpty)
                          const Text(
                            'Aucune facture pour le moment.',
                            style: TextStyle(color: AppColors.onSurfaceVariant),
                          )
                        else
                          ...bundle.invoices.map(
                            (inv) => Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: _InvoiceCard(invoice: inv),
                            ),
                          ),
                      ],
                    ),
                  ),
                ]
                    .animate(interval: 60.ms)
                    .fadeIn(duration: 280.ms)
                    .moveY(begin: 10, end: 0),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value, required this.tertiary});
  final String label;
  final String value;
  final bool tertiary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: Neo.raised(radius: 20).copyWith(
        border: tertiary
            ? const Border(left: BorderSide(color: AppColors.tertiary, width: 4))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.onSurfaceVariant,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: tertiary ? AppColors.tertiary : AppColors.primary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _InvoiceCard extends StatelessWidget {
  const _InvoiceCard({required this.invoice});
  final Invoice invoice;

  @override
  Widget build(BuildContext context) {
    return NeoContainer(
      radius: 18,
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Facture #${invoice.reference}',
                      style: const TextStyle(
                        color: AppColors.onSurfaceVariant,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      invoice.service,
                      style: const TextStyle(
                        color: AppColors.onSurface,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      invoice.dateLabel,
                      style: const TextStyle(
                        color: AppColors.onSurfaceVariant,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  invoice.status == InvoiceStatus.payee
                      ? StatusBadge.success('Payée')
                      : StatusBadge.primary('En attente'),
                  const SizedBox(height: 8),
                  Text(
                    Money.cfa(invoice.amount),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(height: 1, color: AppColors.outlineVariant.withValues(alpha: 0.4)),
          const SizedBox(height: 12),
          Row(
            children: [
              if (invoice.recurring) ...[
                const Icon(Symbols.history, size: 16, color: AppColors.onSurfaceVariant),
                const SizedBox(width: 6),
                const Text(
                  'Cycle mensuel',
                  style: TextStyle(
                    color: AppColors.onSurfaceVariant,
                    fontSize: 11,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              const Spacer(),
              Container(
                width: 40,
                height: 40,
                decoration: Neo.raised(radius: 12, intensity: 0.7),
                alignment: Alignment.center,
                child: const Icon(Symbols.download, size: 20, color: AppColors.primary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
