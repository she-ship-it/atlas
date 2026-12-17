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
  testWidgets('log out asks for confirmation before leaving',
      (WidgetTester tester) async {
    await tester.pumpWidget(_app(overrides: <Override>[
      isLoggedInProvider.overrideWith((ref) => true),
      navIndexProvider.overrideWith((ref) => 1),
    ]));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect(
      find.text('Are you sure you want to log out?'),
      findsOneWidget,
    );
    expect(find.text('Log In'), findsNothing);

    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Cancel'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Profile'), findsWidgets);

    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Log out'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Log In'), findsOneWidget);
  });

  testWidgets('create account screen renders with password rules',
      (WidgetTester tester) async {
    await tester.pumpWidget(_app(overrides: <Override>[
      authPageProvider.overrideWith((ref) => 1),
    ]));
    await tester.pumpAndSettle();

    expect(find.text('Create account'), findsWidgets);
    expect(
      find.text('8-20 characters. Spaces are not allowed.'),
      findsNothing,
    );
    expect(find.byIcon(Icons.visibility_off_outlined), findsNWidgets(2));
  });

  testWidgets('space error appears only when a space is typed',
      (WidgetTester tester) async {
    await tester.pumpWidget(_app(overrides: <Override>[
      authPageProvider.overrideWith((ref) => 1),
    ]));
    await tester.pumpAndSettle();

    expect(find.text('Spaces are not allowed'), findsNothing);
    expect(find.text('0/20'), findsNothing);

    final Finder password = find.byType(TextFormField).at(2);
    await tester.enterText(password, 'password123');
    await tester.pump();
    expect(find.text('Spaces are not allowed'), findsNothing);

    await tester.enterText(password, 'pass word');
    await tester.pump();
    expect(find.text('Spaces are not allowed'), findsOneWidget);
  });

  testWidgets('password eye toggle shows and hides the password',
      (WidgetTester tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
    await tester.tap(find.byIcon(Icons.visibility_off_outlined));
    await tester.pump();
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);

    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
  });

  testWidgets('create account rejects passwords with spaces',
      (WidgetTester tester) async {
    await tester.pumpWidget(_app(overrides: <Override>[
      authPageProvider.overrideWith((ref) => 1),
    ]));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Test User');
    await tester.enterText(find.byType(TextFormField).at(1), 'test@school.edu');
    await tester.enterText(find.byType(TextFormField).at(2), 'pass word');
    await tester.enterText(find.byType(TextFormField).at(3), 'pass word');
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.pump();
    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    expect(find.text('Spaces are not allowed'), findsOneWidget);
    expect(find.text('My projects'), findsNothing);
  });

  testWidgets('sign up saves the password for the next login',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await LocalStorage.init();
    await LocalStorage.clear();

    await tester.pumpWidget(_app(overrides: <Override>[
      authPageProvider.overrideWith((ref) => 1),
    ]));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'She Smith');
    await tester.enterText(find.byType(TextFormField).at(1), 'she@gmail.com');
    await tester.enterText(find.byType(TextFormField).at(2), 'mypassword1');
    await tester.enterText(find.byType(TextFormField).at(3), 'mypassword1');
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.pump();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(
      LocalStorage.loadCredentials()?['she@gmail.com'],
      'mypassword1',
    );
  });

  testWidgets('valid sign up goes straight into the app',
      (WidgetTester tester) async {
    await tester.pumpWidget(_app(overrides: <Override>[
      authPageProvider.overrideWith((ref) => 1),
    ]));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Test User');
    await tester.enterText(find.byType(TextFormField).at(1), 'test@school.edu');
    await tester.enterText(find.byType(TextFormField).at(2), 'password123');
    await tester.enterText(find.byType(TextFormField).at(3), 'password123');
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.pump();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.text('My projects'), findsOneWidget);
    expect(find.text('Hi, Test'), findsOneWidget);
  });
}
