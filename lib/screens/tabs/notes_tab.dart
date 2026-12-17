import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants.dart';
import '../../core/date_utils.dart';
import '../../core/theme.dart';
import '../../models/note.dart';
import '../../providers/app_providers.dart';
import '../../widgets/adaptive_sheet.dart';
import '../../widgets/avatar.dart';
import '../../widgets/empty_state.dart';

class NotesTab extends ConsumerWidget {
  const NotesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<Note> notes = ref.watch(selectedNotesProvider);
    final String meId = ref.watch(currentUserProvider).id;

    if (notes.isEmpty) {
      return const EmptyState(
        icon: Icons.notes,
        title: 'No notes yet',
        message: 'Share an update with everyone in this project.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final Note note in notes)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.md),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpace.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: AppColors.softPink,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: Icon(
                            Icons.sticky_note_2_outlined,
                            size: 14,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(width: AppSpace.sm),
                        Text(note.authorName, style: AppText.captionBold),
                        if (note.authorId == meId) ...<Widget>[
                          const SizedBox(width: AppSpace.sm),
                          const RoleChip(label: 'You'),
                        ],
                        const Spacer(),
                        Text(
                          '${DateUtilsX.relativeDay(note.createdAt)}, '
                          '${DateUtilsX.time(note.createdAt)}',
                          style: AppText.caption,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.md),
                    Text(note.text, style: AppText.body),
                    const SizedBox(height: AppSpace.md),
                    Row(
                      children: <Widget>[
                        if (note.isEdited)
                          Text('Edited', style: AppText.caption),
                        const Spacer(),
                        if (note.isAuthor(meId))
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              InkWell(
                                onTap: () => _editNote(context, ref, note),
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: AppSpace.sm,
                                    vertical: AppSpace.xs,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      Icon(Icons.edit_outlined, size: 14),
                                      SizedBox(width: 4),
                                      Text(
                                        'Edit',
                                        style: TextStyle(
                                          fontFamily: AppText.bodyFont,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () =>
                                    _confirmDeleteNote(context, ref, note),
                                icon: const Icon(
                                  Icons.delete_outline,
                                  size: 16,
                                  color: AppColors.late,
                                ),
                                tooltip: 'Delete note',
                                constraints: const BoxConstraints(
                                  minWidth: AppSpace.tapTarget,
                                  minHeight: AppSpace.tapTarget,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _confirmDeleteNote(
    BuildContext context,
    WidgetRef ref,
    Note note,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('Delete note?', style: AppText.title),
        content: const Text('This cannot be undone.', style: AppText.body),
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

    final Map<String, List<Note>> current = ref.read(notesProvider);
    ref.read(notesProvider.notifier).state = <String, List<Note>>{
      for (final MapEntry<String, List<Note>> entry in current.entries)
        entry.key: entry.value.where((Note n) => n.id != note.id).toList(),
    };
  }

  void _editNote(BuildContext context, WidgetRef ref, Note note) {
    final TextEditingController controller =
        TextEditingController(text: note.text);
    showAdaptiveSheet<void>(
      context: context,
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Text('Edit note', style: AppText.title),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: 'Close',
                ),
              ],
            ),
            const SizedBox(height: AppSpace.md),
            TextField(
              controller: controller,
              maxLines: 5,
              decoration: const InputDecoration(hintText: 'Your note'),
            ),
            const SizedBox(height: AppSpace.lg),
            FilledButton(
              onPressed: () {
                final String text = controller.text.trim();
                if (text.isEmpty) return;
                final Map<String, List<Note>> current =
                    ref.read(notesProvider);
                ref.read(notesProvider.notifier).state =
                    <String, List<Note>>{
                  for (final MapEntry<String, List<Note>> entry
                      in current.entries)
                    entry.key: <Note>[
                      for (final Note n in entry.value)
                        if (n.id == note.id)
                          n.copyWith(
                            text: text,
                            editedAt: DateTime.now(),
                          )
                        else
                          n,
                    ],
                };
                Navigator.of(context).pop();
              },
              child: const Text('Save changes'),
            ),
          ],
        ),
      ),
    );
  }
}
