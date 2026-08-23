import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:arise/main.dart';
import 'package:arise/screens/habits_screen.dart';
import 'package:arise/screens/start_screen.dart';
import 'package:arise/state/app_data.dart';
import 'package:arise/state/app_scope.dart';
import 'package:arise/widgets/load_error_view.dart';

import 'package:arise/models/habit.dart';
import 'package:arise/services/habit_storage_service.dart';

import '../helpers.dart';

/// Zählt Lesezugriffe, um zu belegen, dass nach dem Vorladen keiner mehr kommt.
class _ZaehlenderSpeicher extends HabitStorageService {
  int lesevorgaenge = 0;

  @override
  Future<List<Habit>> loadHabits() {
    lesevorgaenge++;
    return super.loadHabits();
  }
}

/// Simuliert die echte Laufzeit eines Plattform-Aufrufs. Im Test liefert der
/// SharedPreferences-Mock sonst quasi sofort, wodurch ein nachladender Screen
/// seinen Ladekreis nie für einen sichtbaren Frame zeigt.
class _LangsamerSpeicher extends HabitStorageService {
  @override
  Future<List<Habit>> loadHabits() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return super.loadHabits();
  }
}

const _habitsJson =
    '[{"id":"1","name":"Laufen","isDone":false,"streak":3},'
    '{"id":"2","name":"Lesen","isDone":false,"streak":0}]';

