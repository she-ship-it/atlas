import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:atlas/app.dart';
import 'package:atlas/providers/app_providers.dart';

Widget _app({List<Override> overrides = const <Override>[]}) {
  return ProviderScope(overrides: overrides, child: const AtlasApp());
}

void main() {
  testWidgets('login screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    expect(find.text('Atlas'), findsWidgets);
    expect(find.text('Log In'), findsOneWidget);
    expect(
      find.text('Everything about your project, in one place.'),
      findsOneWidget,
    );
  });

  testWidgets('home renders all sample projects', (WidgetTester tester) async {
    await tester.pumpWidget(_app(overrides: <Override>[
      isLoggedInProvider.overrideWith((ref) => true),
    ]));
    await tester.pumpAndSettle();
    expect(find.text('My projects'), findsOneWidget);
    expect(find.text('Capstone'), findsOneWidget);
    expect(find.text('Research Paper'), findsOneWidget);
    expect(find.text('Math Reporting'), findsOneWidget);
    expect(find.text('Late'), findsOneWidget);
  });

  testWidgets('profile renders stats and toggles', (WidgetTester tester) async {
    await tester.pumpWidget(_app(overrides: <Override>[
      isLoggedInProvider.overrideWith((ref) => true),
      navIndexProvider.overrideWith((ref) => 1),
    ]));
    await tester.pumpAndSettle();
    expect(find.text('Profile'), findsWidgets);
    expect(find.text('Juan Dela Cruz'), findsOneWidget);
    expect(find.text('Join a group with an invite code'), findsOneWidget);
    expect(find.text('Deadline reminders'), findsOneWidget);
  });

  testWidgets('project detail renders all tabs', (WidgetTester tester) async {
    await tester.pumpWidget(_app(overrides: <Override>[
      isLoggedInProvider.overrideWith((ref) => true),
      selectedProjectIdProvider.overrideWith((ref) => 'p_capstone'),
    ]));
    await tester.pumpAndSettle();
    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('Tasks'), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Members'), findsOneWidget);
    expect(find.text('70%'), findsOneWidget);
  });
}
