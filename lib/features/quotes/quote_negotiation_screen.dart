import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../api/api.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/neo.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/neo_button.dart';
import '../../core/widgets/neo_container.dart';
import '../../core/widgets/neo_text_field.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models.dart';
import '../../data/providers/app_providers.dart';
import '../auth/auth_controller.dart';

class QuoteNegotiationScreen extends ConsumerWidget {
  const QuoteNegotiationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quotes = ref.watch(quotesProvider);

    return Scaffold(
      body: SafeArea(
        child: quotes.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
          error: (_, __) => Center(
            child: TextButton(
              onPressed: () => ref.invalidate(quotesProvider),
              child: const Text('Réessayer'),
            ),
          ),
          data: (items) {
            if (items.isEmpty) {
              return const Center(
                child: Text('Aucun devis disponible.'),
              );
            }
            final quote = items.first;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TitleTopBar(
                    title: 'Devis #${quote.reference}',
                    trailing: NeoIconButton(
                      icon: Symbols.info,
                      iconColor: AppColors.primary,
                      size: 44,
                      fill: 1,
                      onTap: () {},
                    ),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      Center(
                        child: StatusBadge(
                          label: quote.status.label,
                          background: AppColors.background,
                          foreground: AppColors.primary,
                          dotColor: AppColors.primary,
                          uppercase: false,
                        ),
                      ),
                      const SizedBox(height: 16),
                      NeoContainer(
                        radius: 24,
                        child: Column(
                          children: [
                            Text(
                              quote.title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.onSurface,
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Estimation basée sur votre demande',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.onSurfaceVariant,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              Money.cfa(quote.amount),
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (quote.clientMessage != null) ...[
                        const SizedBox(height: 24),
                        const Padding(
                          padding: EdgeInsets.only(left: 4, bottom: 12),
                          child: Text(
                            'DERNIER MESSAGE',
                            style: TextStyle(
                              color: AppColors.onSurfaceVariant,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        _Bubble(
                          message: ChatMessage(
                            author: quote.clientName,
                            text: quote.clientMessage!,
                            time: quote.timeAgo,
                            fromMe: false,
                          ),
                        ),
                      ],
                    ]
                        .animate(interval: 60.ms)
                        .fadeIn(duration: 260.ms)
                        .moveY(begin: 10, end: 0),
                  ),
                ),
                _ActionBar(quoteId: quote.id, amount: quote.amount),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Align(
        alignment: message.fromMe ? Alignment.centerRight : Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: 0.85,
          alignment: message.fromMe ? Alignment.centerRight : Alignment.centerLeft,
          child: Column(
            crossAxisAlignment:
                message.fromMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!message.fromMe) ...[
                    Container(
                      width: 24,
                      height: 24,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(Symbols.cleaning_services,
                          size: 14, color: Colors.white, fill: 1),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    message.author,
                    style: const TextStyle(
                      color: AppColors.onSurface,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: message.fromMe
                    ? Neo.pressed(radius: 18).copyWith(
                        color: AppColors.primary.withValues(alpha: 0.06),
                      )
                    : Neo.raised(radius: 18),
                child: Text(
                  message.text,
                  style: const TextStyle(
                    color: AppColors.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    height: 1.45,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                message.time,
                style: const TextStyle(
                  color: AppColors.outline,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionBar extends ConsumerStatefulWidget {
  const _ActionBar({required this.quoteId, required this.amount});
  final String? quoteId;
  final int amount;

  @override
  ConsumerState<_ActionBar> createState() => _ActionBarState();
}

class _ActionBarState extends ConsumerState<_ActionBar> {
  final _price = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  String get _author =>
      ref.read(currentUserProvider)?.role == UserRole.pro ? 'pro' : 'client';

  Future<void> _run(Future<void> Function() action) async {
    if (widget.quoteId == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await action();
      ref.invalidate(quotesProvider);
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(() => _error = 'Action impossible. Réessayez.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _propose() async {
    final raw = _price.text.replaceAll(RegExp(r'[^0-9]'), '');
    final price = int.tryParse(raw);
    if (price == null || price <= 0) {
      setState(() => _error = 'Indiquez un montant valide.');
      return;
    }
    await _run(() => ref.read(quotesApiProvider).negotiate(
          widget.quoteId!,
          {
            'author': _author,
            'proposedPrice': price,
            if (_price.text.isNotEmpty) 'message': 'Proposition de $price F CFA',
          },
        ));
  }

  Future<void> _accept() => _run(
        () => ref.read(quotesApiProvider).accept(widget.quoteId!),
      );

  Future<void> _reject() => _run(
        () => ref.read(quotesApiProvider).reject(widget.quoteId!),
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        color: AppColors.background,
        boxShadow: [
          BoxShadow(color: Color(0x11000000), offset: Offset(0, -4), blurRadius: 12),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: NeoTextField(
                    controller: _price,
                    hint: 'Votre proposition...',
                    prefixText: 'F CFA  ',
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                NeoTextButton(
                  label: _loading ? '...' : 'Proposer',
                  icon: Symbols.send,
                  expanded: false,
                  onTap: _loading ? null : _propose,
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: const TextStyle(color: AppColors.error, fontSize: 12),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: _loading ? null : _reject,
                  icon: const Icon(Symbols.close, size: 16, color: AppColors.error),
                  label: const Text(
                    "Décliner l'offre",
                    style: TextStyle(
                      color: AppColors.error,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: _loading ? null : _accept,
                  icon: const Icon(Symbols.check, size: 16, color: AppColors.primary),
                  label: Text(
                    'Accepter à ${Money.cfaShort(widget.amount)}',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
