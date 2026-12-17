import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../models/user.dart';
import '../providers/app_providers.dart';
import 'app_logo.dart';
import 'avatar.dart';
import 'responsive.dart';

/// Phone: bottom navigation. Desktop: left sidebar. Same screens either way.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.body, this.floatingActionButton});

  final Widget body;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int index = ref.watch(navIndexProvider);
    final bool mobile = Responsive.isMobile(context);

    void select(int value) {
      ref.read(selectedProjectIdProvider.notifier).state = null;
      ref.read(navIndexProvider.notifier).state = value;
    }

    if (mobile) {
      return Scaffold(
        body: body,
        floatingActionButton: floatingActionButton,
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: index,
          onTap: select,
          backgroundColor: AppColors.card,
          selectedItemColor: AppColors.mocha,
          unselectedItemColor: AppColors.muted,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      );
    }

    final AppUser me = ref.watch(currentUserProvider);

    return Scaffold(
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            width: AppSpace.sidebarWidth,
            color: AppColors.mocha,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.lg + 4,
                  AppSpace.xl + 4,
                  AppSpace.lg + 4,
                  AppSpace.lg + 4,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const Row(
                      children: <Widget>[
                        AppLogo(size: 36),
                        SizedBox(width: AppSpace.md),
                        Text(
                          'Atlas',
                          style: TextStyle(
                            fontFamily: AppText.headingFont,
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: AppColors.cream,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    _SidebarItem(
                      icon: Icons.home_outlined,
                      label: 'Home',
                      selected: index == 0,
                      onTap: () => select(0),
                    ),
                    const SizedBox(height: 6),
                    _SidebarItem(
                      icon: Icons.person_outline,
                      label: 'Profile',
                      selected: index == 1,
                      onTap: () => select(1),
                    ),
                    const Spacer(),
                    Row(
                      children: <Widget>[
                        Avatar(user: me, size: 40, showBorder: true),
                        const SizedBox(width: AppSpace.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                me.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: AppText.bodyFont,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.cream,
                                ),
                              ),
                              Text(
                                me.email,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: AppText.bodyFont,
                                  fontSize: 12,
                                  color: Color(0xFFD9CBB9),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(child: body),
        ],
      ),
      floatingActionButton: floatingActionButton,
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = selected ? AppColors.mocha : AppColors.sand;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        height: AppSpace.tapTarget,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: selected ? AppColors.sand : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 20, color: color),
            const SizedBox(width: AppSpace.md),
            Text(
              label,
              style: TextStyle(
                fontFamily: AppText.bodyFont,
                fontSize: 15,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
