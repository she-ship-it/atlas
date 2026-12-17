import '../models/enums.dart';
import '../models/task.dart';

/// Pure functions for progress and "late" rules.
/// Keeping them here makes them easy to unit test.
class ProjectMath {
  ProjectMath._();

  static int doneCount(List<Task> tasks) =>
      tasks.where((task) => task.status == TaskStatus.done).length;

  static int countByStatus(List<Task> tasks, TaskStatus status) =>
      tasks.where((task) => task.status == status).length;

  /// Progress = done tasks / total tasks. No tasks means 0 progress.
  static double progress(List<Task> tasks) {
    if (tasks.isEmpty) return 0;
    return doneCount(tasks) / tasks.length;
  }

  /// Progress as a whole percentage, e.g. 0.7 -> 70.
  static int progressPercent(List<Task> tasks) =>
      (progress(tasks) * 100).round();

  /// A project is late when its due date has passed AND it is not complete.
  static bool isProjectLate(
    DateTime dueDate,
    List<Task> tasks, {
    DateTime? now,
  }) {
    final DateTime current = now ?? DateTime.now();
    if (!dueDate.isBefore(current)) return false;
    return progress(tasks) < 1;
  }

  /// A task is late when its due date has passed AND it is not done.
  /// Tasks without a due date are never late.
  static bool isTaskLate(Task task, {DateTime? now}) {
    final DateTime? due = task.dueDate;
    if (due == null) return false;
    final DateTime current = now ?? DateTime.now();
    if (!due.isBefore(current)) return false;
    return task.status != TaskStatus.done;
  }
}
