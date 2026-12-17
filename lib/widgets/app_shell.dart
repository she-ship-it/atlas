import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../providers/app_providers.dart';
import 'app_logo.dart';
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

    return Scaffold(
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            width: 220,
            decoration: const BoxDecoration(
              color: AppColors.card,
              border: Border(right: BorderSide(color: AppColors.border)),
            ),
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppSpace.lg,
                      AppSpace.lg,
                      AppSpace.lg,
                      AppSpace.xl,
                    ),
                    child: Row(
                      children: <Widget>[
                        AppLogo(size: 30, showBackground: true),
                        SizedBox(width: AppSpace.sm),
                        Text('Atlas', style: AppText.title),
                      ],
                    ),
                  ),
                  _SidebarItem(
                    icon: Icons.home_outlined,
                    label: 'Home',
                    selected: index == 0,
                    onTap: () => select(0),
                  ),
                  _SidebarItem(
                    icon: Icons.person_outline,
                    label: 'Profile',
                    selected: index == 1,
                    onTap: () => select(1),
                  ),
                ],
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          height: AppSpace.tapTarget + 8,
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
          decoration: BoxDecoration(
            color: selected ? AppColors.mocha : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Row(
            children: <Widget>[
              Icon(
                icon,
                size: 20,
                color: selected ? AppColors.cream : AppColors.muted,
              ),
              const SizedBox(width: AppSpace.md),
              Text(
                label,
                style: TextStyle(
                  fontFamily: AppText.bodyFont,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: selected ? AppColors.cream : AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
