import 'package:flutter/material.dart';

import '../core/theme.dart';

/// The supplied Atlas compass-rose logo (cream on mocha).
/// Always rendered as a strict 1:1 square, never stretched into a rectangle.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 88, this.showBackground = true});

  final double size;
  final bool showBackground;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Atlas logo',
      // Align gives the child loose constraints so a stretched parent
      // (Column with crossAxisAlignment.stretch) cannot widen the square.
      child: Align(
        alignment: Alignment.center,
        child: SizedBox.square(
          dimension: size,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(size * 0.22),
            child: Image.asset(
              'assets/images/app_logo.png',
              width: size,
              height: size,
              fit: BoxFit.cover,
              alignment: Alignment.center,
              errorBuilder: (
                BuildContext context,
                Object error,
                StackTrace? stack,
              ) {
                return Container(
                  width: size,
                  height: size,
                  color: AppColors.mocha,
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.explore,
                    color: AppColors.cream,
                    size: size * 0.5,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
