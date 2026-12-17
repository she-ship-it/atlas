import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atlas/app.dart';
import 'package:atlas/providers/app_providers.dart';
import 'package:atlas/services/local_storage.dart';

Widget _app({List<Override> overrides = const <Override>[]}) {
  return ProviderScope(overrides: overrides, child: const AtlasApp());
}

void main() {
  testWidgets('login uses the entered email, not the fixed sample name',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await LocalStorage.init();
    await LocalStorage.clear();
    await LocalStorage.saveCredentials('test.user@school.edu', 'password123');

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField).at(0),
      'test.user@school.edu',
    );
    await tester.enterText(find.byType(TextField).at(1), 'password123');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.text('Hi, Test'), findsOneWidget);
    expect(find.text('Hi, Juan'), findsNothing);
  });

  testWidgets('an incorrect password does not enter the app',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await LocalStorage.init();
    await LocalStorage.clear();
    await LocalStorage.saveCredentials('juan@school.edu', 'correctpass');

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'juan@school.edu');
    await tester.enterText(find.byType(TextField).at(1), 'wrongpass');
    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    expect(find.text('Incorrect password'), findsOneWidget);
    expect(find.text('My projects'), findsNothing);
  });

  testWidgets('login without an account tells the user to create one',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await LocalStorage.init();
    await LocalStorage.clear();

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'juan@school.edu');
    await tester.enterText(find.byType(TextField).at(1), 'anypassword');
    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    expect(
      find.text('No account found. Create an account first.'),
      findsOneWidget,
    );
    expect(find.text('My projects'), findsNothing);
  });

  testWidgets('a new group project has only the owner as a member',
      (WidgetTester tester) async {
    await tester.pumpWidget(_app(overrides: <Override>[
      isLoggedInProvider.overrideWith((ref) => true),
    ]));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Fresh Group');
    await tester.ensureVisible(find.text('Create project'));
    await tester.tap(find.text('Create project'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Fresh Group'));
    await tester.pump();
    await tester.tap(find.text('Fresh Group'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Members'));
    await tester.pumpAndSettle();

    expect(find.text('Maria Alvarez'), findsNothing);
    expect(find.text('Ryan Santos'), findsNothing);
    expect(find.text('Owner'), findsOneWidget);
  });
}
