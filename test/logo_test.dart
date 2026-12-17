import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:atlas/app.dart';

void main() {
  testWidgets('login logo renders as a square', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: AtlasApp()));
    await tester.pumpAndSettle();

    final Finder image = find.image(const AssetImage('assets/images/app_logo.png'));
    expect(image, findsOneWidget);
    final Size size = tester.getSize(image);
    expect(size.width, size.height,
        reason: 'The Atlas logo image must always be 1:1, not a rectangle.');
  });
}
