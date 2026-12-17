import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants.dart';
import '../core/date_utils.dart';
import '../core/project_math.dart';
import '../core/theme.dart';
import '../models/note.dart';
import '../models/project.dart';
import '../models/task.dart';
import '../models/user.dart';
import '../providers/app_providers.dart';
import '../widgets/adaptive_sheet.dart';
import '../widgets/avatar.dart';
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

    final bool desktop = Responsive.isDesktop(context);
    final bool hasAction = _tab == 1 || _tab == 2;

    final Widget tabContent = switch (_tab) {
      0 => const OverviewTab(),
      1 => const TasksTab(),
      2 => const NotesTab(),
      _ => const MembersTab(),
    };

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: desktop ? 72 : null,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
          onPressed: () =>
              ref.read(selectedProjectIdProvider.notifier).state = null,
        ),
        title: Text(project.name),
        titleTextStyle: desktop
            ? AppText.display.copyWith(fontSize: 30, color: AppColors.mocha)
            : null,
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
      // Phone: floating button. Desktop: the button sits in the tab row.
      floatingActionButton: (!desktop && hasAction)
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
            maxWidth: desktop
                ? AppSpace.wideContentMaxWidth
                : AppSpace.contentMaxWidth,
            padding: desktop
                ? const EdgeInsets.symmetric(horizontal: 48, vertical: 16)
                : const EdgeInsets.all(AppSpace.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (!desktop) const SizedBox(height: AppSpace.md),
                _ProgressHeader(
                  percent: percent,
                  done: ProjectMath.doneCount(tasks),
                  total: tasks.length,
                  dueText: DateUtilsX.dueLabel(project.dueDate),
                  late: late,
                  wide: desktop,
                ),
                const SizedBox(height: AppSpace.lg),
                _TabRow(
                  selected: _tab,
                  onSelect: (int i) => setState(() => _tab = i),
                  desktop: desktop,
                  action: (desktop && hasAction)
                      ? FilledButton.icon(
                          onPressed: () =>
                              _tab == 1 ? _openNewTask() : _openNewNote(),
                          icon: const Icon(Icons.add, size: 18),
                          label: Text(_tab == 1 ? 'New task' : 'New note'),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.watermelon,
                            foregroundColor: AppColors.ink,
                            minimumSize: const Size(0, AppSpace.tapTarget),
                            padding:
                                const EdgeInsets.symmetric(horizontal: 18),
                            shape: const StadiumBorder(),
                            textStyle: const TextStyle(
                              fontFamily: AppText.bodyFont,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                      : null,
                ),
                const SizedBox(height: AppSpace.lg),
                // Desktop Tasks tab: task list on the left, About + latest
                // note on the right (only when there is room for both).
                if (desktop && _tab == 1)
                  LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints box) {
                      if (box.maxWidth < 760) return tabContent;
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(child: tabContent),
                          const SizedBox(width: AppSpace.xl),
                          const SizedBox(
                            width: AppSpace.sidePanelWidth,
                            child: _SidePanel(),
                          ),
                        ],
                      );
                    },
                  )
                else
                  tabContent,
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
    this.wide = false,
  });

  final int percent;
  final int done;
  final int total;
  final String dueText;
  final bool late;

  /// Desktop layout: big percentage on the left, bar and details on the right.
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final Color dueColor = late ? AppColors.watermelon : AppColors.cream;

    final Widget bar = ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: SizedBox(
        height: wide ? 10 : 8,
        child: LinearProgressIndicator(
          value: (percent / 100).clamp(0.0, 1.0),
          backgroundColor: Colors.white.withValues(alpha: 0.22),
          color: AppColors.watermelon,
        ),
      ),
    );

    final Widget dueRow = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(Icons.event_outlined, size: 16, color: dueColor),
        const SizedBox(width: 6),
        Text(
          dueText,
          style: TextStyle(
            fontFamily: AppText.bodyFont,
            fontSize: wide ? 14 : 12,
            fontWeight: FontWeight.w600,
            color: dueColor,
          ),
        ),
      ],
    );

    if (wide) {
      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.xl,
          vertical: 20,
        ),
        decoration: BoxDecoration(
          color: AppColors.mocha,
          borderRadius: BorderRadius.circular(AppRadius.lg + 6),
        ),
        child: Row(
          children: <Widget>[
            Text('$percent%', style: AppText.bigNumber.copyWith(fontSize: 48)),
            const SizedBox(width: AppSpace.xxl),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Text(
                        '$done of $total tasks done',
                        style: AppText.onMocha.copyWith(fontSize: 14),
                      ),
                      const Spacer(),
                      dueRow,
                    ],
                  ),
                  const SizedBox(height: 10),
                  bar,
                ],
              ),
            ),
          ],
        ),
      );
    }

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
          bar,
          const SizedBox(height: AppSpace.md),
          dueRow,
        ],
      ),
    );
  }
}