void main() {
  _echteApp();
  group('Inhalt steht im ersten Frame', () {
    testWidgets('kein Ladekreis, Inhalt sofort sichtbar', (tester) async {
      SharedPreferences.setMockInitialValues({'habits': _habitsJson});
      final (:widget, :data) = await withAppData(const HabitsScreen());

      await tester.pumpWidget(widget); // genau ein Frame

      expect(
        find.byType(CircularProgressIndicator),
        findsNothing,
        reason: 'nach dem Vorladen darf kein Screen mehr nachladen',
      );
      expect(find.text('Laufen'), findsOneWidget);
      expect(find.text('Lesen'), findsOneWidget);
      expect(data.habits, hasLength(2));
    });
  });

  group('Seitenwechsel', () {
    testWidgets('liest den Speicher beim Wechseln nicht erneut', (
      tester,
    ) async {
      useTallSurface(tester);
      SharedPreferences.setMockInitialValues({'habits': _habitsJson});

      final spion = _ZaehlenderSpeicher();
      final data = AppData(habitStorage: spion);
      await data.loadAll();
      expect(spion.lesevorgaenge, 1, reason: 'einmal im Ladescreen');

      await tester.pumpWidget(
        AppScope(
          data: data,
          child: const MaterialApp(home: StartScreen()),
        ),
      );
      await tester.pumpAndSettle();

      for (var runde = 0; runde < 3; runde++) {
        await tester.tap(find.text('HABITS'));
        await tester.pumpAndSettle();
        await tester.pageBack();
        await tester.pumpAndSettle();
      }

      expect(
        spion.lesevorgaenge,
        1,
        reason: 'nach dem Vorladen darf kein Seitenwechsel mehr lesen',
      );
    });

    testWidgets('bleibt auch bei langsamem Speicher ohne Ladekreis', (
      tester,
    ) async {
      useTallSurface(tester);
      SharedPreferences.setMockInitialValues({'habits': _habitsJson});

      final data = AppData(habitStorage: _LangsamerSpeicher());
      // runAsync, weil Future.delayed sonst gegen die simulierte Testuhr läuft.
      // Die Wartezeit fällt einmalig im Ladescreen an.
      await tester.runAsync(() => data.loadAll());

      await tester.pumpWidget(
        AppScope(
          data: data,
          child: const MaterialApp(home: StartScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('HABITS'));
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 25));
        expect(
          find.byType(CircularProgressIndicator),
          findsNothing,
          reason: 'Frame $i des Seitenwechsels zeigte einen Ladekreis',
        );
      }
      await tester.pumpAndSettle();
      expect(find.text('Laufen'), findsOneWidget);
    });

    testWidgets('Hin- und Zurücknavigieren lädt nicht neu', (tester) async {
      useTallSurface(tester);
      SharedPreferences.setMockInitialValues({'habits': _habitsJson});
      final data = AppData();
      await data.loadAll();

      await tester.pumpWidget(
        AppScope(
          data: data,
          child: const MaterialApp(home: StartScreen()),
        ),
      );
      await tester.pumpAndSettle();

      for (var runde = 0; runde < 3; runde++) {
        await tester.tap(find.text('HABITS'));
        await tester.pumpAndSettle();
        expect(find.text('Laufen'), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsNothing);

        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.text('HABITS'), findsOneWidget);
      }
    });
  });

  group('Gemeinsamer Zustand', () {
    testWidgets('Änderung in einem Screen liegt sofort im Speicher', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({'habits': _habitsJson});
      final (:widget, :data) = await withAppData(const HabitsScreen());

      await tester.pumpWidget(widget);
      await tester.pumpAndSettle();

      expect(data.habits.first.streak, 3);
      await tester.tap(find.text('Laufen'));
      await tester.pumpAndSettle();

      expect(
        data.habits.first.isDoneToday,
        isTrue,
        reason: 'der zentrale Speicher muss die Änderung sehen',
      );
    });
  });

  group('Ladescreen', () {
    testWidgets('lädt vor und übergibt an den Start-Screen', (tester) async {
      useTallSurface(tester);
      SharedPreferences.setMockInitialValues({'habits': _habitsJson});

      await tester.pumpWidget(const AriseApp());
      await tester.pump();

      // Zuerst der Ladescreen.
      expect(find.text('ARISE'), findsOneWidget);
      expect(find.text('HABITS'), findsNothing);

      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Danach der Start-Screen, Daten sind da.
      expect(find.byType(StartScreen), findsOneWidget);
      expect(find.text('HABITS'), findsOneWidget);
    });
  });

  group('Fehler bleiben auf ihren Bereich beschränkt', () {
    testWidgets('ein defekter Bereich legt die anderen nicht lahm', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        'habits': 'kaputt',
        'todo_items': '[{"id":"1","text":"Einkaufen","date":"2026-03-15"}]',
      });

      final data = AppData();
      await data.loadAll();

      expect(data.hasError(Domain.habits), isTrue);
      expect(data.hasError(Domain.todos), isFalse);
      expect(data.todos, hasLength(1));
    });

    testWidgets('der betroffene Screen zeigt den Hinweis', (tester) async {
      SharedPreferences.setMockInitialValues({'habits': 'kaputt'});
      final (:widget, :data) = await withAppData(const HabitsScreen());

      await tester.pumpWidget(widget);
      await tester.pumpAndSettle();

      expect(find.byType(LoadErrorView), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsNothing);
    });

    test('defekte Daten werden nicht überschrieben', () async {
      SharedPreferences.setMockInitialValues({'habits': 'kaputt'});
      final data = AppData();
      await data.loadAll();

      await data.save(Domain.habits);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('habits'), 'kaputt');
    });
  });
}

/// Deckt ab, dass gepushte Routen den zentralen Speicher wirklich erreichen.
/// Liegt der AppScope unterhalb des Navigators (also innerhalb von `home:`),
/// sind gepushte Screens keine Nachfahren und AppScope.of schlägt fehl.
void _echteApp() {
  group('Echte App', () {
    testWidgets('Navigation aus der echten App heraus erreicht den Speicher',
        (tester) async {
      useTallSurface(tester);
      SharedPreferences.setMockInitialValues({'habits': _habitsJson});

      await tester.pumpWidget(const AriseApp());
      await tester.pumpAndSettle(const Duration(seconds: 2));

      expect(find.byType(StartScreen), findsOneWidget);

      await tester.tap(find.text('HABITS'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull,
          reason: 'gepushte Route muss den AppScope finden');
      expect(find.text('Laufen'), findsOneWidget);
    });
  });
}
