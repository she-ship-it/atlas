import 'dart:ui' show Color;

/// A lightweight user used for avatars and author names in Phase 1.
/// In Phase 2 this will come from Firebase Auth.
class AppUser {
  final String id;
  final String name;
  final String email;
  final String initials;
  final Color avatarColor;
  final bool isMe;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.initials,
    required this.avatarColor,
    this.isMe = false,
  });

  String get firstName => name.split(' ').first;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'email': email,
        'initials': initials,
        'avatarColor': avatarColor.toARGB32(),
        'isMe': isMe,
      };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        initials: json['initials'] as String,
        avatarColor: Color(json['avatarColor'] as int),
        isMe: json['isMe'] as bool? ?? false,
      );
}
