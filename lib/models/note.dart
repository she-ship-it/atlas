class Note {
  final String id;
  final String projectId;
  final String text;
  final String authorId;
  final String authorName;
  final DateTime createdAt;
  final DateTime? editedAt;

  const Note({
    required this.id,
    required this.projectId,
    required this.text,
    required this.authorId,
    required this.authorName,
    required this.createdAt,
    this.editedAt,
  });

  /// A note shows "Edited" when it has been changed after posting.
  bool get isEdited => editedAt != null;

  bool isAuthor(String userId) => authorId == userId;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'projectId': projectId,
        'text': text,
        'authorId': authorId,
        'authorName': authorName,
        'createdAt': createdAt.toIso8601String(),
        'editedAt': editedAt?.toIso8601String(),
      };

  factory Note.fromJson(Map<String, dynamic> json) => Note(
        id: json['id'] as String,
        projectId: json['projectId'] as String,
        text: json['text'] as String,
        authorId: json['authorId'] as String,
        authorName: json['authorName'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        editedAt: json['editedAt'] == null
            ? null
            : DateTime.parse(json['editedAt'] as String),
      );

  Note copyWith({
    String? id,
    String? projectId,
    String? text,
    String? authorId,
    String? authorName,
    DateTime? createdAt,
    DateTime? editedAt,
  }) {
    return Note(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      text: text ?? this.text,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      createdAt: createdAt ?? this.createdAt,
      editedAt: editedAt ?? this.editedAt,
    );
  }
}
