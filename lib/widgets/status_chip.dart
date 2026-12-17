import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../models/enums.dart';

/// A status chip ALWAYS has a text label (no colour-only status).
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final TaskStatus status;

  @override
  Widget build(BuildContext context) {
    final Color background;
    final Color foreground;

    switch (status) {
      case TaskStatus.todo:
        background = AppColors.softGreen;
        foreground = AppColors.ink;
        break;
      case TaskStatus.inProgress:
        background = AppColors.softPink;
        foreground = AppColors.ink;
        break;
      case TaskStatus.done:
        background = AppColors.mocha;
        foreground = AppColors.cream;
        break;
    }

    return Container(
      constraints: const BoxConstraints(minHeight: 26),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontFamily: AppText.bodyFont,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: foreground,
        ),
      ),
    );
  }
}

/// The red "Late" badge used on overdue project cards.
class LateChip extends StatelessWidget {
  const LateChip({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 26),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.late,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: const Text(
        'Late',
        style: TextStyle(
          fontFamily: AppText.bodyFont,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// Small neutral badge, e.g. the "Group" badge in the detail header.
class NeutralChip extends StatelessWidget {
  const NeutralChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 26),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(label, style: AppText.captionBold),
    );
  }
}
