import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:arise/models/habit.dart';
import 'package:arise/screens/habits_screen.dart';
import 'package:arise/screens/business_screen.dart';
import 'package:arise/services/habit_storage_service.dart';
import 'package:arise/services/business_storage_service.dart';

import '../helpers.dart';

Future<void> _seedHabits(List<String> namen) async {
  SharedPreferences.setMockInitialValues({});
  await HabitStorageService().saveHabits([
    for (var i = 0; i < namen.length; i++) Habit(id: 'h$i', name: namen[i]),
  ]);
}

void main() {
  group('Löschen trifft den richtigen Eintrag', () {
    testWidgets('Wischen auf dem mittleren Habit löscht genau diesen', (
      tester,
    ) async {
      await _seedHabits(['Alpha', 'Beta', 'Gamma']);

      await tester.pumpWidget((await withAppData(const HabitsScreen())).widget);
      await tester.pumpAndSettle();
      expect(find.text('Beta'), findsOneWidget);

      await tester.drag(find.text('Beta'), const Offset(-600, 0));
      await tester.pumpAndSettle();

      expect(find.text('Beta'), findsNothing, reason: 'Beta sollte weg sein');
      expect(find.text('Alpha'), findsOneWidget);
      expect(find.text('Gamma'), findsOneWidget);
    });

    testWidgets('die Löschung wird korrekt persistiert', (tester) async {
      await _seedHabits(['Alpha', 'Beta', 'Gamma']);

      await tester.pumpWidget((await withAppData(const HabitsScreen())).widget);
      await tester.pumpAndSettle();
      await tester.drag(find.text('Beta'), const Offset(-600, 0));
      await tester.pumpAndSettle();

      final gespeichert = await HabitStorageService().loadHabits();
      expect(gespeichert.map((h) => h.name), ['Alpha', 'Gamma']);
    });

    testWidgets('zwei Löschungen nacheinander treffen beide das Richtige', (
      tester,
    ) async {
      await _seedHabits(['Alpha', 'Beta', 'Gamma', 'Delta']);

      await tester.pumpWidget((await withAppData(const HabitsScreen())).widget);
      await tester.pumpAndSettle();

      await tester.drag(find.text('Beta'), const Offset(-600, 0));
      await tester.pumpAndSettle();
      await tester.drag(find.text('Delta'), const Offset(-600, 0));
      await tester.pumpAndSettle();

      final gespeichert = await HabitStorageService().loadHabits();
      expect(gespeichert.map((h) => h.name), ['Alpha', 'Gamma']);
    });

    testWidgets('Business: Wischen löscht die richtige Idee', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(
        (await withAppData(const BusinessScreen())).widget,
      );
      await tester.pumpAndSettle();

      for (final t in ['Erste', 'Zweite', 'Dritte']) {
        await tester.tap(find.byType(FloatingActionButton));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), t);
        await tester.tap(find.text('Hinzufügen'));
        await tester.pumpAndSettle();
      }

      await tester.drag(find.text('Zweite'), const Offset(-600, 0));
      await tester.pumpAndSettle();

      expect(find.text('Zweite'), findsNothing);
      expect(find.text('Erste'), findsOneWidget);
      expect(find.text('Dritte'), findsOneWidget);
    });
  });

  group('IDs kollidieren nicht', () {
    testWidgets('mehrere Einträge in derselben Millisekunde bekommen '
        'unterschiedliche IDs', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(
        (await withAppData(const BusinessScreen())).widget,
      );
      await tester.pumpAndSettle();

      // Absicherung gegen doppelte Dismissible-Keys. Die eigentliche
      // Kollision des alten Ansatzes ist in test/utils/id_test.dart belegt —
      // hier läuft die Test-Uhr zwischen den Anlagen weiter, deshalb würde
      // dieser Weg allein den alten Fehler nicht aufdecken.
      for (final t in ['A', 'B', 'C', 'D', 'E']) {
        await tester.tap(find.byType(FloatingActionButton));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), t);
        await tester.tap(find.text('Hinzufügen'));
        await tester.pumpAndSettle();
      }

      expect(tester.takeException(), isNull);

      final ids = (await BusinessStorageService().loadIdeas())
          .map((i) => i.id)
          .toList();
      expect(ids, hasLength(5));
      expect(ids.toSet().length, 5, reason: 'alle IDs müssen eindeutig sein');
    });
  });
}
