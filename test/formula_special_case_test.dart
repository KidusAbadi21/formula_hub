import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formula_hub/models/formula.dart';
import 'package:formula_hub/screens/formula_detail_screen.dart';
import 'package:formula_hub/widgets/formula_card.dart';

void main() {
  const specialCaseIcon = Icons.info_outline_rounded;

  Formula formula({List<String> specialCases = const []}) => Formula(
    name: 'Example formula',
    expression: 'x = y',
    variables: const {},
    specialCases: specialCases,
    siUnit: '',
  );

  testWidgets('formula card shows the key information icon when needed', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FormulaCard(
            formula: formula(specialCases: const ['A special case']),
            sequence: 1,
            subject: 'Physics',
            chapterNumber: 1,
            onTap: () {},
          ),
        ),
      ),
    );

    expect(find.byIcon(specialCaseIcon), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('formula detail labels key information when present', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: FormulaDetailScreen(
          formula: formula(specialCases: const ['A special case']),
        ),
      ),
    );

    expect(find.text('FORMULA'), findsOneWidget);
    expect(find.byIcon(specialCaseIcon), findsNWidgets(2));
    expect(find.textContaining('Key Information'), findsOneWidget);
    expect(find.text('This formula has key information'), findsOneWidget);
  });

  testWidgets('formula detail omits key information when not needed', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: FormulaDetailScreen(formula: formula())),
    );

    expect(find.byIcon(specialCaseIcon), findsNothing);
    expect(find.text('Key Information'), findsNothing);
    expect(find.text('This formula has key information'), findsNothing);
  });
}
