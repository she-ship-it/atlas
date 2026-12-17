import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atlas/models/enums.dart';
import 'package:atlas/models/note.dart';
import 'package:atlas/models/project.dart';
import 'package:atlas/models/task.dart';
import 'package:atlas/services/local_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('projects, tasks and notes survive a save/load round-trip', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await LocalStorage.init();

    final Project project = Project(
      id: 'p_test',
      type: ProjectType.group,
      name: 'Saved Project',
      description: 'Description',
      subject: 'IT 401',
      startDate: DateTime(2026, 1, 1),
      dueDate: DateTime(2026, 2, 1),
      ownerId: 'u_juan',
      memberIds: const <String>['u_juan', 'u_maria'],
      inviteCode: 'ABCD-1234',
      links: const <String>['Drive folder'],
    );
    final Task task = Task(
      id: 't_test',
      projectId: 'p_test',
      title: 'Saved task',
      assigneeId: 'u_maria',
      dueDate: DateTime(2026, 1, 20),
      status: TaskStatus.inProgress,
    );
    final Note note = Note(
      id: 'n_test',
      projectId: 'p_test',
      text: 'Saved note',
      authorId: 'u_juan',
      authorName: 'Juan',
      createdAt: DateTime(2026, 1, 5),
      editedAt: DateTime(2026, 1, 6),
    );

    await LocalStorage.saveProjects(<Project>[project]);
    await LocalStorage.saveTasks(<String, List<Task>>{'p_test': <Task>[task]});
    await LocalStorage.saveNotes(<String, List<Note>>{'p_test': <Note>[note]});

    final List<Project>? loadedProjects = LocalStorage.loadProjects();
    final Map<String, List<Task>>? loadedTasks = LocalStorage.loadTasks();
    final Map<String, List<Note>>? loadedNotes = LocalStorage.loadNotes();

    expect(loadedProjects, hasLength(1));
    expect(loadedProjects!.first.name, 'Saved Project');
    expect(loadedProjects.first.dueDate, DateTime(2026, 2, 1));
    expect(loadedProjects.first.memberIds, <String>['u_juan', 'u_maria']);

    expect(loadedTasks!['p_test'], hasLength(1));
    expect(loadedTasks['p_test']!.first.status, TaskStatus.inProgress);
    expect(loadedTasks['p_test']!.first.assigneeId, 'u_maria');

    expect(loadedNotes!['p_test'], hasLength(1));
    expect(loadedNotes['p_test']!.first.isEdited, isTrue);
    expect(loadedNotes['p_test']!.first.text, 'Saved note');
  });
}
