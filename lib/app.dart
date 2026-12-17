import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme.dart';
import 'providers/app_providers.dart';
import 'screens/create_account_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/project_detail_screen.dart';

class AtlasApp extends StatelessWidget {
  const AtlasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Atlas',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const _Root(),
    );
  }
}

class _Root extends ConsumerWidget {
  const _Root();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool loggedIn = ref.watch(isLoggedInProvider);
    final int authPage = ref.watch(authPageProvider);
    final String? projectId = ref.watch(selectedProjectIdProvider);
    final int navIndex = ref.watch(navIndexProvider);

    if (!loggedIn) {
      return authPage == 0
          ? const LoginScreen()
          : const CreateAccountScreen();
    }
    if (projectId != null) {
      return ProjectDetailScreen(projectId: projectId);
    }
    return navIndex == 0 ? const HomeScreen() : const ProfileScreen();
  }
}
