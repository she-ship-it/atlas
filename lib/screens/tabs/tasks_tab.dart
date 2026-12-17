import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants.dart';
import '../../core/date_utils.dart';
import '../../core/project_math.dart';
import '../../core/theme.dart';
import '../../models/enums.dart';
import '../../models/task.dart';
import '../../models/user.dart';
import '../../providers/app_providers.dart';
import '../../widgets/avatar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/status_chip.dart';

class TasksTab extends ConsumerStatefulWidget {
  const TasksTab({super.key});

  @override
  ConsumerState<TasksTab> createState() => _TasksTabState();
}

class _TasksTabState extends ConsumerState<TasksTab> {
  TaskStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final List<Task> tasks = ref.watch(selectedTasksProvider);
    final Map<String, AppUser> users = ref.watch(usersProvider);
    final String? projectId = ref.watch(selectedProjectIdProvider);

    List<Task> visible = _filter == null
        ? List<Task>.from(tasks)
        : tasks.where((Task task) => task.status == _filter).toList();

    // Finished tasks always go to the bottom. Keep the original order
    // inside each group so newer tasks stay above older ones.
    visible = <Task>[
      ...visible.where((Task task) => !task.isDone),
      ...visible.where((Task task) => task.isDone),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: <Widget>[
              _FilterChip(
                label: 'All (${tasks.length})',
                selected: _filter == null,
                onTap: () => setState(() => _filter = null),
              ),
              for (final TaskStatus status in TaskStatus.values)
                _FilterChip(
                  label: '${status.label} '
                      '(${ProjectMath.countByStatus(tasks, status)})',
                  selected: _filter == status,
                  onTap: () => setState(() => _filter = status),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.md),
        if (visible.isEmpty)
          const EmptyState(
            icon: Icons.checklist_outlined,
            title: 'No tasks here',
            message: 'Add a task to get this project moving.',
          )
        else
          for (final Task task in visible)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.md),
              child: _TaskTile(
                task: task,
                assignee: task.assigneeId == null
                    ? null
                    : users[task.assigneeId],
                onToggle: () {
                  if (projectId == null) return;
                  final TaskStatus next = task.isDone
                      ? TaskStatus.todo
                      : TaskStatus.done;
                  final Map<String, List<Task>> current =
                      ref.read(tasksProvider);
                  ref.read(tasksProvider.notifier).state =
                      <String, List<Task>>{
                    for (final MapEntry<String, List<Task>> entry
                        in current.entries)
                      entry.key: entry.key == projectId
                          ? <Task>[
                              for (final Task t in entry.value)
                                if (t.id == task.id)
                                  t.copyWith(status: next)
                                else
                                  t,
                            ]
                          : entry.value,
                  };
                },
              ),
            ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpace.sm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSpace.tapTarget),
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
          decoration: BoxDecoration(
            color: selected ? AppColors.mocha : AppColors.card,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: AppColors.border),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontFamily: AppText.bodyFont,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.cream : AppColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({
    required this.task,
    required this.assignee,
    required this.onToggle,
  });

  final Task task;
  final AppUser? assignee;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final bool late = ProjectMath.isTaskLate(task);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            SizedBox(
              width: AppSpace.tapTarget,
              height: AppSpace.tapTarget,
              child: Checkbox(
                value: task.isDone,
                onChanged: (_) => onToggle(),
              ),
            ),
            const SizedBox(width: AppSpace.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    task.title,
                    style: task.isDone
                        ? AppText.body.copyWith(
                            decoration: TextDecoration.lineThrough,
                            color: AppColors.muted,
                          )
                        : AppText.bodyBold,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: <Widget>[
                      if (assignee != null) ...<Widget>[
                        Avatar(user: assignee, size: 24),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            assignee!.name,
                            style: AppText.caption,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ] else
                        Text('Unassigned', style: AppText.caption),
                      if (task.dueDate != null) ...<Widget>[
                        const SizedBox(width: AppSpace.sm),
                        Icon(
                          Icons.event_outlined,
                          size: 13,
                          color: late ? AppColors.late : AppColors.muted,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          DateUtilsX.medium(task.dueDate!),
                          style: AppText.caption.copyWith(
                            color: late ? AppColors.late : AppColors.muted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpace.sm),
            StatusChip(status: task.status),
          ],
        ),
      ),
    );
  }
}
