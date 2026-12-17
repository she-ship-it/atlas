import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants.dart';
import '../../core/theme.dart';
import '../../models/note.dart';
import '../../models/user.dart';
import '../../providers/app_providers.dart';
import '../../widgets/adaptive_sheet.dart';
import '../../widgets/avatar.dart';

class NewNoteSheet extends ConsumerStatefulWidget {
  const NewNoteSheet({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<NewNoteSheet> createState() => _NewNoteSheetState();
}

class _NewNoteSheetState extends ConsumerState<NewNoteSheet> {
  final TextEditingController _text = TextEditingController();
  bool _error = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _post() {
    final String text = _text.text.trim();
    if (text.isEmpty) {
      setState(() => _error = true);
      return;
    }
    final AppUser me = ref.read(currentUserProvider);
    final Note note = Note(
      id: 'n_${DateTime.now().microsecondsSinceEpoch}',
      projectId: widget.projectId,
      text: text,
      authorId: me.id,
      authorName: me.name,
      createdAt: DateTime.now(),
    );
    ref.read(notesProvider.notifier).state = <String, List<Note>>{
      ...ref.read(notesProvider),
      widget.projectId: <Note>[
        note,
        ...(ref.read(notesProvider)[widget.projectId] ?? <Note>[]),
      ],
    };
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final AppUser me = ref.watch(currentUserProvider);

    return Padding(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SheetHeader(
            title: 'New note',
            onClose: () => Navigator.of(context).pop(),
          ),
          const SizedBox(height: AppSpace.sm),
          Row(
            children: <Widget>[
              Avatar(user: me, size: 28),
              const SizedBox(width: AppSpace.sm),
              Text('Posting as ${me.name}', style: AppText.caption),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          TextField(
            controller: _text,
            autofocus: true,
            maxLines: 4,
            onChanged: (_) => setState(() => _error = false),
            decoration: InputDecoration(
              hintText: 'Write a note...',
              errorText: _error ? 'Enter a note' : null,
            ),
          ),
          const SizedBox(height: AppSpace.md),
          Text(
            'Everyone in the group can read this note. Only you can edit it.',
            style: AppText.caption,
          ),
          const SizedBox(height: AppSpace.lg),
          FilledButton(
            onPressed: _post,
            child: const Text('Post note'),
          ),
        ],
      ),
    );
  }
}
