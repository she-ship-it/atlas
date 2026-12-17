import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import 'responsive.dart';

/// Bottom sheet on mobile (<720px), centred dialog on desktop.
Future<T?> showAdaptiveSheet<T>({
  required BuildContext context,
  required Widget child,
}) {
  if (Responsive.isMobile(context)) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: SafeArea(child: child),
      ),
    );
  }

  return showDialog<T>(
    context: context,
    barrierDismissible: true,
    builder: (BuildContext dialogContext) => Dialog(
      backgroundColor: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: const BorderSide(color: AppColors.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: child,
      ),
    ),
  );
}

/// Shared header for the new task / new note sheets.
class SheetHeader extends StatelessWidget {
  const SheetHeader({super.key, required this.title, required this.onClose});

  final String title;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.md,
        AppSpace.lg,
        AppSpace.sm,
      ),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(title, style: AppText.title)),
          IconButton(
            onPressed: onClose,
            icon: const Icon(Icons.close, color: AppColors.muted),
            tooltip: 'Close',
            constraints: const BoxConstraints(
              minWidth: AppSpace.tapTarget,
              minHeight: AppSpace.tapTarget,
            ),
          ),
        ],
      ),
    );
  }
}
