import 'package:flutter/material.dart';

import '../../../core/widgets/status_badge.dart';
import '../../../data/models.dart';

/// Badge de type d'intervention (couleur selon catégorie).
class InterventionTypeBadge extends StatelessWidget {
  const InterventionTypeBadge({super.key, required this.type});
  final InterventionSlotType type;

  @override
  Widget build(BuildContext context) {
    return switch (type) {
      InterventionSlotType.residentiel => StatusBadge.success('Résidentiel'),
      InterventionSlotType.bureaux => StatusBadge.primary('Bureaux'),
      InterventionSlotType.vitres => StatusBadge.tertiary('Vitres'),
      InterventionSlotType.urgent => StatusBadge.tertiary('Urgent'),
      InterventionSlotType.regulier => StatusBadge.neutral('Régulier'),
      InterventionSlotType.libre => StatusBadge.neutral('Libre'),
      InterventionSlotType.pause => StatusBadge.neutral('Pause'),
    };
  }
}
