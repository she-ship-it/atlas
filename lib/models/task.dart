import 'enums.dart';

class Task {
  final String id;
  final String projectId;
  final String title;
  final String? assigneeId;
  final DateTime? dueDate;
  final TaskStatus status;

  const Task({
    required this.id,
    required this.projectId,
    required this.title,
    this.assigneeId,
    this.dueDate,
    this.status = TaskStatus.todo,
  });

  bool get isDone => status == TaskStatus.done;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'projectId': projectId,
        'title': title,
        'assigneeId': assigneeId,
        'dueDate': dueDate?.toIso8601String(),
        'status': status.name,
      };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json['id'] as String,
        projectId: json['projectId'] as String,
        title: json['title'] as String,
        assigneeId: json['assigneeId'] as String?,
        dueDate: json['dueDate'] == null
            ? null
            : DateTime.parse(json['dueDate'] as String),
        status: TaskStatus.values.byName(json['status'] as String),
      );

  Task copyWith({
    String? id,
    String? projectId,
    String? title,
    String? assigneeId,
    DateTime? dueDate,
    TaskStatus? status,
    bool clearAssignee = false,
    bool clearDueDate = false,
  }) {
    return Task(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      title: title ?? this.title,
      assigneeId: clearAssignee ? null : (assigneeId ?? this.assigneeId),
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      status: status ?? this.status,
    );
  }
}
