import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../api/api.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/avatar_picker.dart';
import '../../../core/widgets/neo_container.dart';
import '../../auth/auth_controller.dart';

/// Bandeau profil pro : avatar éditable + identité.
class ProProfileHeader extends ConsumerStatefulWidget {
  const ProProfileHeader({
    super.key,
    required this.fullName,
    this.avatarUrl,
    this.subtitle,
  });

  final String fullName;
  final String? avatarUrl;
  final String? subtitle;

  @override
  ConsumerState<ProProfileHeader> createState() => _ProProfileHeaderState();
}

class _ProProfileHeaderState extends ConsumerState<ProProfileHeader> {
  bool _saving = false;

  Future<void> _onAvatarUploaded(String url) async {
    setState(() => _saving = true);
    try {
      await ref.read(usersApiProvider).updateMe({'avatarUrl': url});
      await ref.read(authControllerProvider.notifier).refreshUser();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Photo de profil pro mise à jour.'),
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
      radius: 22,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          AvatarPicker(
            avatarUrl: widget.avatarUrl,
            size: 72,
            onUploaded: _saving ? null : _onAvatarUploaded,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.fullName,
                  style: const TextStyle(
                    color: AppColors.onSurface,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.subtitle ?? 'Expert DjorsiT',
                  style: const TextStyle(
                    color: AppColors.onSurfaceVariant,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (_saving) ...[
                  const SizedBox(height: 6),
                  const Text(
                    'Enregistrement...',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 6),
                  const Row(
                    children: [
                      Icon(Symbols.edit, size: 14, color: AppColors.primary),
                      SizedBox(width: 4),
                      Text(
                        'Modifier la photo',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
