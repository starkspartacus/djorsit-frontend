import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/neo.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/neo_button.dart';
import '../../core/widgets/neo_container.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models.dart';
import '../../data/providers/app_providers.dart';

class ProQuotesScreen extends ConsumerWidget {
  const ProQuotesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quotes = ref.watch(quotesProvider);
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          const TitleTopBar(title: 'Négociations de devis', showBack: false),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              'Gérez vos demandes en attente et répondez aux propositions de vos clients.',
              style: TextStyle(
                color: AppColors.onSurfaceVariant,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: Neo.pressed(radius: 16),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: const [
                      Icon(Symbols.search, color: AppColors.onSurfaceVariant),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Rechercher un client...',
                          style: TextStyle(
                            color: AppColors.onSurfaceVariant,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              NeoTextButton(
                label: 'Filtrer',
                icon: Symbols.filter_list,
                expanded: false,
                onTap: () {},
              ),
            ],
          ),
          const SizedBox(height: 24),
          quotes.when(
            data: (items) {
              if (items.isEmpty) {
                return const Text(
                  'Aucun devis pour le moment.',
                  style: TextStyle(color: AppColors.onSurfaceVariant),
                );
              }
              return Column(
                children: [
                  for (final q in items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _QuoteCard(quote: q),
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
              onPressed: () => ref.invalidate(quotesProvider),
              child: const Text('Réessayer'),
            ),
          ),
        ]
            .animate(interval: 70.ms)
            .fadeIn(duration: 280.ms)
            .moveY(begin: 12, end: 0),
      ),
    );
  }
}

class _QuoteCard extends StatelessWidget {
  const _QuoteCard({required this.quote});
  final Quote quote;

  @override
  Widget build(BuildContext context) {
    final disabled = quote.status == QuoteStatus.enAttenteReponse;
    return Opacity(
      opacity: disabled ? 0.92 : 1,
      child: NeoContainer(
        radius: 20,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NeoIconBadge(icon: quote.icon, size: 56, radius: 16, color: quote.iconColor),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        quote.title,
                        style: const TextStyle(
                          color: AppColors.onSurface,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text.rich(
                        TextSpan(
                          text: 'Demandé par ',
                          style: const TextStyle(
                            color: AppColors.onSurfaceVariant,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                          children: [
                            TextSpan(
                              text: quote.clientName,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            TextSpan(text: ' • ${quote.timeAgo}'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _statusBadge(quote.status),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      quote.priceLabel,
                      style: const TextStyle(
                        color: AppColors.onSurfaceVariant,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      Money.cfa(quote.amount),
                      style: TextStyle(
                        color: _priceColor(quote.status),
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (quote.clientMessage != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: Neo.pressed(radius: 14),
                child: Text(
                  '“${quote.clientMessage!}”',
                  style: const TextStyle(
                    color: AppColors.onSurfaceVariant,
                    fontSize: 13,
                    fontStyle: FontStyle.italic,
                    height: 1.4,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            Container(height: 1, color: AppColors.outlineVariant.withValues(alpha: 0.4)),
            const SizedBox(height: 14),
            Row(
              children: [
                Row(
                  children: [
                    const Icon(Symbols.location_on, size: 15, color: AppColors.onSurfaceVariant),
                    const SizedBox(width: 4),
                    Text(
                      quote.location,
                      style: const TextStyle(
                        color: AppColors.onSurfaceVariant,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                _actions(quote.status),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusBadge(QuoteStatus s) => switch (s) {
        QuoteStatus.enAttente => StatusBadge.tertiary('En attente', dot: AppColors.tertiary),
        QuoteStatus.contreProposition =>
          StatusBadge.primary('Contre-proposition', dot: AppColors.primary),
        QuoteStatus.enAttenteReponse =>
          StatusBadge.neutral('En attente de réponse', dot: AppColors.secondary),
      };

  Color _priceColor(QuoteStatus s) => switch (s) {
        QuoteStatus.enAttente => AppColors.primary,
        QuoteStatus.contreProposition => AppColors.tertiary,
        QuoteStatus.enAttenteReponse => AppColors.secondary,
      };

  Widget _actions(QuoteStatus s) {
    return switch (s) {
      QuoteStatus.enAttente => Row(
          children: [
            NeoTextButton(label: 'Répondre', expanded: false, onTap: () {}),
          ],
        ),
      QuoteStatus.contreProposition => Row(
          children: [
            NeoTextButton(
              label: 'Accepter',
              color: AppColors.primary,
              expanded: false,
              onTap: () {},
            ),
          ],
        ),
      QuoteStatus.enAttenteReponse => Row(
          children: [
            NeoTextButton(
              label: 'Relancer',
              color: AppColors.onSurfaceVariant,
              expanded: false,
              onTap: () {},
            ),
          ],
        ),
    };
  }
}
