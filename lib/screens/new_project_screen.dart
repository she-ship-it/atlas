import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants.dart';
import '../core/date_utils.dart';
import '../core/theme.dart';
import '../data/sample_data.dart';
import '../models/enums.dart';
import '../models/note.dart';
import '../models/project.dart';
import '../models/task.dart';
import '../providers/app_providers.dart';
import '../widgets/responsive.dart';

class NewProjectScreen extends ConsumerStatefulWidget {
  const NewProjectScreen({super.key});

  @override
  ConsumerState<NewProjectScreen> createState() => _NewProjectScreenState();
}

class _NewProjectScreenState extends ConsumerState<NewProjectScreen> {
  ProjectType _type = ProjectType.group;
  final TextEditingController _name = TextEditingController();
  final TextEditingController _description = TextEditingController();
  final TextEditingController _subject = TextEditingController();
  DateTime _dueDate = DateTime.now().add(const Duration(days: 14));
  final DateTime _startDate = DateTime.now();
  bool _nameError = false;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _subject.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  void _create() {
    if (_name.text.trim().isEmpty) {
      setState(() => _nameError = true);
      return;
    }

    final String id = 'p_${DateTime.now().millisecondsSinceEpoch}';
    final bool isGroup = _type == ProjectType.group;
    final String? invite = isGroup ? _makeInviteCode() : null;

    final Project project = Project(
      id: id,
      type: _type,
      name: _name.text.trim(),
      description: _description.text.trim(),
      subject: _subject.text.trim(),
      startDate: _startDate,
      dueDate: _dueDate,
      ownerId: SampleData.meId,
      // Only the creator is a member. Others join with the invite code.
      memberIds: <String>[SampleData.meId],
      inviteCode: invite,
      links: const <String>[],
    );

    ref.read(projectsProvider.notifier).state = <Project>[
      ...ref.read(projectsProvider),
      project,
    ];
    ref.read(tasksProvider.notifier).state = <String, List<Task>>{
      ...ref.read(tasksProvider),
      id: const <Task>[],
    };
    ref.read(notesProvider.notifier).state = <String, List<Note>>{
      ...ref.read(notesProvider),
      id: const <Note>[],
    };

    Navigator.of(context).pop();
  }

  String _makeInviteCode() {
    final Random random = Random();
    const String letters = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final String a = letters[random.nextInt(letters.length)];
    final String b = letters[random.nextInt(letters.length)];
    final String c = letters[random.nextInt(letters.length)];
    final String d = letters[random.nextInt(letters.length)];
    return '$a$b$c$d-${random.nextInt(9) + 1}${random.nextInt(9) + 1}'
        '${random.nextInt(9) + 1}${random.nextInt(9) + 1}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: 'Close',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('New project'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Responsive.centered(
            context: context,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.lg,
              vertical: AppSpace.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const SizedBox(height: AppSpace.md),
                Text('Type', style: AppText.captionBold),
                const SizedBox(height: AppSpace.sm),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _TypeCard(
                        title: 'Group',
                        subtitle: 'Invite classmates with a code',
                        selected: _type == ProjectType.group,
                        onTap: () => setState(() => _type = ProjectType.group),
                      ),
                    ),
                    const SizedBox(width: AppSpace.md),
                    Expanded(
                      child: _TypeCard(
                        title: 'Solo',
                        subtitle: 'Just you',
                        selected: _type == ProjectType.solo,
                        onTap: () => setState(() => _type = ProjectType.solo),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.lg),
                Text('Project name', style: AppText.captionBold),
                const SizedBox(height: AppSpace.sm),
                TextField(
                  controller: _name,
                  onChanged: (_) => setState(() => _nameError = false),
                  decoration: InputDecoration(
                    hintText: 'e.g. Capstone',
                    errorText: _nameError ? 'Enter a project name' : null,
                  ),
                ),
                const SizedBox(height: AppSpace.lg),
                Text('Description (optional)', style: AppText.captionBold),
                const SizedBox(height: AppSpace.sm),
                TextField(
                  controller: _description,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'What is this project about?',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: AppSpace.lg),
                _labelledField(
                  label: 'Subject',
                  controller: _subject,
                  hint: 'IT 401',
                ),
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
                      DateUtilsX.short(_dueDate),
                      style: AppText.body,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.xl),
                FilledButton(
                  onPressed: _create,
                  child: const Text('Create project'),
                ),
                const SizedBox(height: AppSpace.xl),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _labelledField({
    required String label,
    required TextEditingController controller,
    required String hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: AppText.captionBold),
        const SizedBox(height: AppSpace.sm),
        TextField(controller: controller, decoration: InputDecoration(hintText: hint)),
      ],
    );
  }
}

class _TypeCard extends StatelessWidget {
  const _TypeCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        constraints: const BoxConstraints(minHeight: 88),
        padding: const EdgeInsets.all(AppSpace.md),
        decoration: BoxDecoration(
          color: selected ? AppColors.mocha : AppColors.card,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: selected ? AppColors.mocha : AppColors.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              title,
              style: selected ? AppText.onMochaBold : AppText.bodyBold,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontFamily: AppText.bodyFont,
                fontSize: 11,
                color: selected ? AppColors.cream : AppColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
