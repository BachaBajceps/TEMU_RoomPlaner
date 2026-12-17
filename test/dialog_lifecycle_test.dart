// Testy okienek: nie mogą się psuć przy zamykaniu.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:room_planer/shared/project_dialogs.dart';

Future<void> _hideKeyboardDuringDismissal(WidgetTester tester) async {
  // Schowaj klawiaturę w trakcie zamykania okienka.
  tester.view.viewInsets = const FakeViewPadding(bottom: 220);
  await tester.pump(const Duration(milliseconds: 16));
  tester.view.viewInsets = FakeViewPadding.zero;
  await tester.pump(const Duration(milliseconds: 16));
  await tester.pumpAndSettle();
}

void main() {
  // Okienko z tekstem.
  testWidgets('project name survives keyboard and dialog dismissal', (
    tester,
  ) async {
    String? result;
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await textDialog(
                  context,
                  'Nowy projekt',
                  'Nazwa pokoju',
                  'Pokój',
                );
              },
              child: const Text('Otwórz'),
            ),
          ),
        ),
      ),
    );
    // Otwórz, wpisz nazwę i zapisz.
    await tester.tap(find.text('Otwórz'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Test pokoju');
    await tester.tap(find.text('Zapisz'));
    await tester.pump();
    await _hideKeyboardDuringDismissal(tester);
    // Tekst wrócił i nie było błędu.
    expect(result, 'Test pokoju');
    expect(tester.takeException(), isNull);
  });

  // Okienko z liczbami.
  testWidgets('number fields survive keyboard and dialog dismissal', (
    tester,
  ) async {
    List<double>? result;
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await numberDialog(
                  context,
                  'Wymiary',
                  ['Szerokość', 'Długość'],
                  [4, 5],
                );
              },
              child: const Text('Otwórz'),
            ),
          ),
        ),
      ),
    );
    // Otwórz, zmień pierwszą liczbę i zapisz.
    await tester.tap(find.text('Otwórz'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '3.5');
    await tester.tap(find.text('Zapisz'));
    await tester.pump();
    await _hideKeyboardDuringDismissal(tester);
    // Liczby wróciły i nie było błędu.
    expect(result, [3.5, 5.0]);
    expect(tester.takeException(), isNull);
  });
}
