import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants.dart';
import '../core/date_utils.dart';
import '../core/project_math.dart';
import '../core/theme.dart';
import '../models/enums.dart';
import '../models/project.dart';
import '../models/task.dart';
import '../models/user.dart';
import '../providers/app_providers.dart';
import 'avatar.dart';
import 'progress_bar.dart';
import 'status_chip.dart';

/// A project card on the Home screen.
class ProjectCard extends ConsumerWidget {
  const ProjectCard({super.key, required this.project, required this.onOpen});

  final Project project;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<Task> tasks =
        ref.watch(tasksProvider)[project.id] ?? const <Task>[];
    final Map<String, AppUser> users = ref.watch(usersProvider);

    final int percent = ProjectMath.progressPercent(tasks);
    final bool late = ProjectMath.isProjectLate(project.dueDate, tasks);
    final List<TaskStatus> statuses =
        tasks.map((task) => task.status).toList();
    final bool allDone = tasks.isNotEmpty && ProjectMath.doneCount(tasks) == tasks.length;

    final List<AppUser> members = <AppUser>[
      for (final String id in project.memberIds)
        if (users[id] != null) users[id]!,
    ];

    String subline = project.isGroup
        ? 'Group · ${project.memberIds.length} members'
        : 'Solo · Just you';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(project.name, style: AppText.subtitle),
                        const SizedBox(height: 2),
                        Text(subline, style: AppText.caption),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpace.sm),
                  if (late && !allDone)
                    const LateChip()
                  else
                    StatusChip(
                      status: allDone ? TaskStatus.done : _dominantStatus(statuses),
                    ),
                ],
              ),
              const SizedBox(height: AppSpace.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Expanded(child: ProgressBar(value: percent / 100)),
                  const SizedBox(width: AppSpace.sm),
                  Text('$percent%', style: AppText.captionBold),
                ],
              ),
              const SizedBox(height: AppSpace.md),
              Row(
                children: <Widget>[
                  Icon(
                    Icons.event_outlined,
                    size: 16,
                    color: late && !allDone ? AppColors.late : AppColors.muted,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      late && !allDone
                          ? 'Was due ${DateUtilsX.medium(project.dueDate)}'
                          : 'Due ${DateUtilsX.medium(project.dueDate)}',
                      style: TextStyle(
                        fontFamily: AppText.bodyFont,
                        fontSize: 12,
                        color: late && !allDone
                            ? AppColors.late
                            : AppColors.muted,
                      ),
                    ),
                  ),
                  if (members.isNotEmpty) AvatarStack(users: members),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static TaskStatus _dominantStatus(List<TaskStatus> statuses) {
    // A project with no tasks is not done — it has not been started.
    if (statuses.isEmpty) return TaskStatus.todo;
    if (statuses.contains(TaskStatus.inProgress)) return TaskStatus.inProgress;
    if (statuses.contains(TaskStatus.todo)) return TaskStatus.todo;
    return TaskStatus.done;
  }
}
