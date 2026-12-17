import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../data/sample_data.dart';
import '../models/user.dart';
import '../providers/app_providers.dart';
import '../services/local_storage.dart';
import '../widgets/app_logo.dart';
import '../widgets/password_field.dart';

class CreateAccountScreen extends ConsumerStatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  ConsumerState<CreateAccountScreen> createState() =>
      _CreateAccountScreenState();
}

class _CreateAccountScreenState extends ConsumerState<CreateAccountScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  bool _passwordHasSpace = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final bool hasSpace = _password.text.contains(RegExp(r'\s'));
    setState(() => _passwordHasSpace = hasSpace);
    if (hasSpace) return;
    if (!_formKey.currentState!.validate()) return;

    final String name = _name.text.trim();
    final String email = _email.text.trim();

    // Phase 1: local credentials only. Phase 2 uses Firebase Auth.
    await LocalStorage.saveCredentials(email, _password.text);
    ref.read(currentUserProvider.notifier).state = AppUser(
      id: SampleData.meId,
      name: name,
      email: email,
      initials: _initials(name),
      avatarColor: AppColors.watermelon,
      isMe: true,
    );
    ref.read(isLoggedInProvider.notifier).state = true;
    ref.read(navIndexProvider.notifier).state = 0;
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Enter your name';
    return null;
  }

  String? _validateEmail(String? value) {
    final String email = value?.trim() ?? '';
    if (email.isEmpty) return 'Enter your email';
    if (!email.contains('@') || !email.contains('.')) {
      return 'Enter a valid email';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final String password = value ?? '';
    if (password.isEmpty) return 'Enter a password';
    if (password.length < 8) return 'Use at least 8 characters';
    if (password.length > 20) return 'Use 20 characters or fewer';
    return null;
  }

  String? _validateConfirm(String? value) {
    if (value == null || value.isEmpty) return 'Confirm your password';
    if (value != _password.text) return 'Passwords do not match';
    return null;
  }

  String _initials(String name) {
    final List<String> parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      final String first = parts.first;
      return first.substring(0, first.length > 2 ? 2 : first.length)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back to log in',
          onPressed: () => ref.read(authPageProvider.notifier).state = 0,
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpace.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const AppLogo(size: 72),
                    const SizedBox(height: AppSpace.lg),
                    const Text(
                      'Create account',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: AppText.headingFont,
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: AppSpace.sm),
                    const Text(
                      'Start organizing your school projects.',
                      textAlign: TextAlign.center,
                      style: AppText.caption,
                    ),
                    const SizedBox(height: AppSpace.xl),
                    Text('Full name', style: AppText.captionBold),
                    const SizedBox(height: AppSpace.sm),
                    TextFormField(
                      controller: _name,
                      validator: _validateName,
                      decoration: const InputDecoration(
                        hintText: 'Juan Dela Cruz',
                        prefixIcon: Icon(Icons.person_outline, size: 20),
                      ),
                    ),
                    const SizedBox(height: AppSpace.lg),
                    Text('Email', style: AppText.captionBold),
                    const SizedBox(height: AppSpace.sm),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      validator: _validateEmail,
                      decoration: const InputDecoration(
                        hintText: 'you@school.edu',
                        prefixIcon: Icon(Icons.mail_outline, size: 20),
                      ),
                    ),
                    const SizedBox(height: AppSpace.lg),
                    Text('Password', style: AppText.captionBold),
                    const SizedBox(height: AppSpace.sm),
                    PasswordField(
                      controller: _password,
                      validator: _validatePassword,
                      maxLength: 20,
                      onChanged: (String value) => setState(
                        () => _passwordHasSpace = value.contains(RegExp(r'\s')),
                      ),
                    ),
                    if (_passwordHasSpace)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpace.xs),
                        child: Text(
                          'Spaces are not allowed',
                          style: AppText.caption.copyWith(color: AppColors.late),
                        ),
                      ),
                    const SizedBox(height: AppSpace.lg),
                    Text('Confirm password', style: AppText.captionBold),
                    const SizedBox(height: AppSpace.sm),
                    PasswordField(
                      controller: _confirm,
                      hint: 'Re-enter your password',
                      validator: _validateConfirm,
                      maxLength: 20,
                    ),
                    const SizedBox(height: AppSpace.xl),
                    FilledButton(
                      onPressed: _submit,
                      child: const Text('Create account'),
                    ),
                    const SizedBox(height: AppSpace.lg),
                    Center(
                      child: GestureDetector(
                        onTap: () =>
                            ref.read(authPageProvider.notifier).state = 0,
                        child: RichText(
                          text: const TextSpan(
                            style: AppText.caption,
                            children: <TextSpan>[
                              TextSpan(text: 'Already have an account? '),
                              TextSpan(
                                text: 'Log in',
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
      ),
    );
  }
}
