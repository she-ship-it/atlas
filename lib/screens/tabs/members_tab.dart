import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants.dart';
import '../../core/project_math.dart';
import '../../core/theme.dart';
import '../../models/project.dart';
import '../../models/task.dart';
import '../../models/user.dart';
import '../../providers/app_providers.dart';
import '../../widgets/avatar.dart';
import '../../widgets/progress_bar.dart';

class MembersTab extends ConsumerWidget {
  const MembersTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Project? project = ref.watch(selectedProjectProvider);
    final List<Task> tasks = ref.watch(selectedTasksProvider);
    final Map<String, AppUser> users = ref.watch(usersProvider);
    final String meId = ref.watch(currentUserProvider).id;

    if (project == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (project.isGroup && project.inviteCode != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.md),
            child: Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
              decoration: BoxDecoration(
                color: AppColors.softPink,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.watermelon),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text('Invite code', style: AppText.caption),
                        const SizedBox(height: 2),
                        Text(project.inviteCode!, style: AppText.subtitle),
                      ],
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      Clipboard.setData(
                        ClipboardData(text: project.inviteCode!),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Invite code copied')),
                      );
                    },
                    icon: const Icon(Icons.copy_outlined, size: 18),
                    label: const Text('Copy'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.ink,
                      side: const BorderSide(color: AppColors.border),
                      minimumSize: const Size(0, AppSpace.tapTarget),
                    ),
                  ),
                ],
              ),
            ),
          ),
        for (final String id in project.memberIds)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.md),
            child: _MemberCard(
              user: users[id],
              isMe: id == meId,
              isOwner: id == project.ownerId,
              tasks: tasks.where((Task task) => task.assigneeId == id).toList(),
            ),
          ),
      ],
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({
    required this.user,
    required this.isMe,
    required this.isOwner,
    required this.tasks,
  });

  final AppUser? user;
  final bool isMe;
  final bool isOwner;
  final List<Task> tasks;

  @override
  Widget build(BuildContext context) {
    final int percent = ProjectMath.progressPercent(tasks);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Avatar(user: user, size: 44),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(user?.name ?? 'Unknown', style: AppText.bodyBold),
                      const SizedBox(height: 2),
                      Text(
                        '${ProjectMath.doneCount(tasks)} of ${tasks.length} '
                        'tasks done',
                        style: AppText.caption,
                      ),
                    ],
                  ),
                ),
                if (isMe) const RoleChip(label: 'You', filled: true),
                if (isOwner) ...<Widget>[
                  const SizedBox(width: AppSpace.sm),
                  const RoleChip(label: 'Owner'),
                ],
                if (!isMe && !isOwner) ...<Widget>[
                  const SizedBox(width: AppSpace.sm),
                  const RoleChip(label: 'Member'),
                ],
              ],
            ),
            const SizedBox(height: AppSpace.md),
            ProgressBar(value: percent / 100, height: 6),
          ],
        ),
      ),
    );
  }
}
