import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../api/api.dart';
import '../../app/theme/app_colors.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/avatar_picker.dart';
import '../../core/widgets/neo_button.dart';
import '../../core/widgets/neo_container.dart';
import '../../core/widgets/section_header.dart';
import '../../data/providers/app_providers.dart';
import '../auth/auth_controller.dart';

class _MenuEntry {
  const _MenuEntry(this.icon, this.title, this.subtitle, this.route);
  final IconData icon;
  final String title;
  final String subtitle;
  final String? route;
}

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final addressCount = ref.watch(addressesCountProvider);

    final menu = [
      _MenuEntry(
        Symbols.location_on,
        'Mes Adresses',
        addressCount.when(
          data: (n) => '$n adresse${n > 1 ? 's' : ''} enregistrée${n > 1 ? 's' : ''}',
          loading: () => 'Chargement...',
          error: (_, __) => 'Adresses',
        ),
        null,
      ),
      const _MenuEntry(
        Symbols.credit_card,
        'Moyens de Paiement',
        'Wave, Orange Money...',
        null,
      ),
      const _MenuEntry(
        Symbols.history,
        'Historique des interventions',
        'Voir mes anciennes réservations',
        '/invoices',
      ),
      const _MenuEntry(
        Symbols.card_giftcard,
        'Parrainage',
        'Gagnez des réductions en invitant vos amis',
        '/referral',
      ),
      const _MenuEntry(
        Symbols.help,
        'Aide & Support',
        'FAQ, Contacter le support DjorsiT',
        null,
      ),
    ];

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          GreetingTopBar(name: user?.firstName ?? 'Client'),
          const SizedBox(height: 16),
          _ProfileCard(
            userName: user?.fullName ?? '—',
            phone: user?.phone ?? '—',
            avatarUrl: user?.avatarUrl,
          ),
          const SizedBox(height: 24),
          for (final e in menu) ...[
            _MenuTile(entry: e),
            const SizedBox(height: 16),
          ],
          const SizedBox(height: 8),
          NeoTextButton(
            label: 'Se déconnecter',
            icon: Symbols.logout,
            color: AppColors.error,
            onTap: () async {
              await ref.read(authControllerProvider.notifier).logout();
            },
          ),
        ]
            .animate(interval: 50.ms)
            .fadeIn(duration: 280.ms)
            .moveY(begin: 10, end: 0),
      ),
    );
  }
}

class _ProfileCard extends ConsumerStatefulWidget {
  const _ProfileCard({
    required this.userName,
    required this.phone,
    this.avatarUrl,
  });

  final String userName;
  final String phone;
  final String? avatarUrl;

  @override
  ConsumerState<_ProfileCard> createState() => _ProfileCardState();
}

class _ProfileCardState extends ConsumerState<_ProfileCard> {
  bool _saving = false;

  Future<void> _onAvatarUploaded(String url) async {
    setState(() => _saving = true);
    try {
      await ref.read(usersApiProvider).updateMe({'avatarUrl': url});
      await ref.read(authControllerProvider.notifier).refreshUser();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Photo de profil mise à jour.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } on ApiException catch (e) {
      if (mounted) _toast(e.message);
    } catch (_) {
      if (mounted) _toast('Impossible de sauvegarder la photo.');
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
    return NeoContainer(
      radius: 24,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      child: Column(
        children: [
          AvatarPicker(
            avatarUrl: widget.avatarUrl,
            onUploaded: _saving ? null : _onAvatarUploaded,
          ),
          const SizedBox(height: 16),
          Text(
            widget.userName,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Symbols.call, size: 15, color: AppColors.onSurfaceVariant),
              const SizedBox(width: 6),
              Text(
                widget.phone,
                style: const TextStyle(
                  color: AppColors.onSurfaceVariant,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          if (_saving) ...[
            const SizedBox(height: 12),
            const Text(
              'Enregistrement...',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({required this.entry});
  final _MenuEntry entry;

  @override
  Widget build(BuildContext context) {
    return NeoTappable(
      radius: 20,
      padding: const EdgeInsets.all(18),
      onTap: entry.route == null ? () {} : () => context.push(entry.route!),
      child: Row(
        children: [
          NeoIconBadge(icon: entry.icon, size: 48, radius: 14),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  style: const TextStyle(
                    color: AppColors.onSurface,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  entry.subtitle,
                  style: const TextStyle(
                    color: AppColors.onSurfaceVariant,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Symbols.chevron_right, color: AppColors.outlineVariant),
        ],
      ),
    );
  }
}
