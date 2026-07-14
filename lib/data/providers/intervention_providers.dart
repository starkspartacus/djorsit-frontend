import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../api/api.dart';
import '../../features/auth/auth_controller.dart';
import '../api_mappers.dart';
import '../models.dart';

/// Détail d'une intervention pour l'écran de suivi.
class InterventionDetail {
  const InterventionDetail({
    required this.id,
    required this.reference,
    required this.serviceName,
    required this.status,
    required this.progress,
    required this.proName,
    required this.proPhone,
    required this.proAvatarUrl,
    required this.destinationAddress,
    required this.timeline,
    required this.mediaUrls,
  });

  final String id;
  final String reference;
  final String serviceName;
  final String status;
  final double progress;
  final String proName;
  final String? proPhone;
  final String? proAvatarUrl;
  final String? destinationAddress;
  final List<TimelineStep> timeline;
  final List<String> mediaUrls;

  factory InterventionDetail.fromApi(Map<String, dynamic> json) {
    final status = (json['status'] ?? 'scheduled') as String;
    final progress = ((json['progress'] as num?) ?? 0) / 100.0;
    final dest = json['destination'] as Map?;
    final timelineRaw = json['timeline'] as List? ?? const [];

    final steps = _buildTimeline(status, progress, timelineRaw);

    return InterventionDetail(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      reference: (json['reference'] ?? '') as String,
      serviceName: (json['serviceName'] ?? 'Intervention') as String,
      status: status,
      progress: progress.clamp(0.0, 1.0),
      proName: (json['proName'] ?? 'Expert DjorsiT') as String,
      proPhone: json['proPhone'] as String?,
      proAvatarUrl: json['proAvatarUrl'] as String?,
      destinationAddress: dest?['address'] as String?,
      timeline: steps,
      mediaUrls: (json['mediaUrls'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }

  static List<TimelineStep> _buildTimeline(
    String status,
    double progress,
    List timelineRaw,
  ) {
    const ordered = ['scheduled', 'en_route', 'in_progress', 'completed'];
    final labels = {
      'scheduled': 'Intervention planifiée',
      'en_route': 'Expert en route',
      'in_progress': 'Intervention en cours',
      'completed': 'Terminé',
    };

    final currentIdx = ordered.indexOf(status);
    final idx = currentIdx >= 0 ? currentIdx : 0;

    String? subtitleFor(int i) {
      if (timelineRaw.isEmpty) return null;
      for (final raw in timelineRaw) {
        final step = Map<String, dynamic>.from(raw as Map);
        if (step['status'] == ordered[i]) {
          final label = step['label'] as String?;
          if (label != null && label.isNotEmpty) return label;
          return ApiMappers.formatDateTime(step['at']);
        }
      }
      return null;
    }

    return [
      for (var i = 0; i < ordered.length; i++)
        TimelineStep(
          title: labels[ordered[i]]!,
          subtitle: i <= idx ? subtitleFor(i) : null,
          state: i < idx
              ? TimelineState.done
              : i == idx
                  ? TimelineState.active
                  : TimelineState.future,
          progress: i == idx && ordered[i] == 'in_progress' ? progress : null,
        ),
    ];
  }
}

/// Intervention active (en cours ou en route), sinon la plus récente.
final activeInterventionProvider =
    FutureProvider.autoDispose<InterventionDetail?>((ref) async {
  ref.watch(authControllerProvider.select((s) => s.status));
  final raw =
      await ref.read(interventionsApiProvider).list(query: {'limit': 10});
  final items = raw is Map
      ? (raw['items'] as List? ?? const [])
      : raw is List
          ? raw
          : const [];

  if (items.isEmpty) return null;

  Map<String, dynamic>? pick;
  for (final item in items) {
    final map = Map<String, dynamic>.from(item as Map);
    final st = map['status'] as String?;
    if (st == 'in_progress' || st == 'en_route') {
      pick = map;
      break;
    }
  }
  pick ??= Map<String, dynamic>.from(items.first as Map);
  return InterventionDetail.fromApi(pick);
});

/// Détail d'une intervention par id (navigation future).
final interventionByIdProvider =
    FutureProvider.autoDispose.family<InterventionDetail, String>((ref, id) async {
  final raw = await ref.read(interventionsApiProvider).byId(id);
  return InterventionDetail.fromApi(Map<String, dynamic>.from(raw as Map));
});
