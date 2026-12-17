import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/note.dart';
import '../models/project.dart';
import '../models/task.dart';
import '../models/user.dart';

/// Offline persistence for Phase 1. Data is stored on the device (or in the
/// browser's local storage on web), so it survives an app refresh.
/// Phase 2 replaces this with Firestore.
class LocalStorage {
  LocalStorage._();

  static const String _projectsKey = 'atlas_projects';
  static const String _tasksKey = 'atlas_tasks';
  static const String _notesKey = 'atlas_notes';
  static const String _userKey = 'atlas_user';
  static const String _credentialsKey = 'atlas_credentials';

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  static bool get isReady => _prefs != null;

  static List<Project>? loadProjects() {
    final List<String>? raw = _prefs?.getStringList(_projectsKey);
    if (raw == null) return null;
    return raw
        .map((String s) => Project.fromJson(jsonDecode(s) as Map<String, dynamic>))
        .toList();
  }

  static Future<void> saveProjects(List<Project> projects) async {
    await _prefs?.setStringList(
      _projectsKey,
      projects.map((Project p) => jsonEncode(p.toJson())).toList(),
    );
  }

  static Map<String, List<Task>>? loadTasks() {
    final String? raw = _prefs?.getString(_tasksKey);
    if (raw == null) return null;
    final Map<String, dynamic> decoded =
        jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map(
      (String key, dynamic value) => MapEntry<String, List<Task>>(
        key,
        (value as List<dynamic>)
            .map((dynamic e) => Task.fromJson(e as Map<String, dynamic>))
            .toList(),
      ),
    );
  }

  static Future<void> saveTasks(Map<String, List<Task>> tasks) async {
    final Map<String, dynamic> encoded = <String, dynamic>{
      for (final MapEntry<String, List<Task>> entry in tasks.entries)
        entry.key: entry.value.map((Task t) => t.toJson()).toList(),
    };
    await _prefs?.setString(_tasksKey, jsonEncode(encoded));
  }

  static Map<String, List<Note>>? loadNotes() {
    final String? raw = _prefs?.getString(_notesKey);
    if (raw == null) return null;
    final Map<String, dynamic> decoded =
        jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map(
      (String key, dynamic value) => MapEntry<String, List<Note>>(
        key,
        (value as List<dynamic>)
            .map((dynamic e) => Note.fromJson(e as Map<String, dynamic>))
            .toList(),
      ),
    );
  }

  static Future<void> saveNotes(Map<String, List<Note>> notes) async {
    final Map<String, dynamic> encoded = <String, dynamic>{
      for (final MapEntry<String, List<Note>> entry in notes.entries)
        entry.key: entry.value.map((Note n) => n.toJson()).toList(),
    };
    await _prefs?.setString(_notesKey, jsonEncode(encoded));
  }

  static AppUser? loadUser() {
    final String? raw = _prefs?.getString(_userKey);
    if (raw == null) return null;
    return AppUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  static Future<void> saveUser(AppUser user) async {
    await _prefs?.setString(_userKey, jsonEncode(user.toJson()));
  }

  static Map<String, String>? loadCredentials() {
    final String? raw = _prefs?.getString(_credentialsKey);
    if (raw == null) return null;
    final Map<String, dynamic> decoded =
        jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map(
      (String key, dynamic value) => MapEntry<String, String>(key, value as String),
    );
  }

  static Future<void> saveCredentials(String email, String password) async {
    await _prefs?.setString(
      _credentialsKey,
      jsonEncode(<String, String>{email: password}),
    );
  }

  /// Used only by tests to simulate a fresh install.
  static Future<void> clear() async {
    await _prefs?.remove(_projectsKey);
    await _prefs?.remove(_tasksKey);
    await _prefs?.remove(_notesKey);
    await _prefs?.remove(_userKey);
    await _prefs?.remove(_credentialsKey);
  }
}
