import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../models/enums.dart';
import '../models/project.dart';
import '../models/task.dart';
import '../models/user.dart';
import '../providers/app_providers.dart';
import '../widgets/app_shell.dart';
import '../widgets/empty_state.dart';
import '../widgets/project_card.dart';
import '../widgets/responsive.dart';
import 'new_project_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppUser me = ref.watch(currentUserProvider);
    final ProjectFilter filter = ref.watch(homeFilterProvider);
    final List<Project> projects = ref.watch(projectsProvider);
    final Map<String, List<Task>> tasks = ref.watch(tasksProvider);

    final List<Project> visible = projects.where((Project project) {
      return switch (filter) {
        ProjectFilter.all => true,
        ProjectFilter.solo => project.isSolo,
        ProjectFilter.group => project.isGroup,
      };
    }).toList();

    final int dueThisWeek = tasks.values
        .expand((List<Task> list) => list)
        .where(_dueSoon)
        .length;

    final bool desktop = Responsive.isDesktop(context);

    return AppShell(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openNewProject(context, ref),
        child: const Icon(Icons.add, size: 28),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Responsive.centered(
            context: context,  
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const SizedBox(height: AppSpace.lg),
                Text('Hi, ${me.firstName}', style: AppText.caption),
                const SizedBox(height: 2),
                Text('My projects', style: AppText.display),
                const SizedBox(height: AppSpace.lg),
                _SummaryBanner(count: dueThisWeek),
                const SizedBox(height: AppSpace.lg),
                _FilterRow(current: filter),
                const SizedBox(height: AppSpace.lg),
                if (visible.isEmpty)
                  const EmptyState(
                    icon: Icons.folder_off_outlined,
                    title: 'No projects here',
                    message: 'Try another filter or create a new project.',
                  )
                else
                  LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints constraints) {
                      final int columns = constraints.maxWidth >= 560 ? 2 : 1;
                      return Wrap(
                        spacing: AppSpace.lg,
                        runSpacing: AppSpace.lg,
                        children: <Widget>[
                          for (final Project project in visible)
                            SizedBox(
                              width: columns == 2
                                  ? (constraints.maxWidth - AppSpace.lg) / 2
                                  : constraints.maxWidth,
                              child: ProjectCard(
                                project: project,
                                onOpen: () => ref
                                    .read(selectedProjectIdProvider.notifier)
                                    .state = project.id,
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                SizedBox(height: desktop ? AppSpace.xxl : 100),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool _dueSoon(Task task) {
    if (task.isDone || task.dueDate == null) return false;
    final DateTime now = DateTime.now();
    final DateTime start = DateTime(now.year, now.month, now.day);
    final DateTime end = start.add(const Duration(days: 7));
    final DateTime due = DateTime(
      task.dueDate!.year,
      task.dueDate!.month,
      task.dueDate!.day,
    );
    return !due.isBefore(start) && !due.isAfter(end);
  }

  void _openNewProject(BuildContext context, WidgetRef ref) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => const NewProjectScreen(),
      ),
    );
  }
}

class _SummaryBanner extends StatelessWidget {
  const _SummaryBanner({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
      decoration: BoxDecoration(
        color: AppColors.mocha,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.event_available, color: AppColors.cream, size: 20),
          const SizedBox(width: AppSpace.md),
          Text(
            count == 1
                ? '1 task due this week'
                : '$count tasks due this week',
            style: AppText.onMochaBold,
          ),
        ],
      ),
    );
  }
}

class _FilterRow extends ConsumerWidget {
  const _FilterRow({required this.current});

  final ProjectFilter current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: <Widget>[
        for (final ProjectFilter filter in ProjectFilter.values)
          Padding(
            padding: const EdgeInsets.only(right: AppSpace.sm),
            child: ChoiceChip(
              label: Text(filter.label),
              selected: filter == current,
              onSelected: (_) =>
                  ref.read(homeFilterProvider.notifier).state = filter,
              selectedColor: AppColors.mocha,
              backgroundColor: AppColors.card,
              side: const BorderSide(color: AppColors.border),
              showCheckmark: false,
              labelStyle: TextStyle(
                fontFamily: AppText.bodyFont,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: filter == current ? AppColors.cream : AppColors.ink,
              ),
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
            ),
          ),
      ],
    );
  }
}
