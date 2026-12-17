import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/theme.dart';

/// Thin progress bar. The fill is always the watermelon accent.
class ProgressBar extends StatelessWidget {
  const ProgressBar({super.key, required this.value, this.height = 8});

  /// 0.0 to 1.0
  final double value;
  final double height;

  @override
  Widget build(BuildContext context) {
    final double clamped = value.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: SizedBox(
        height: height,
        child: LinearProgressIndicator(
          value: clamped,
          backgroundColor: AppColors.border.withValues(alpha: 0.6),
          color: AppColors.watermelon,
          minHeight: height,
        ),
      ),
    );
  }
}
