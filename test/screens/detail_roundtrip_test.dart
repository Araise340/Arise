import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:arise/screens/notes_screen.dart';
import 'package:arise/screens/home_screen.dart';

import '../helpers.dart';

void main() {
  testWidgets('Notiz öffnen, tippen und zurück — ohne Ausnahme', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'note_categories': '[{"id":"1","name":"Ideen","content":""}]',
    });
    final (:widget, :data) = await withAppData(const NotesScreen());
    await tester.pumpWidget(widget);
    await tester.pumpAndSettle();

    await tester.tap(find.text('IDEEN'));
    // pump statt pumpAndSettle: der Detail-Screen zeigt eine dauerhaft
    // laufende "Speichern ..."-Anzeige, die nie zur Ruhe kommt. Zwei Pumps,
    // weil der erste die Route anstößt und der zweite sie aufbaut.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    await tester.enterText(find.byType(TextField).first, 'Mein Text');
    await tester.pump(const Duration(milliseconds: 800));

    // Zurück: dispose() des Detail-Screens ruft onChanged() des Eltern-Screens.
    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(
      tester.takeException(),
      isNull,
      reason: 'der Abbau des Detail-Screens darf nicht werfen',
    );
    expect(data.noteCategories.single.content, 'Mein Text');
  });

  testWidgets('Trainingskategorie öffnen und zurück — ohne Ausnahme', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'training_categories':
          '[{"id":"1","name":"Push","exercises":[{"id":"a","name":"Bankdrücken"}]}]',
    });
    final (:widget, :data) = await withAppData(const HomeScreen());
    await tester.pumpWidget(widget);
    await tester.pumpAndSettle();

    await tester.tap(find.text('PUSH'));
    await tester.pumpAndSettle();
    expect(find.text('Bankdrücken'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(data.trainingCategories.single.exercises, hasLength(1));
  });
}
