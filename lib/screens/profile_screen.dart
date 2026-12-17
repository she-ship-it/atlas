import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants.dart';
import '../core/project_math.dart';
import '../core/theme.dart';
import '../models/project.dart';
import '../models/task.dart';
import '../models/user.dart';
import '../providers/app_providers.dart';
import '../widgets/app_shell.dart';
import '../widgets/avatar.dart';
import '../widgets/responsive.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final TextEditingController _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _join() {
    final String code = _code.text.trim().toUpperCase();
    if (code.isEmpty) return;
    final List<Project> projects = ref.read(projectsProvider);
    final Project? match = <Project?>[
      for (final Project project in projects)
        if (project.inviteCode?.toUpperCase() == code) project,
    ].firstOrNull;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          match == null
              ? 'Invite code not found'
              : 'Joined ${match.name}',
        ),
      ),
    );
    if (match != null) _code.clear();
  }

  Future<void> _confirmLogout() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('Log out?', style: AppText.title),
        content: const Text(
          'Are you sure you want to log out?',
          style: AppText.body,
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Log out',
              style: TextStyle(color: AppColors.late),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    ref.read(isLoggedInProvider.notifier).state = false;
    ref.read(selectedProjectIdProvider.notifier).state = null;
    ref.read(navIndexProvider.notifier).state = 0;
  }

  @override
  Widget build(BuildContext context) {
    final AppUser me = ref.watch(currentUserProvider);
    final List<Project> projects = ref.watch(projectsProvider);
    final Map<String, List<Task>> tasks = ref.watch(tasksProvider);

    final int done = tasks.values
        .expand((List<Task> list) => list)
        .where((Task task) => task.isDone)
        .length;
    final int late = projects.where((Project project) {
      return ProjectMath.isProjectLate(
        project.dueDate,
        tasks[project.id] ?? const <Task>[],
      );
    }).length;

    return AppShell(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Responsive.centered(
            context: context,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const SizedBox(height: AppSpace.lg),
                Text('Profile', style: AppText.display),
                const SizedBox(height: AppSpace.lg),
                _Identity(me: me),
                const SizedBox(height: AppSpace.lg),
                Row(
                  children: <Widget>[
                    Expanded(child: _Stat(value: '${projects.length}', label: 'Projects')),
                    const SizedBox(width: AppSpace.md),
                    Expanded(child: _Stat(value: '$done', label: 'Tasks done')),
                    const SizedBox(width: AppSpace.md),
                    Expanded(child: _Stat(value: '$late', label: 'Late')),
                  ],
                ),
                const SizedBox(height: AppSpace.lg),
                _JoinCard(controller: _code, onJoin: _join),
                const SizedBox(height: AppSpace.lg),
                _SettingsCard(
                  reminders: ref.watch(deadlineRemindersProvider),
                  onReminders: (bool value) => ref
                      .read(deadlineRemindersProvider.notifier)
                      .state = value,
                  noteNotifications: ref.watch(noteNotificationsProvider),
                  onNoteNotifications: (bool value) => ref
                      .read(noteNotificationsProvider.notifier)
                      .state = value,
                  onLogOut: _confirmLogout,
                ),
                const SizedBox(height: AppSpace.xl),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Identity extends StatelessWidget {
  const _Identity({required this.me});

  final AppUser me;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Avatar(user: me, size: 56),
        const SizedBox(width: AppSpace.md),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(me.name, style: AppText.title),
            const SizedBox(height: 2),
            Text(me.email, style: AppText.caption),
          ],
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
        child: Column(
          children: <Widget>[
            Text(
              value,
              style: const TextStyle(
                fontFamily: AppText.headingFont,
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(label, style: AppText.caption),
          ],
        ),
      ),
    );
  }
}

class _JoinCard extends StatelessWidget {
  const _JoinCard({required this.controller, required this.onJoin});

  final TextEditingController controller;
  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('Join a group with an invite code', style: AppText.bodyBold),
            const SizedBox(height: AppSpace.md),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: controller,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      hintText: 'e.g. CAP-7K2Q',
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.sm),
                SizedBox(
                  height: AppSpace.tapTarget + 8,
                  child: FilledButton(
                    onPressed: onJoin,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(72, 52),
                    ),
                    child: const Text('Join'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({
    required this.reminders,
    required this.onReminders,
    required this.noteNotifications,
    required this.onNoteNotifications,
    required this.onLogOut,
  });

  final bool reminders;
  final ValueChanged<bool> onReminders;
  final bool noteNotifications;
  final ValueChanged<bool> onNoteNotifications;
  final VoidCallback onLogOut;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: <Widget>[
          CheckboxListTile(
            value: reminders,
            onChanged: (bool? value) => onReminders(value ?? false),
            title: Text('Deadline reminders', style: AppText.body),
            controlAffinity: ListTileControlAffinity.trailing,
          ),
          const Divider(height: 1),
          CheckboxListTile(
            value: noteNotifications,
            onChanged: (bool? value) => onNoteNotifications(value ?? false),
            title: Text('Note notifications', style: AppText.body),
            controlAffinity: ListTileControlAffinity.trailing,
          ),
          const Divider(height: 1),
          ListTile(
            onTap: onLogOut,
            title: const Text(
              'Log out',
              style: TextStyle(
                fontFamily: AppText.bodyFont,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.late,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
