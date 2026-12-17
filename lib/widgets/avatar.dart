import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../models/user.dart';

/// Round initials avatar. Size 40 is the default everywhere.
class Avatar extends StatelessWidget {
  const Avatar({
    super.key,
    required this.user,
    this.size = 40,
    this.showBorder = false,
  });

  final AppUser? user;
  final double size;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final String initials = user?.initials ?? '?';
    final Color background = user?.avatarColor ?? AppColors.border;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
        border: showBorder
            ? Border.all(color: AppColors.card, width: 2)
            : null,
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          fontFamily: AppText.bodyFont,
          fontSize: size * 0.36,
          fontWeight: FontWeight.w700,
          color: background == AppColors.mocha
              ? AppColors.cream
              : AppColors.ink,
        ),
      ),
    );
  }
}

/// Overlapping avatars used on project cards and member lists.
class AvatarStack extends StatelessWidget {
  const AvatarStack({super.key, required this.users, this.max = 4});

  final List<AppUser> users;
  final int max;

  @override
  Widget build(BuildContext context) {
    final List<AppUser> shown = users.take(max).toList();
    final bool hasOverflow = users.length > max;
    // A Stack needs bounded dimensions, so compute the width explicitly.
    final double width = hasOverflow
        ? shown.length * 22.0 + 32
        : (shown.length - 1) * 22.0 + 32;
    return SizedBox(
      width: width < 0 ? 0 : width,
      height: 32,
      child: Stack(
        children: <Widget>[
          for (int i = 0; i < shown.length; i++)
            Positioned(
              left: i * 22.0,
              child: Avatar(user: shown[i], size: 32, showBorder: true),
            ),
          if (hasOverflow)
            Positioned(
              left: shown.length * 22.0,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.softGreen,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.card, width: 2),
                ),
                alignment: Alignment.center,
                child: Text(
                  '+${users.length - max}',
                  style: AppText.captionBold,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Small "You" / "Owner" / "Member" pill.
class RoleChip extends StatelessWidget {
  const RoleChip({super.key, required this.label, this.filled = false});

  final String label;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 24),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: filled ? AppColors.mocha : AppColors.softGreen,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: filled ? AppText.onMochaBold : AppText.captionBold,
      ),
    );
  }
}
