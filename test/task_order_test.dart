import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:atlas/app.dart';
import 'package:atlas/models/enums.dart';
import 'package:atlas/models/note.dart';
import 'package:atlas/models/project.dart';
import 'package:atlas/models/task.dart';
import 'package:atlas/providers/app_providers.dart';

void main() {
  testWidgets('new tasks go on top and done tasks go to the bottom',
      (WidgetTester tester) async {
    final Project project = Project(
      id: 'p_order',
      type: ProjectType.group,
      name: 'Order Test',
      description: '',
      subject: '',
      startDate: DateTime(2026, 12, 1),
      dueDate: DateTime(2026, 12, 30),
      ownerId: 'u_juan',
      memberIds: const <String>['u_juan'],
    );
    final Task doneTask = Task(
      id: 't_done',
      projectId: 'p_order',
      title: 'Done task',
      status: TaskStatus.done,
    );
    final Task todoTask = Task(
      id: 't_todo',
      projectId: 'p_order',
      title: 'Todo task',
      status: TaskStatus.todo,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          isLoggedInProvider.overrideWith((ref) => true),
          selectedProjectIdProvider.overrideWith((ref) => 'p_order'),
          projectsProvider.overrideWith((ref) => <Project>[project]),
          tasksProvider.overrideWith((ref) => <String, List<Task>>{
                'p_order': <Task>[doneTask, todoTask],
              }),
          notesProvider.overrideWith((ref) => <String, List<Note>>{
                'p_order': <Note>[],
              }),
        ],
        child: const AtlasApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tasks'));
    await tester.pumpAndSettle();

    // Even though "Done task" was first in the list, it is shown last.
    expect(
      tester.getTopLeft(find.text('Todo task')).dy,
      lessThan(tester.getTopLeft(find.text('Done task')).dy),
    );

    // Add a new task: it should appear above the older ones.
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Fresh task');
    await tester.ensureVisible(find.text('Add task'));
    await tester.tap(find.text('Add task'));
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.text('Fresh task')).dy,
      lessThan(tester.getTopLeft(find.text('Todo task')).dy),
    );
  });
}
