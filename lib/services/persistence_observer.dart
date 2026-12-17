import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/note.dart';
import '../models/project.dart';
import '../models/task.dart';
import '../models/user.dart';
import '../providers/app_providers.dart';
import 'local_storage.dart';

/// Saves data automatically whenever a provider changes.
/// This keeps Phase 1 offline but persistent across app refreshes.
class PersistenceObserver extends ProviderObserver {
  @override
  void didUpdateProvider(
    ProviderBase<Object?> provider,
    Object? previousValue,
    Object? newValue,
    ProviderContainer container,
  ) {
    if (provider == projectsProvider && newValue is List<Project>) {
      LocalStorage.saveProjects(newValue);
    } else if (provider == tasksProvider &&
        newValue is Map<String, List<Task>>) {
      LocalStorage.saveTasks(newValue);
    } else if (provider == notesProvider &&
        newValue is Map<String, List<Note>>) {
      LocalStorage.saveNotes(newValue);
    } else if (provider == currentUserProvider && newValue is AppUser) {
      LocalStorage.saveUser(newValue);
    }
  }
}
