import 'enums.dart';

class Project {
  final String id;
  final ProjectType type;
  final String name;
  final String description;
  final String subject;
  final DateTime startDate;
  final DateTime dueDate;
  final String ownerId;
  final List<String> memberIds;
  final String? inviteCode;
  final List<String> links;

  const Project({
    required this.id,
    required this.type,
    required this.name,
    required this.description,
    required this.subject,
    required this.startDate,
    required this.dueDate,
    required this.ownerId,
    required this.memberIds,
    this.inviteCode,
    this.links = const <String>[],
  });

  bool get isGroup => type == ProjectType.group;
  bool get isSolo => type == ProjectType.solo;

  bool isOwner(String userId) => ownerId == userId;
  bool hasMember(String userId) => memberIds.contains(userId);

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'type': type.name,
        'name': name,
        'description': description,
        'subject': subject,
        'startDate': startDate.toIso8601String(),
        'dueDate': dueDate.toIso8601String(),
        'ownerId': ownerId,
        'memberIds': memberIds,
        'inviteCode': inviteCode,
        'links': links,
      };

  factory Project.fromJson(Map<String, dynamic> json) => Project(
        id: json['id'] as String,
        type: ProjectType.values.byName(json['type'] as String),
        name: json['name'] as String,
        description: json['description'] as String? ?? '',
        subject: json['subject'] as String? ?? '',
        startDate: DateTime.parse(json['startDate'] as String),
        dueDate: DateTime.parse(json['dueDate'] as String),
        ownerId: json['ownerId'] as String,
        memberIds: List<String>.from(json['memberIds'] as List<dynamic>),
        inviteCode: json['inviteCode'] as String?,
        links: List<String>.from(json['links'] as List<dynamic>? ?? <dynamic>[]),
      );

  Project copyWith({
    String? id,
    ProjectType? type,
    String? name,
    String? description,
    String? subject,
    DateTime? startDate,
    DateTime? dueDate,
    String? ownerId,
    List<String>? memberIds,
    String? inviteCode,
    List<String>? links,
  }) {
    return Project(
      id: id ?? this.id,
      type: type ?? this.type,
      name: name ?? this.name,
      description: description ?? this.description,
      subject: subject ?? this.subject,
      startDate: startDate ?? this.startDate,
      dueDate: dueDate ?? this.dueDate,
      ownerId: ownerId ?? this.ownerId,
      memberIds: memberIds ?? this.memberIds,
      inviteCode: inviteCode ?? this.inviteCode,
      links: links ?? this.links,
    );
  }
}
