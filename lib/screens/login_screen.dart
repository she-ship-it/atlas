import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../models/user.dart';
import '../providers/app_providers.dart';
import '../services/local_storage.dart';
import '../widgets/app_logo.dart';
import '../widgets/password_field.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    // Phase 1: UI only. Phase 2 replaces this with Firebase Auth.
    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter your email and password')),
      );
      return;
    }
    final String email = _email.text.trim();
    final String password = _password.text;

    // Phase 1: the password created in "Create account" is the only valid
    // password. No demo fallback. Phase 2 replaces this with Firebase Auth.
    final Map<String, String>? credentials = LocalStorage.loadCredentials();
    if (credentials == null || credentials.isEmpty) {
      final bool hasProfile = LocalStorage.loadUser() != null;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            hasProfile
                ? 'No password saved for this account. Create an account again to set one.'
                : 'No account found. Create an account first.',
          ),
        ),
      );
      return;
    }
    final String savedPassword = credentials.values.first;
    if (password != savedPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Incorrect password')),
      );
      return;
    }

    final AppUser saved = ref.read(currentUserProvider);

    // Use the saved account when the email matches. Otherwise build a name
    // from the entered email so the profile is never stuck on sample data.
    final AppUser user = saved.email.toLowerCase() == email.toLowerCase()
        ? saved
        : AppUser(
            id: saved.id,
            name: _nameFromEmail(email),
            email: email,
            initials: _initials(_nameFromEmail(email)),
            avatarColor: AppColors.watermelon,
            isMe: true,
          );

    ref.read(currentUserProvider.notifier).state = user;
    ref.read(isLoggedInProvider.notifier).state = true;
    ref.read(navIndexProvider.notifier).state = 0;
  }

  String _nameFromEmail(String email) {
    final String local = email.split('@').first;
    final List<String> parts = local
        .split(RegExp(r'[._\-]+'))
        .where((String part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'Student';
    return parts
        .map(
          (String part) => part[0].toUpperCase() + part.substring(1),
        )
        .join(' ');
  }

  String _initials(String name) {
    final List<String> parts = name.split(' ');
    if (parts.length == 1) return parts.first.substring(0, 2).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpace.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const SizedBox(height: AppSpace.xl),
                  const AppLogo(size: 88),
                  const SizedBox(height: AppSpace.lg),
                  const Text(
                    'Atlas',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppText.headingFont,
                      fontSize: 36,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: AppSpace.sm),
                  const Text(
                    'Everything about your project, in one place.',
                    textAlign: TextAlign.center,
                    style: AppText.caption,
                  ),
                  const SizedBox(height: AppSpace.xl + AppSpace.md),
                  Text('Email', style: AppText.captionBold),
                  const SizedBox(height: AppSpace.sm),
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      hintText: 'you@school.edu',
                      prefixIcon: Icon(Icons.mail_outline, size: 20),
                    ),
                  ),
                  const SizedBox(height: AppSpace.lg),
                  Text('Password', style: AppText.captionBold),
                  const SizedBox(height: AppSpace.sm),
                  PasswordField(controller: _password),
                  const SizedBox(height: AppSpace.xl),
                  FilledButton(
                    onPressed: _submit,
                    child: const Text('Log In'),
                  ),
                  const SizedBox(height: AppSpace.lg),
                  Center(
                    child: GestureDetector(
                      onTap: () =>
                          ref.read(authPageProvider.notifier).state = 1,
                      child: RichText(
                        text: const TextSpan(
                          style: AppText.caption,
                          children: <TextSpan>[
                            TextSpan(text: 'New here? '),
                            TextSpan(
                              text: 'Create an account',
                              style: TextStyle(
                                fontFamily: AppText.bodyFont,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.mocha,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSpace.xxl),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