class _TabRow extends StatelessWidget {
  const _TabRow({
    required this.selected,
    required this.onSelect,
    this.desktop = false,
    this.action,
  });

  final int selected;
  final ValueChanged<int> onSelect;

  /// Desktop: fixed-width tabs on the left, [action] button on the right.
  final bool desktop;
  final Widget? action;

  Widget _tab(int i) {
    return GestureDetector(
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
                  : (desktop ? Colors.transparent : AppColors.border),
              width: i == selected ? 3 : 1,
            ),
          ),
        ),
        child: Text(
          detailTabs[i],
          style: TextStyle(
            fontFamily: AppText.bodyFont,
            fontSize: desktop ? 14 : 13,
            fontWeight: FontWeight.w700,
            color: i == selected ? AppColors.ink : AppColors.muted,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!desktop) {
      return Row(
        children: <Widget>[
          for (int i = 0; i < detailTabs.length; i++) Expanded(child: _tab(i)),
        ],
      );
    }
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < detailTabs.length; i++)
            SizedBox(width: 120, child: _tab(i)),
          const Spacer(),
          if (action != null) action!,
        ],
      ),
    );
  }
}

/// Desktop-only column next to the task list: project About + latest note.
class _SidePanel extends ConsumerWidget {
  const _SidePanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Project? project = ref.watch(selectedProjectProvider);
    final List<Note> notes = ref.watch(selectedNotesProvider);
    final Map<String, AppUser> users = ref.watch(usersProvider);
    if (project == null) return const SizedBox.shrink();

    Note? latest;
    for (final Note note in notes) {
      if (latest == null || note.createdAt.isAfter(latest.createdAt)) {
        latest = note;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Text('About', style: AppText.subtitle),
                const SizedBox(height: AppSpace.sm),
                Text(
                  project.description.isEmpty
                      ? 'No description yet.'
                      : project.description,
                  style: AppText.body,
                ),
                if (project.inviteCode != null) ...<Widget>[
                  const SizedBox(height: AppSpace.md),
                  const Divider(height: 1, color: AppColors.border),
                  const SizedBox(height: AppSpace.md),
                  Row(
                    children: <Widget>[
                      const Text('Invite code', style: AppText.caption),
                      const Spacer(),
                      Text(
                        project.inviteCode!,
                        style: const TextStyle(
                          fontFamily: AppText.bodyFont,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        if (latest != null) ...<Widget>[
          const SizedBox(height: AppSpace.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const Text('Latest note', style: AppText.subtitle),
                  const SizedBox(height: AppSpace.md),
                  Row(
                    children: <Widget>[
                      Avatar(user: users[latest.authorId], size: 32),
                      const SizedBox(width: AppSpace.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              latest.authorName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.bodyBold,
                            ),
                            Text(
                              '${DateUtilsX.relativeDay(latest.createdAt)}, '
                              '${DateUtilsX.time(latest.createdAt)}',
                              style: AppText.caption,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.sm),
                  Text(
                    latest.text,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body,
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
