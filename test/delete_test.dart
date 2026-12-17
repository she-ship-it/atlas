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
  testWidgets('the owner can delete a project', (WidgetTester tester) async {
    final Project project = Project(
      id: 'p_delete',
      type: ProjectType.group,
      name: 'Delete Test',
      description: '',
      subject: '',
      startDate: DateTime(2026, 12, 1),
      dueDate: DateTime(2026, 12, 30),
      ownerId: 'u_juan',
      memberIds: const <String>['u_juan'],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          isLoggedInProvider.overrideWith((ref) => true),
          selectedProjectIdProvider.overrideWith((ref) => 'p_delete'),
          projectsProvider.overrideWith((ref) => <Project>[project]),
          tasksProvider.overrideWith((ref) => <String, List<Task>>{
                'p_delete': <Task>[],
              }),
          notesProvider.overrideWith((ref) => <String, List<Note>>{
                'p_delete': <Note>[],
              }),
        ],
        child: const AtlasApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();

    expect(find.text('Delete project?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('My projects'), findsOneWidget);
    expect(find.text('Delete Test'), findsNothing);
  });
}
