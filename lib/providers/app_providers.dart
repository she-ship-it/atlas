import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/sample_data.dart';
import '../models/enums.dart';
import '../models/note.dart';
import '../models/project.dart';
import '../models/task.dart';
import '../models/user.dart';
import '../services/local_storage.dart';

/// All app state lives here in Phase 1. Phase 2 will swap the sample
/// data providers for FirebaseAuth / Firestore stream providers.

final isLoggedInProvider = StateProvider<bool>((ref) => false);

/// 0 = Log in, 1 = Create account.
final authPageProvider = StateProvider<int>((ref) => 0);

/// 0 = Home, 1 = Profile.
final navIndexProvider = StateProvider<int>((ref) => 0);

final currentUserProvider = StateProvider<AppUser>(
  (ref) => LocalStorage.loadUser() ?? SampleData.me,
);

/// True once the user has created an account on this device.
final hasAccountProvider = Provider<bool>(
  (ref) => LocalStorage.loadCredentials() != null,
);

final usersProvider = Provider<Map<String, AppUser>>((ref) {
  final AppUser me = ref.watch(currentUserProvider);
  // Make sure the signed-in user is shown with their real name everywhere
  // (members list, assignee chips, note authors), not the sample name.
  return <String, AppUser>{...SampleData.users, me.id: me};
});

final homeFilterProvider = StateProvider<ProjectFilter>(
  (ref) => ProjectFilter.all,
);

/// When set, the project detail screen is shown instead of the current tab.
final selectedProjectIdProvider = StateProvider<String?>((ref) => null);

final projectsProvider = StateProvider<List<Project>>((ref) {
  return LocalStorage.loadProjects() ?? List<Project>.from(SampleData.projects);
});

final tasksProvider = StateProvider<Map<String, List<Task>>>((ref) {
  return LocalStorage.loadTasks() ??
      <String, List<Task>>{
        for (final entry in SampleData.tasksByProject.entries)
          entry.key: List<Task>.from(entry.value),
      };
});

final notesProvider = StateProvider<Map<String, List<Note>>>((ref) {
  return LocalStorage.loadNotes() ??
      <String, List<Note>>{
        for (final entry in SampleData.notesByProject.entries)
          entry.key: List<Note>.from(entry.value),
      };
});

final deadlineRemindersProvider = StateProvider<bool>((ref) => true);
final noteNotificationsProvider = StateProvider<bool>((ref) => true);

/// Convenience: the project currently open, or null.
final selectedProjectProvider = Provider<Project?>((ref) {
  final String? id = ref.watch(selectedProjectIdProvider);
  if (id == null) return null;
  final List<Project> projects = ref.watch(projectsProvider);
  for (final Project project in projects) {
    if (project.id == id) return project;
  }
  return null;
});

/// Convenience: tasks for the currently open project.
final selectedTasksProvider = Provider<List<Task>>((ref) {
  final String? id = ref.watch(selectedProjectIdProvider);
  if (id == null) return const <Task>[];
  return ref.watch(tasksProvider)[id] ?? const <Task>[];
});

/// Convenience: notes for the currently open project.
final selectedNotesProvider = Provider<List<Note>>((ref) {
  final String? id = ref.watch(selectedProjectIdProvider);
  if (id == null) return const <Note>[];
  return ref.watch(notesProvider)[id] ?? const <Note>[];
});
