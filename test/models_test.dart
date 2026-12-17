import 'package:flutter_test/flutter_test.dart';
import 'package:atlas/core/date_utils.dart';
import 'package:atlas/models/enums.dart';
import 'package:atlas/models/note.dart';
import 'package:atlas/models/task.dart';

void main() {
  group('Note', () {
    final DateTime created = DateTime(2026, 12, 15, 8, 25);

    test('a new note is not marked as edited', () {
      final Note note = Note(
        id: 'n1',
        projectId: 'p1',
        text: 'Hello',
        authorId: 'u1',
        authorName: 'Juan',
        createdAt: created,
      );
      expect(note.isEdited, isFalse);
      expect(note.isAuthor('u1'), isTrue);
      expect(note.isAuthor('u2'), isFalse);
    });

    test('adding editedAt marks the note as edited', () {
      final Note note = Note(
        id: 'n1',
        projectId: 'p1',
        text: 'Hello',
        authorId: 'u1',
        authorName: 'Juan',
        createdAt: created,
        editedAt: DateTime(2026, 12, 15, 9, 12),
      );
      expect(note.isEdited, isTrue);
      expect(note.editedAt, isNotNull);
    });

    test('copyWith keeps the author but updates the text', () {
      final Note note = Note(
        id: 'n1',
        projectId: 'p1',
        text: 'Old',
        authorId: 'u1',
        authorName: 'Juan',
        createdAt: created,
      );
      final Note updated = note.copyWith(text: 'New');
      expect(updated.text, 'New');
      expect(updated.authorId, 'u1');
      expect(updated.createdAt, created);
    });
  });

  group('Task', () {
    test('isDone reflects status', () {
      final Task task = Task(
        id: 't1',
        projectId: 'p1',
        title: 'A task',
        status: TaskStatus.done,
      );
      expect(task.isDone, isTrue);
      expect(task.copyWith(status: TaskStatus.todo).isDone, isFalse);
    });

    test('clearAssignee removes the assignee', () {
      final Task task = Task(
        id: 't1',
        projectId: 'p1',
        title: 'A task',
        assigneeId: 'u1',
      );
      expect(task.copyWith(clearAssignee: true).assigneeId, isNull);
    });
  });

  group('DateUtilsX', () {
    test('dueLabel counts down and reports overdue', () {
      final DateTime now = DateTime(2026, 12, 15);
      expect(
        DateUtilsX.dueLabel(DateTime(2026, 12, 20), now: now),
        '5 days left',
      );
      expect(DateUtilsX.dueLabel(now, now: now), 'Due today');
      expect(
        DateUtilsX.dueLabel(DateTime(2026, 12, 13), now: now),
        'Overdue by 2 days',
      );
    });

    test('relativeDay handles today and yesterday', () {
      final DateTime now = DateTime(2026, 12, 15, 20);
      expect(DateUtilsX.relativeDay(now, now: now), 'Today');
      expect(
        DateUtilsX.relativeDay(DateTime(2026, 12, 14), now: now),
        'Yesterday',
      );
    });
  });
}
