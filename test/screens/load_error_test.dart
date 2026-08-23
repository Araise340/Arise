import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:arise/screens/habits_screen.dart';
import 'package:arise/screens/business_screen.dart';
import 'package:arise/screens/todos_screen.dart';
import 'package:arise/widgets/load_error_view.dart';

import '../helpers.dart';

void main() {
  group('Defekte gespeicherte Daten blockieren die App nicht', () {
    testWidgets('HabitsScreen zeigt Fehlerhinweis statt Endlos-Spinner', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({'habits': 'kein-json{{{'});

      await tester.pumpWidget((await withAppData(const HabitsScreen())).widget);
      await tester.pumpAndSettle();

      expect(
        find.byType(CircularProgressIndicator),
        findsNothing,
        reason: 'der Spinner darf nicht stehenbleiben',
      );
      expect(find.byType(LoadErrorView), findsOneWidget);
    });

    testWidgets('BusinessScreen ebenso', (tester) async {
      SharedPreferences.setMockInitialValues({
        'business_ideas': '{nicht: liste}',
      });

      await tester.pumpWidget(
        (await withAppData(const BusinessScreen())).widget,
      );
      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(LoadErrorView), findsOneWidget);
    });

    testWidgets('TodosScreen ebenso', (tester) async {
      SharedPreferences.setMockInitialValues({'todo_items': '<<<kaputt>>>'});

      await tester.pumpWidget((await withAppData(const TodosScreen())).widget);
      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(LoadErrorView), findsOneWidget);
    });

    testWidgets('Eintrag mit fehlendem Pflichtfeld wird abgefangen', (
      tester,
    ) async {
      // valides JSON, aber 'name' fehlt -> Cast in fromJson wirft
      SharedPreferences.setMockInitialValues({'habits': '[{"id":"a"}]'});

      await tester.pumpWidget((await withAppData(const HabitsScreen())).widget);
      await tester.pumpAndSettle();

      expect(find.byType(LoadErrorView), findsOneWidget);
    });

    testWidgets('kein FAB im Fehlerzustand (schützt vor Überschreiben)', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({'habits': 'kaputt'});

      await tester.pumpWidget((await withAppData(const HabitsScreen())).widget);
      await tester.pumpAndSettle();

      expect(find.byType(FloatingActionButton), findsNothing);
    });

    testWidgets('defekte Daten werden nicht überschrieben', (tester) async {
      const kaputt = 'kaputt';
      SharedPreferences.setMockInitialValues({'habits': kaputt});

      await tester.pumpWidget((await withAppData(const HabitsScreen())).widget);
      await tester.pumpAndSettle();

      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getString('habits'),
        kaputt,
        reason: 'der gespeicherte Stand muss unangetastet bleiben',
      );
    });
  });

  group('Gesunder Pfad', () {
    testWidgets('leerer Speicher zeigt normalen Leerzustand', (tester) async {
      SharedPreferences.setMockInitialValues({});

      await tester.pumpWidget((await withAppData(const HabitsScreen())).widget);
      await tester.pumpAndSettle();

      expect(find.byType(LoadErrorView), findsNothing);
      expect(find.byType(FloatingActionButton), findsOneWidget);
    });

    testWidgets('gültige Daten werden angezeigt', (tester) async {
      SharedPreferences.setMockInitialValues({
        'habits': '[{"id":"1","name":"Laufen","isDone":false,"streak":3}]',
      });

      await tester.pumpWidget((await withAppData(const HabitsScreen())).widget);
      await tester.pumpAndSettle();

      expect(find.byType(LoadErrorView), findsNothing);
      expect(find.text('Laufen'), findsOneWidget);
    });
  });
}
