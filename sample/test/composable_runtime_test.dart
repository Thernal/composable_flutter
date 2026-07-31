import 'package:composable_sample/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('sample exposes separate composable use-case screens', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SampleHome()));

    expect(find.text('State'), findsWidgets);
    expect(find.text('0'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(find.text('1'), findsOneWidget);

    await tester.tap(find.text('Patterns'));
    await tester.pump();

    await tester.enterText(
      find.byKey(const ValueKey('pattern-search-field')),
      'focus',
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('rememberFocusNode'), findsOneWidget);
    expect(find.text('rememberTextEditingController'), findsNothing);

    await tester.pump(const Duration(milliseconds: 700));
  });
}
