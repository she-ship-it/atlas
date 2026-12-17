import 'package:flutter_test/flutter_test.dart';
import 'package:atlas/core/project_math.dart';
import 'package:atlas/models/enums.dart';
import 'package:atlas/models/task.dart';

Task _task(String id, TaskStatus status, {DateTime? dueDate}) {
  return Task(
    id: id,
    projectId: 'p1',
    title: 'Task $id',
    status: status,
    dueDate: dueDate,
  );
}

void main() {
  group('progress', () {
    test('no tasks means zero progress', () {
      expect(ProjectMath.progress(const <Task>[]), 0.0);
      expect(ProjectMath.progressPercent(const <Task>[]), 0);
    });

    test('done tasks divided by total tasks', () {
      final List<Task> tasks = <Task>[
        _task('1', TaskStatus.done),
        _task('2', TaskStatus.done),
        _task('3', TaskStatus.todo),
        _task('4', TaskStatus.inProgress),
      ];
      expect(ProjectMath.progress(tasks), 0.5);
      expect(ProjectMath.progressPercent(tasks), 50);
    });

    test('all done means full progress', () {
      final List<Task> tasks = <Task>[
        _task('1', TaskStatus.done),
        _task('2', TaskStatus.done),
      ];
      expect(ProjectMath.progress(tasks), 1.0);
      expect(ProjectMath.progressPercent(tasks), 100);
    });

    test('doneCount and countByStatus', () {
      final List<Task> tasks = <Task>[
        _task('1', TaskStatus.done),
        _task('2', TaskStatus.todo),
        _task('3', TaskStatus.todo),
        _task('4', TaskStatus.inProgress),
      ];
      expect(ProjectMath.doneCount(tasks), 1);
      expect(ProjectMath.countByStatus(tasks, TaskStatus.todo), 2);
      expect(ProjectMath.countByStatus(tasks, TaskStatus.inProgress), 1);
    });
  });

  group('isProjectLate', () {
    final DateTime now = DateTime(2026, 12, 15, 12);

    test('future due date is never late', () {
      final DateTime due = DateTime(2026, 12, 20);
      expect(
        ProjectMath.isProjectLate(due, <Task>[_task('1', TaskStatus.todo)], now: now),
        isFalse,
      );
    });

    test('past due date with unfinished tasks is late', () {
      final DateTime due = DateTime(2026, 12, 10);
      final List<Task> tasks = <Task>[
        _task('1', TaskStatus.done),
        _task('2', TaskStatus.todo),
      ];
      expect(ProjectMath.isProjectLate(due, tasks, now: now), isTrue);
    });

    test('past due date with everything done is not late', () {
      final DateTime due = DateTime(2026, 12, 10);
      final List<Task> tasks = <Task>[
        _task('1', TaskStatus.done),
        _task('2', TaskStatus.done),
      ];
      expect(ProjectMath.isProjectLate(due, tasks, now: now), isFalse);
    });

    test('due today is not late', () {
      expect(
        ProjectMath.isProjectLate(now, <Task>[_task('1', TaskStatus.todo)], now: now),
        isFalse,
      );
    });
  });

  group('isTaskLate', () {
    final DateTime now = DateTime(2026, 12, 15, 12);

    test('task with no due date is never late', () {
      expect(
        ProjectMath.isTaskLate(_task('1', TaskStatus.todo), now: now),
        isFalse,
      );
    });

    test('overdue task that is not done is late', () {
      final Task task = _task(
        '1',
        TaskStatus.inProgress,
        dueDate: DateTime(2026, 12, 12),
      );
      expect(ProjectMath.isTaskLate(task, now: now), isTrue);
    });

    test('overdue task that is done is not late', () {
      final Task task = _task(
        '1',
        TaskStatus.done,
        dueDate: DateTime(2026, 12, 12),
      );
      expect(ProjectMath.isTaskLate(task, now: now), isFalse);
    });

    test('task due in the future is not late', () {
      final Task task = _task(
        '1',
        TaskStatus.todo,
        dueDate: DateTime(2026, 12, 20),
      );
      expect(ProjectMath.isTaskLate(task, now: now), isFalse);
    });
  });
}
