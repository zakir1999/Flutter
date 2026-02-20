import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/task_model.dart';

/// ═══════════════════════════════════════════════
/// Priority Badge — High / Medium / Low দেখানোর জন্য
/// ═══════════════════════════════════════════════
class PriorityBadge extends StatelessWidget {
  final Priority priority;
  final bool small;

  const PriorityBadge({
    super.key,
    required this.priority,
    this.small = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = switch (priority) {
      Priority.low => PriorityColors.low,
      Priority.medium => PriorityColors.medium,
      Priority.high => PriorityColors.high,
    };

    final label = switch (priority) {
      Priority.low => 'Low',
      Priority.medium => 'Med',
      Priority.high => 'High',
    };

    final icon = switch (priority) {
      Priority.low => Icons.arrow_downward_rounded,
      Priority.medium => Icons.remove_rounded,
      Priority.high => Icons.arrow_upward_rounded,
    };

    if (small) {
      return Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 16),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}