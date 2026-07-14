import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/neo.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/intervention_media_section.dart';
import '../../core/widgets/neo_button.dart';
import '../../core/widgets/neo_container.dart';
import '../../data/models.dart';
import '../../data/providers/intervention_providers.dart';

class InterventionTrackingScreen extends ConsumerWidget {
  const InterventionTrackingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final intervention = ref.watch(activeInterventionProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: TitleTopBar(title: "Suivi d'intervention"),
            ),
            Expanded(
              child: intervention.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
                error: (_, __) => Center(
                  child: TextButton(
                    onPressed: () => ref.invalidate(activeInterventionProvider),
                    child: const Text('Réessayer'),
                  ),
                ),
                data: (detail) {
                  if (detail == null) {
                    return const Center(
                      child: Text(
                        'Aucune intervention active pour le moment.',
                        style: TextStyle(color: AppColors.onSurfaceVariant),
                      ),
                    );
                  }
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      _MapCard(address: detail.destinationAddress),
                      const SizedBox(height: 20),
                      _ProCard(
                        name: detail.proName,
                        phone: detail.proPhone,
                        avatarUrl: detail.proAvatarUrl,
                      ),
                      const SizedBox(height: 20),
                      if (detail.mediaUrls.isNotEmpty)
                        InterventionMediaSection(
                          mediaUrls: detail.mediaUrls,
                          readOnly: true,
                          onMediaAdded: (_) {},
                        ),
                      if (detail.mediaUrls.isNotEmpty) const SizedBox(height: 20),
                      _TimelineCard(steps: detail.timeline),
                    ]
                        .animate(interval: 90.ms)
                        .fadeIn(duration: 320.ms)
                        .moveY(begin: 14, end: 0),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapCard extends StatelessWidget {
  const _MapCard({this.address});
  final String? address;

  @override
  Widget build(BuildContext context) {
    return NeoContainer(
      radius: 28,
      padding: const EdgeInsets.all(8),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: Container(
          decoration: Neo.pressed(radius: 22).copyWith(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFDDE1EA), Color(0xFFE8EAF0)],
            ),
          ),
          child: Stack(
            children: [
              CustomPaint(size: Size.infinite, painter: _RoadsPainter()),
              if (address != null)
                Positioned(
                  left: 16,
                  bottom: 16,
                  right: 16,
                  child: Text(
                    address!,
                    style: const TextStyle(
                      color: AppColors.onSurfaceVariant,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              Align(
                alignment: const Alignment(0.1, -0.1),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                      ),
                    )
                        .animate(onPlay: (c) => c.repeat())
                        .scaleXY(begin: 0.6, end: 1.2, duration: 1400.ms)
                        .fadeOut(),
                    Container(
                      width: 52,
                      height: 52,
                      decoration: Neo.raised(radius: 26),
                      alignment: Alignment.center,
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: Neo.pressed(radius: 19),
                        alignment: Alignment.center,
                        child: const Icon(Symbols.directions_car,
                            color: AppColors.primary, size: 20, fill: 1),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoadsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.6)
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final p1 = Path()
      ..moveTo(0, size.height * 0.7)
      ..quadraticBezierTo(size.width * 0.4, size.height * 0.5, size.width, size.height * 0.6);
    final p2 = Path()
      ..moveTo(size.width * 0.3, 0)
      ..lineTo(size.width * 0.5, size.height);
    canvas.drawPath(p1, paint);
    canvas.drawPath(p2, paint..color = Colors.white.withValues(alpha: 0.4));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ProCard extends StatelessWidget {
  const _ProCard({
    required this.name,
    this.phone,
    this.avatarUrl,
  });
  final String name;
  final String? phone;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    return NeoContainer(
      radius: 20,
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: Neo.pressed(radius: 28).copyWith(
              gradient: avatarUrl == null
                  ? const LinearGradient(
                      colors: [AppColors.primaryContainer, AppColors.tertiary],
                    )
                  : null,
              image: avatarUrl != null
                  ? DecorationImage(
                      image: NetworkImage(avatarUrl!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            alignment: Alignment.center,
            child: avatarUrl == null
                ? const Icon(Symbols.engineering, color: Colors.white, size: 30, fill: 1)
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: AppColors.onSurface,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Expert DjorsiT',
                  style: TextStyle(
                    color: AppColors.onSurfaceVariant,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (phone != null && phone!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    phone!,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          NeoIconButton(
            icon: Symbols.call,
            iconColor: AppColors.primary,
            size: 44,
            fill: 1,
            round: true,
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

class _TimelineCard extends StatelessWidget {
  const _TimelineCard({required this.steps});
  final List<TimelineStep> steps;

  @override
  Widget build(BuildContext context) {
    return NeoContainer(
      radius: 20,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Statut de l'intervention",
            style: TextStyle(
              color: AppColors.onSurface,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 24),
          for (int i = 0; i < steps.length; i++)
            _TimelineRow(step: steps[i], isLast: i == steps.length - 1),
        ],
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.step, required this.isLast});
  final TimelineStep step;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final active = step.state == TimelineState.active;
    final done = step.state == TimelineState.done;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              _dot(done, active),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 4,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    decoration: Neo.pressed(radius: 999).copyWith(
                      color: done ? AppColors.primary.withValues(alpha: 0.4) : null,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Opacity(
                    opacity: step.state == TimelineState.future ? 0.6 : 1,
                    child: Text(
                      step.title,
                      style: TextStyle(
                        color: active ? AppColors.primary : AppColors.onSurface,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (step.subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      step.subtitle!,
                      style: const TextStyle(
                        color: AppColors.onSurfaceVariant,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                  if (active && step.progress != null) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 12,
                            decoration: Neo.pressed(radius: 999),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: FractionallySizedBox(
                                widthFactor: step.progress!,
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
                        const SizedBox(width: 8),
                        Text(
                          '${(step.progress! * 100).round()}%',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dot(bool done, bool active) {
    if (done) {
      return Container(
        width: 36,
        height: 36,
        decoration: Neo.pressed(radius: 18),
        alignment: Alignment.center,
        child: const Icon(Symbols.check, size: 18, color: AppColors.primary),
      );
    }
    if (active) {
      return Container(
        width: 36,
        height: 36,
        decoration: Neo.raised(radius: 18),
        alignment: Alignment.center,
        child: Container(
          width: 12,
          height: 12,
          decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
        )
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .scaleXY(begin: 0.8, end: 1.2, duration: 800.ms),
      );
    }
    return Container(
      width: 36,
      height: 36,
      decoration: Neo.pressed(radius: 18),
      alignment: Alignment.center,
      child: Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: AppColors.onSurfaceVariant.withValues(alpha: 0.4),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
