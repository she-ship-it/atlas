import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants.dart';
import '../core/date_utils.dart';
import '../core/project_math.dart';
import '../core/theme.dart';
import '../models/note.dart';
import '../models/project.dart';
import '../models/task.dart';
import '../providers/app_providers.dart';
import '../widgets/adaptive_sheet.dart';
import '../widgets/responsive.dart';
import '../widgets/status_chip.dart';
import 'sheets/new_note_sheet.dart';
import 'sheets/new_task_sheet.dart';
import 'tabs/members_tab.dart';
import 'tabs/notes_tab.dart';
import 'tabs/overview_tab.dart';
import 'tabs/tasks_tab.dart';

const List<String> detailTabs = <String>[
  'Overview',
  'Tasks',
  'Notes',
  'Members',
];

class ProjectDetailScreen extends ConsumerStatefulWidget {
  const ProjectDetailScreen({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<ProjectDetailScreen> createState() =>
      _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends ConsumerState<ProjectDetailScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final Project? project = ref.watch(selectedProjectProvider);
    final List<Task> tasks = ref.watch(selectedTasksProvider);

    if (project == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Project')),
        body: const Center(child: Text('Project not found.')),
      );
    }

    final int percent = ProjectMath.progressPercent(tasks);
    final bool late = ProjectMath.isProjectLate(project.dueDate, tasks);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
          onPressed: () =>
              ref.read(selectedProjectIdProvider.notifier).state = null,
        ),
        title: Text(project.name),
        actions: <Widget>[
          if (project.isGroup)
            Center(child: NeutralChip(label: 'Group')),
          if (project.isOwner(ref.watch(currentUserProvider).id))
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Delete project',
              onPressed: () => _confirmDelete(context, project),
            ),
          const SizedBox(width: AppSpace.sm),
        ],
      ),
      floatingActionButton: (_tab == 1 || _tab == 2)
          ? FloatingActionButton.extended(
              onPressed: () => _tab == 1 ? _openNewTask() : _openNewNote(),
              icon: const Icon(Icons.add),
              label: Text(_tab == 1 ? 'New task' : 'New note'),
            )
          : null,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Responsive.centered(
            context: context,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const SizedBox(height: AppSpace.md),
                _ProgressHeader(
                  percent: percent,
                  done: ProjectMath.doneCount(tasks),
                  total: tasks.length,
                  dueText: DateUtilsX.dueLabel(project.dueDate),
                  late: late,
                ),
                const SizedBox(height: AppSpace.lg),
                _TabRow(selected: _tab, onSelect: (int i) => setState(() => _tab = i)),
                const SizedBox(height: AppSpace.lg),
                switch (_tab) {
                  0 => const OverviewTab(),
                  1 => const TasksTab(),
                  2 => const NotesTab(),
                  _ => const MembersTab(),
                },
                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Project project) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: const BorderSide(color: AppColors.border),
        ),
        title: const Text('Delete project?', style: AppText.title),
        content: const Text(
          'This will also delete its tasks and notes. This cannot be undone.',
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
              'Delete',
              style: TextStyle(color: AppColors.late),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final String id = project.id;
    ref.read(projectsProvider.notifier).state = <Project>[
      ...ref.read(projectsProvider).where((Project p) => p.id != id),
    ];
    final Map<String, List<Task>> tasks = <String, List<Task>>{
      ...ref.read(tasksProvider),
    }..remove(id);
    ref.read(tasksProvider.notifier).state = tasks;
    final Map<String, List<Note>> notes = <String, List<Note>>{
      ...ref.read(notesProvider),
    }..remove(id);
    ref.read(notesProvider.notifier).state = notes;
    ref.read(selectedProjectIdProvider.notifier).state = null;
  }

  void _openNewTask() => showAdaptiveSheet<void>(
        context: context,
        child: NewTaskSheet(projectId: widget.projectId),
      );

  void _openNewNote() => showAdaptiveSheet<void>(
        context: context,
        child: NewNoteSheet(projectId: widget.projectId),
      );
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({
    required this.percent,
    required this.done,
    required this.total,
    required this.dueText,
    required this.late,
  });

  final int percent;
  final int done;
  final int total;
  final String dueText;
  final bool late;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: AppColors.mocha,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Text('$percent%', style: AppText.bigNumber),
              const Spacer(),
              Text(
                '$done of $total tasks done',
                style: AppText.onMocha,
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: SizedBox(
              height: 8,
              child: LinearProgressIndicator(
                value: (percent / 100).clamp(0.0, 1.0),
                backgroundColor: Colors.white.withValues(alpha: 0.22),
                color: AppColors.watermelon,
              ),
            ),
          ),
          const SizedBox(height: AppSpace.md),
          Row(
            children: <Widget>[
              Icon(
                Icons.event_outlined,
                size: 16,
                color: late ? AppColors.watermelon : AppColors.cream,
              ),
              const SizedBox(width: 6),
              Text(
                dueText,
                style: TextStyle(
                  fontFamily: AppText.bodyFont,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: late ? AppColors.watermelon : AppColors.cream,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TabRow extends StatelessWidget {
  const _TabRow({required this.selected, required this.onSelect});

  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (int i = 0; i < detailTabs.length; i++)
          Expanded(
            child: GestureDetector(
              onTap: () => onSelect(i),
              behavior: HitTestBehavior.opaque,
              child: Container(
                height: AppSpace.tapTarget + 6,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: i == selected
                          ? AppColors.watermelon
                          : AppColors.border,
                      width: i == selected ? 3 : 1,
                    ),
                  ),
                ),
                child: Text(
                  detailTabs[i],
                  style: TextStyle(
                    fontFamily: AppText.bodyFont,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: i == selected ? AppColors.ink : AppColors.muted,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
