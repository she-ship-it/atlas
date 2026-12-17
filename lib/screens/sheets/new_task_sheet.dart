import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants.dart';
import '../../core/date_utils.dart';
import '../../core/theme.dart';
import '../../models/enums.dart';
import '../../models/project.dart';
import '../../models/task.dart';
import '../../models/user.dart';
import '../../providers/app_providers.dart';
import '../../widgets/adaptive_sheet.dart';
import '../../widgets/avatar.dart';

class NewTaskSheet extends ConsumerStatefulWidget {
  const NewTaskSheet({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<NewTaskSheet> createState() => _NewTaskSheetState();
}

class _NewTaskSheetState extends ConsumerState<NewTaskSheet> {
  final TextEditingController _title = TextEditingController();
  String? _assigneeId;
  DateTime? _dueDate = DateTime.now().add(const Duration(days: 2));
  bool _titleError = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  void _add() {
    if (_title.text.trim().isEmpty) {
      setState(() => _titleError = true);
      return;
    }
    final Task task = Task(
      id: 't_${DateTime.now().microsecondsSinceEpoch}',
      projectId: widget.projectId,
      title: _title.text.trim(),
      assigneeId: _assigneeId,
      dueDate: _dueDate,
      status: TaskStatus.todo,
    );
    ref.read(tasksProvider.notifier).state = <String, List<Task>>{
      ...ref.read(tasksProvider),
      widget.projectId: <Task>[
        task,
        ...(ref.read(tasksProvider)[widget.projectId] ?? <Task>[]),
      ],
    };
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final Project? project = ref.watch(selectedProjectProvider);
    final Map<String, AppUser> users = ref.watch(usersProvider);

    return Padding(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SheetHeader(
            title: 'New task',
            onClose: () => Navigator.of(context).pop(),
          ),
          const SizedBox(height: AppSpace.sm),
          TextField(
            controller: _title,
            autofocus: true,
            onChanged: (_) => setState(() => _titleError = false),
            decoration: InputDecoration(
              hintText: 'Task name',
              errorText: _titleError ? 'Enter a task name' : null,
            ),
          ),
          if (project != null && project.isGroup) ...<Widget>[
            const SizedBox(height: AppSpace.lg),
            Text('Assign to', style: AppText.captionBold),
            const SizedBox(height: AppSpace.sm),
            Wrap(
              spacing: AppSpace.sm,
              runSpacing: AppSpace.sm,
              children: <Widget>[
                for (final String id in project.memberIds)
                  if (users[id] != null)
                    _AssigneeChip(
                      user: users[id]!,
                      selected: _assigneeId == id,
                      onTap: () => setState(
                        () => _assigneeId = _assigneeId == id ? null : id,
                      ),
                    ),
              ],
            ),
          ],
          const SizedBox(height: AppSpace.lg),
          Text('Due date', style: AppText.captionBold),
          const SizedBox(height: AppSpace.sm),
          InkWell(
            onTap: _pickDate,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: InputDecorator(
              decoration: const InputDecoration(
                suffixIcon: Icon(Icons.calendar_today_outlined, size: 20),
              ),
              child: Text(
                _dueDate == null ? 'No due date' : DateUtilsX.short(_dueDate!),
                style: AppText.body,
              ),
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          FilledButton(
            onPressed: _add,
            child: const Text('Add task'),
          ),
        ],
      ),
    );
  }
}

class _AssigneeChip extends StatelessWidget {
  const _AssigneeChip({
    required this.user,
    required this.selected,
    required this.onTap,
  });

  final AppUser user;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: Container(
        constraints: const BoxConstraints(minHeight: AppSpace.tapTarget),
        padding: const EdgeInsets.only(right: AppSpace.md),
        decoration: BoxDecoration(
          color: selected ? AppColors.mocha : AppColors.card,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(
            color: selected ? AppColors.mocha : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Avatar(user: user, size: 30),
            const SizedBox(width: AppSpace.sm),
            Text(
              user.firstName,
              style: selected ? AppText.onMochaBold : AppText.bodyBold,
            ),
          ],
        ),
      ),
    );
  }
}
