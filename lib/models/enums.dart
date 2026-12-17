/// The two kinds of project. Solo projects have no assignee picker or invite code.
enum ProjectType { solo, group }

/// The three states a task can be in.
enum TaskStatus { todo, inProgress, done }

/// Filter used on the home screen.
enum ProjectFilter { all, solo, group }

extension ProjectTypeLabel on ProjectType {
  String get label => this == ProjectType.solo ? 'Solo' : 'Group';
}

extension ProjectFilterLabel on ProjectFilter {
  String get label => switch (this) {
        ProjectFilter.all => 'All',
        ProjectFilter.solo => 'Solo',
        ProjectFilter.group => 'Group',
      };
}

extension TaskStatusLabel on TaskStatus {
  String get label => switch (this) {
        TaskStatus.todo => 'To do',
        TaskStatus.inProgress => 'In progress',
        TaskStatus.done => 'Done',
      };
}
