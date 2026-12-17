import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants.dart';
import '../../core/date_utils.dart';
import '../../core/theme.dart';
import '../../models/project.dart';
import '../../providers/app_providers.dart';
import '../../widgets/adaptive_sheet.dart';

class OverviewTab extends ConsumerWidget {
  const OverviewTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Project? project = ref.watch(selectedProjectProvider);
    if (project == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text('About', style: AppText.subtitle),
                    const Spacer(),
                    IconButton(
                      onPressed: () => _editDescription(context, ref, project),
                      icon: const Icon(Icons.edit_outlined, size: 20),
                      tooltip: 'Edit description',
                      constraints: const BoxConstraints(
                        minWidth: AppSpace.tapTarget,
                        minHeight: AppSpace.tapTarget,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.sm),
                Text(
                  project.description.isEmpty
                      ? 'No description yet.'
                      : project.description,
                  style: AppText.body,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpace.md),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.lg),
            child: Column(
              children: <Widget>[
                _InfoRow(label: 'Subject', value: project.subject),
                const Divider(height: AppSpace.lg),
                _InfoRow(
                  label: 'Started',
                  value: DateUtilsX.mediumYear(project.startDate),
                ),
                const Divider(height: AppSpace.lg),
                _InfoRow(
                  label: 'Due',
                  value: DateUtilsX.mediumYear(project.dueDate),
                ),
                if (project.isGroup && project.inviteCode != null) ...<Widget>[
                  const Divider(height: AppSpace.lg),
                  _InfoRow(
                    label: 'Invite code',
                    value: project.inviteCode!,
                    trailing: IconButton(
                      onPressed: () => _copy(context, project.inviteCode!),
                      icon: const Icon(Icons.copy_outlined, size: 18),
                      tooltip: 'Copy invite code',
                      constraints: const BoxConstraints(
                        minWidth: AppSpace.tapTarget,
                        minHeight: AppSpace.tapTarget,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (project.links.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpace.md),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpace.lg,
                    AppSpace.lg,
                    AppSpace.lg,
                    AppSpace.sm,
                  ),
                  child: Text('Links', style: AppText.subtitle),
                ),
                for (final String link in project.links)
                  ListTile(
                    leading: const Icon(Icons.link, size: 20, color: AppColors.muted),
                    title: Text(link, style: AppText.body),
                    minLeadingWidth: 32,
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  void _copy(BuildContext context, String value) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Invite code copied')),
    );
  }

  void _editDescription(
    BuildContext context,
    WidgetRef ref,
    Project project,
  ) {
    final TextEditingController controller =
        TextEditingController(text: project.description);
    showAdaptiveSheet<void>(
      context: context,
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SheetHeader(
              title: 'Edit description',
              onClose: () => Navigator.of(context).pop(),
            ),
            TextField(
              controller: controller,
              maxLines: 4,
              decoration: const InputDecoration(hintText: 'What is it about?'),
            ),
            const SizedBox(height: AppSpace.lg),
            FilledButton(
              onPressed: () {
                ref.read(projectsProvider.notifier).state = <Project>[
                  for (final Project p in ref.read(projectsProvider))
                    if (p.id == project.id)
                      p.copyWith(description: controller.text.trim())
                    else
                      p,
                ];
                Navigator.of(context).pop();
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.trailing});

  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Text(label, style: AppText.caption),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            style: AppText.bodyBold,
            textAlign: TextAlign.right,
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}
