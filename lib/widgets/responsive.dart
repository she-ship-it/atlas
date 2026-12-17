import 'package:flutter/widgets.dart';

import '../core/constants.dart';

/// One place for the phone / desktop breakpoint logic.
class Responsive {
  Responsive._();

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < AppSpace.breakpoint;

  static bool isDesktop(BuildContext context) => !isMobile(context);

  /// Constrains content to a readable width and centres it on desktop.
  static Widget centered({
    required BuildContext context,
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(AppSpace.lg),
    double maxWidth = AppSpace.contentMaxWidth,
  }) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
