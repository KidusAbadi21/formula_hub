import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:formula_hub/screens/main_screen.dart';

void main() {
  testWidgets('back from a pushed screen returns to its previous screen', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: MainScreen()));

    await tester.tap(find.text('Physics (11th Grade)'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Chapters'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is PopScope && !widget.canPop,
      ),
      findsOneWidget,
    );

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Formula Nest'), findsOneWidget);
  });

  testWidgets('back from a non-home tab root returns to Home', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: MainScreen()));

    await tester.tap(find.text('Search').last);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Search is coming soon'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Formula Nest'), findsOneWidget);
  });
}
