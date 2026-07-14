import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../api/api.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/neo.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/media_upload_card.dart';
import '../../core/widgets/neo_button.dart';
import '../../core/widgets/neo_container.dart';
import '../../core/widgets/neo_text_field.dart';
import 'booking_flow_controller.dart';

class DiagnosticScreen extends ConsumerStatefulWidget {
  const DiagnosticScreen({super.key});

  @override
  ConsumerState<DiagnosticScreen> createState() => _DiagnosticScreenState();
}

class _DiagnosticScreenState extends ConsumerState<DiagnosticScreen> {
  final _description = TextEditingController();
  bool _loading = false;
  String? _error;

  static const _materials = [
    'Tissu synthétique',
    'Cuir',
    'Alcantara',
    'Bois',
    'Marbre',
  ];
  String _material = _materials.first;

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    final flow = ref.read(bookingFlowProvider.notifier);
    final current = ref.read(bookingFlowProvider);
    flow.setDiagnosticDraft(
      material: _material,
      description: _description.text.trim().isEmpty ? null : _description.text.trim(),
      mediaUrls: current.mediaUrls,
    );

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final queued = await flow.submitDiagnostic();
      if (mounted) {
        if (queued) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(offlineQueuedMessage('/diagnostics')),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        context.push('/booking/agenda');
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Impossible d\'enregistrer le diagnostic.');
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
              child: TitleTopBar(
                title: 'Diagnostic',
                titleColor: AppColors.primary,
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  const _Stepper(current: 1),
                  const SizedBox(height: 28),
                  Text(
                    flow.objectType,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Dites-nous en plus sur la nature de la tache.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.onSurfaceVariant,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 28),
                  MediaUploadCard(
                    route: UploadRoute.diagnosticMedia,
                    title: 'Photo ou vidéo de la tache',
                    subtitle:
                        'Ajoutez des visuels pour aider le pro à préparer l’intervention.',
                    maxImages: 5,
                    maxVideos: 2,
                    initialUrls: flow.mediaUrls,
                    onUrlsChanged: (urls) => ref
                        .read(bookingFlowProvider.notifier)
                        .setDiagnosticDraft(mediaUrls: urls),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'Détails optionnels',
                    style: TextStyle(
                      color: AppColors.onSurface,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  NeoTextField(
                    controller: _description,
                    hint:
                        "Décrivez l'origine de la tache (café, huile, encre...) si vous la connaissez.",
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  _MaterialSelector(
                    value: _material,
                    options: _materials,
                    onChanged: (v) => setState(() => _material = v),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      _error!,
                      style: const TextStyle(
                        color: AppColors.error,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const SizedBox(height: 28),
                  NeoPrimaryButton(
                    label: _loading ? 'Enregistrement...' : 'Continuer',
                    icon: Symbols.arrow_forward,
                    onTap: _loading ? null : _continue,
                  ),
                ]
                    .animate(interval: 50.ms)
                    .fadeIn(duration: 260.ms)
                    .moveY(begin: 10, end: 0),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.current});
  final int current;

  static const _labels = ['Objet', 'Diagnostic', 'Date'];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < 3; i++) ...[
          _StepDot(index: i, current: current, label: _labels[i]),
          if (i < 2)
            Expanded(
              child: Container(
                height: 8,
                margin: const EdgeInsets.only(bottom: 22),
                decoration: Neo.pressed(radius: 999),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: i < current ? 1 : 0.0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({required this.index, required this.current, required this.label});
  final int index;
  final int current;
  final String label;

  @override
  Widget build(BuildContext context) {
    final done = index < current;
    final active = index == current;
    final highlight = done || active;
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: highlight ? Neo.pressed(radius: 20) : Neo.raised(radius: 20, intensity: 0.7),
          child: done
              ? const Icon(Symbols.check, size: 20, color: AppColors.primary)
              : Text(
                  '${index + 1}',
                  style: TextStyle(
                    color: highlight ? AppColors.primary : AppColors.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            color: highlight ? AppColors.primary : AppColors.onSurfaceVariant,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _MaterialSelector extends StatelessWidget {
  const _MaterialSelector({
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return NeoTappable(
      radius: 16,
      padding: const EdgeInsets.all(16),
      onTap: () async {
        final picked = await showModalBottomSheet<String>(
          context: context,
          builder: (ctx) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final o in options)
                  ListTile(
                    title: Text(o),
                    trailing: o == value ? const Icon(Symbols.check) : null,
                    onTap: () => Navigator.pop(ctx, o),
                  ),
              ],
            ),
          ),
        );
        if (picked != null) onChanged(picked);
      },
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Matière du siège',
                  style: TextStyle(
                    color: AppColors.onSurfaceVariant,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Symbols.expand_more, color: AppColors.primary),
        ],
      ),
    );
  }
}
