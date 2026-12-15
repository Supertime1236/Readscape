import 'package:flutter/material.dart';

import '../../domain/models/enums.dart';

Color statusColor(StoryStatus status) => switch (status) {
      StoryStatus.reading => const Color(0xFF4CAF50), // green
      StoryStatus.completed => const Color(0xFF2196F3), // blue
      StoryStatus.planToRead => const Color(0xFF9C27B0), // purple
      StoryStatus.dropped => const Color(0xFFE53935), // red
      StoryStatus.onHold => const Color(0xFFFF9800), // orange
    };

/// A small, filled, colored pill for the app's own [StoryStatus].
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final StoryStatus status;

  @override
  Widget build(BuildContext context) {
    final color = statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Text(
        status.label,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// A small neutral pill for a free-text label (e.g. the verbatim Notion
/// status), visually distinct from [StatusBadge] so the two never get
/// confused for each other.
class LabelBadge extends StatelessWidget {
  const LabelBadge({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: scheme.onSurfaceVariant,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
