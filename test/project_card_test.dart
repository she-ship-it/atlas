import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:atlas/app.dart';
import 'package:atlas/models/enums.dart';
import 'package:atlas/models/note.dart';
import 'package:atlas/models/project.dart';
import 'package:atlas/models/task.dart';
import 'package:atlas/providers/app_providers.dart';

void main() {
  testWidgets('a project with no tasks shows To do, not Done',
      (WidgetTester tester) async {
    final Project emptyProject = Project(
      id: 'p_empty',
      type: ProjectType.group,
      name: 'Empty Project',
      description: '',
      subject: '',
      startDate: DateTime(2026, 12, 1),
      dueDate: DateTime(2026, 12, 30),
      ownerId: 'u_juan',
      memberIds: const <String>['u_juan', 'u_maria', 'u_ryan'],
      inviteCode: 'TEST-1234',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          isLoggedInProvider.overrideWith((ref) => true),
          projectsProvider.overrideWith((ref) => <Project>[emptyProject]),
          tasksProvider.overrideWith((ref) => <String, List<Task>>{
                'p_empty': <Task>[],
              }),
          notesProvider.overrideWith((ref) => <String, List<Note>>{
                'p_empty': <Note>[],
              }),
        ],
        child: const AtlasApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Empty Project'), findsOneWidget);
    expect(find.text('To do'), findsWidgets);
    expect(find.text('Done'), findsNothing);
    expect(find.text('0%'), findsOneWidget);
  });
}
