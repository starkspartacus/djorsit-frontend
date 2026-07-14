import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../api/api.dart';
import '../../app/theme/app_colors.dart';
import '../../core/widgets/brand_logo.dart';
import '../../core/widgets/neo_button.dart';
import '../../core/widgets/neo_container.dart';
import '../../core/widgets/neo_text_field.dart';
import '../../data/models.dart';
import 'auth_controller.dart';

/// Écran d'inscription / connexion (onboarding).
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _referral = TextEditingController();
  bool _proMode = false;
  bool _loginMode = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _password.dispose();
    _referral.dispose();
    super.dispose();
  }

  String _normalizePhone(String raw) =>
      raw.replaceAll(RegExp(r'\s+'), '').replaceAll('-', '');

  Future<void> _submit() async {
    final phone = _normalizePhone(_phone.text);
    final password = _password.text.trim();

    if (phone.isEmpty || password.length < 6) {
      setState(() => _error = 'Téléphone et mot de passe (6 car. min.) requis.');
      return;
    }
    if (!_loginMode && _name.text.trim().length < 2) {
      setState(() => _error = 'Indiquez votre prénom et nom.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final auth = ref.read(authControllerProvider.notifier);
      if (_loginMode) {
        await auth.login(phone: phone, password: password);
      } else {
        await auth.register(
          fullName: _name.text.trim(),
          phone: phone,
          password: password,
          role: _proMode ? UserRole.pro : UserRole.client,
          referralCode: _referral.text.trim().isEmpty
              ? null
              : _referral.text.trim(),
        );
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Impossible de continuer. Réessayez.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: -60,
            left: -60,
            child: _blob(220, AppColors.surfaceContainer.withValues(alpha: 0.5)),
          ),
          Positioned(
            bottom: -80,
            right: -80,
            child: _blob(300, AppColors.primaryFixed.withValues(alpha: 0.4)),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const BrandLogo(size: 116)
                        .animate()
                        .scale(duration: 500.ms, curve: Curves.easeOutBack),
                    const SizedBox(height: 24),
                    Text(
                      _loginMode ? 'Connexion DjorsiT' : 'Bienvenue sur DjorsiT',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            fontSize: 28,
                            letterSpacing: -0.5,
                          ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'La propreté à portée de main.',
                      style: TextStyle(
                        color: AppColors.onSurfaceVariant,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 32),
                    NeoContainer(
                      padding: const EdgeInsets.all(28),
                      radius: 28,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (!_loginMode) ...[
                            _label('Prénom et Nom'),
                            const SizedBox(height: 8),
                            NeoTextField(
                              controller: _name,
                              hint: 'Ex: Moussa Koné',
                              icon: Symbols.person,
                            ),
                            const SizedBox(height: 20),
                          ],
                          _label('Numéro de téléphone'),
                          const SizedBox(height: 8),
                          NeoTextField(
                            controller: _phone,
                            hint: '+225 01 23 45 67 89',
                            icon: Symbols.call,
                            keyboardType: TextInputType.phone,
                          ),
                          const SizedBox(height: 20),
                          _label('Mot de passe'),
                          const SizedBox(height: 8),
                          NeoTextField(
                            controller: _password,
                            hint: 'Minimum 6 caractères',
                            icon: Symbols.lock,
                            obscureText: true,
                          ),
                          if (!_loginMode) ...[
                            const SizedBox(height: 20),
                            _label('Code parrainage (optionnel)'),
                            const SizedBox(height: 8),
                            NeoTextField(
                              controller: _referral,
                              hint: 'Ex: CLEAN2000',
                              icon: Symbols.card_giftcard,
                            ),
                            const SizedBox(height: 20),
                            _roleToggle(),
                          ],
                          if (_error != null) ...[
                            const SizedBox(height: 16),
                            Text(
                              _error!,
                              style: const TextStyle(
                                color: AppColors.error,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),
                          NeoPrimaryButton(
                            label: _loading
                                ? 'Patientez...'
                                : (_loginMode ? 'Se connecter' : 'Commencer'),
                            icon: _loginMode ? Symbols.login : Symbols.arrow_forward,
                            onTap: _loading ? null : _submit,
                          ),
                          const SizedBox(height: 16),
                          Center(
                            child: TextButton(
                              onPressed: _loading
                                  ? null
                                  : () => setState(() {
                                        _loginMode = !_loginMode;
                                        _error = null;
                                      }),
                              child: Text(
                                _loginMode
                                    ? 'Pas encore de compte ? S\'inscrire'
                                    : 'Déjà un compte ? Se connecter',
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const _LegalNote(),
                        ],
                      ),
                    ).animate().fadeIn(delay: 200.ms).moveY(begin: 20, end: 0),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(left: 4),
        child: Text(
          text,
          style: const TextStyle(
            color: AppColors.onSurface,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      );

  Widget _roleToggle() {
    return Row(
      children: [
        Expanded(
          child: _roleChip('Client', !_proMode, () => setState(() => _proMode = false)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _roleChip('Professionnel', _proMode, () => setState(() => _proMode = true)),
        ),
      ],
    );
  }

  Widget _roleChip(String label, bool selected, VoidCallback onTap) {
    return NeoTappable(
      onTap: onTap,
      selected: selected,
      radius: 14,
      padding: const EdgeInsets.symmetric(vertical: 12),
      alignment: Alignment.center,
      child: Text(
        label,
        style: TextStyle(
          color: selected ? AppColors.primary : AppColors.onSurfaceVariant,
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _blob(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

class _LegalNote extends StatelessWidget {
  const _LegalNote();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text.rich(
        TextSpan(
          text: 'En continuant, vous acceptez nos ',
          style: const TextStyle(
            color: AppColors.onSurfaceVariant,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
          children: [
            TextSpan(
              text: 'Conditions',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                decoration: TextDecoration.underline,
                decorationColor: AppColors.primary,
              ),
            ),
            const TextSpan(text: '.'),
          ],
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
