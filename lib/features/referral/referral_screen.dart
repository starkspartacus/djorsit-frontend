import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/neo.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/neo_button.dart';
import '../../data/providers/app_providers.dart';
import '../auth/auth_controller.dart';

class ReferralScreen extends ConsumerStatefulWidget {
  const ReferralScreen({super.key});

  @override
  ConsumerState<ReferralScreen> createState() => _ReferralScreenState();
}

class _ReferralScreenState extends ConsumerState<ReferralScreen> {
  bool _copied = false;

  @override
  Widget build(BuildContext context) {
    final dashboard = ref.watch(referralDashboardProvider);
    final user = ref.watch(currentUserProvider);
    final code = dashboard.maybeWhen(
      data: (d) => (d['referralCode'] ?? user?.referralCode ?? '') as String,
      orElse: () => user?.referralCode ?? '',
    );

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: TitleTopBar(title: 'Parrainage'),
            ),
            Expanded(
              child: dashboard.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
                error: (_, __) => Center(
                  child: TextButton(
                    onPressed: () => ref.invalidate(referralDashboardProvider),
                    child: const Text('Réessayer'),
                  ),
                ),
                data: (_) => SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                  child: Column(
                    children: [
                      _Hero()
                          .animate()
                          .scale(duration: 500.ms, curve: Curves.easeOutBack),
                      const SizedBox(height: 32),
                      Text(
                        'Parrainez vos proches',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 12),
                      Text.rich(
                        TextSpan(
                          style: const TextStyle(
                            color: AppColors.onSurfaceVariant,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            height: 1.5,
                          ),
                          children: [
                            const TextSpan(text: 'Offrez '),
                            _bold('2000 F CFA'),
                            const TextSpan(text: ' à un ami et gagnez '),
                            _bold('2000 F CFA'),
                            const TextSpan(
                              text:
                                  ' sur votre prochain nettoyage dès sa première réservation.',
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),
                      _CodeBox(
                        code: code.isEmpty ? '—' : code,
                        copied: _copied,
                        onCopy: code.isEmpty
                            ? () {}
                            : () async {
                                await Clipboard.setData(ClipboardData(text: code));
                                setState(() => _copied = true);
                                Future.delayed(const Duration(seconds: 2), () {
                                  if (mounted) setState(() => _copied = false);
                                });
                              },
                      ),
                      const SizedBox(height: 24),
                      NeoPrimaryButton(
                        label: 'Partager mon code',
                        icon: Symbols.share,
                        onTap: code.isEmpty
                            ? null
                            : () => Clipboard.setData(ClipboardData(text: code)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  TextSpan _bold(String text) => TextSpan(
        text: text,
        style: const TextStyle(
          color: AppColors.onSurface,
          fontWeight: FontWeight.w700,
        ),
      );
}

class _Hero extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 192,
      height: 192,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 192,
            height: 192,
            decoration: Neo.raised(radius: 96),
          ),
          Container(
            width: 168,
            height: 168,
            decoration: Neo.pressed(radius: 84),
          ),
          Container(
            width: 96,
            height: 96,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.tertiary],
              ),
            ),
            alignment: Alignment.center,
            child: const Icon(Symbols.redeem, color: Colors.white, size: 48, fill: 1),
          ),
        ],
      ),
    );
  }
}

class _CodeBox extends StatelessWidget {
  const _CodeBox({required this.code, required this.copied, required this.onCopy});
  final String code;
  final bool copied;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            'VOTRE CODE UNIQUE',
            style: TextStyle(
              color: AppColors.onSurfaceVariant,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
        ),
        Container(
          decoration: Neo.pressed(radius: 20),
          padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  code,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 3,
                  ),
                ),
              ),
              NeoTextButton(
                label: copied ? 'Copié' : 'Copier',
                icon: copied ? Symbols.check : Symbols.content_copy,
                expanded: false,
                iconFill: copied ? 1 : 0,
                onTap: onCopy,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
