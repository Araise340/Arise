import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:arise/main.dart';
import 'package:arise/screens/business_screen.dart';
import 'package:arise/screens/habits_screen.dart';
import 'package:arise/screens/notes_screen.dart';
import 'package:arise/screens/todos_screen.dart';
import 'package:arise/state/app_data.dart';
import 'package:arise/state/app_scope.dart';

/// Systemleisten, wie sie ein Android-Gerät mit Drei-Tasten-Navigation und
/// Statusleiste meldet. Seit Android 15 zeichnet das System darüber, die App
/// muss den Platz selbst freihalten.
const _systemLeisten = EdgeInsets.only(top: 48, bottom: 56);

Future<AppData> _daten() async {
  final d = AppData();
  await d.loadAll();
  return d;
}

Widget _mitLeisten(AppData data, Widget child) => AppScope(
      data: data,
      child: MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            padding: _systemLeisten,
            viewPadding: _systemLeisten,
          ),
          child: child,
        ),
      ),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({
        'habits': '[{"id":"1","name":"Laufen"},{"id":"2","name":"Lesen"}]',
        'note_categories': '[{"id":"1","name":"Ideen","content":"x"}]',
        'business_ideas': '[{"id":"1","text":"Idee"}]',
      }));

  /// Prüft, dass ein Widget vollständig außerhalb der Systemleisten liegt.
  void erwarteAusserhalbDerLeisten(WidgetTester tester, Finder f, String was) {
    final r = tester.getRect(f);
    final hoehe = tester.getSize(find.byType(MaterialApp)).height;
    expect(r.bottom, lessThanOrEqualTo(hoehe - _systemLeisten.bottom),
        reason: '$was ragt in die Navigationsleiste');
    expect(r.top, greaterThanOrEqualTo(_systemLeisten.top),
        reason: '$was ragt in die Statusleiste');
  }

  group('Systemleisten überlagern keine Bedienelemente', () {
    testWidgets('HabitsScreen: Aktionsknopf bleibt frei', (tester) async {
      await tester.pumpWidget(_mitLeisten(await _daten(), const HabitsScreen()));
      await tester.pumpAndSettle();

      erwarteAusserhalbDerLeisten(
          tester, find.byType(FloatingActionButton), 'der Aktionsknopf');
    });

    testWidgets('TodosScreen: Aktionsknopf bleibt frei', (tester) async {
      await tester.pumpWidget(_mitLeisten(await _daten(), const TodosScreen()));
      await tester.pumpAndSettle();

      erwarteAusserhalbDerLeisten(
          tester, find.byType(FloatingActionButton), 'der Aktionsknopf');
    });

    testWidgets('NotesScreen: Aktionsknopf bleibt frei', (tester) async {
      await tester.pumpWidget(_mitLeisten(await _daten(), const NotesScreen()));
      await tester.pumpAndSettle();

      erwarteAusserhalbDerLeisten(
          tester, find.byType(FloatingActionButton), 'der Aktionsknopf');
    });

    testWidgets('BusinessScreen: Aktionsknopf bleibt frei', (tester) async {
      await tester
          .pumpWidget(_mitLeisten(await _daten(), const BusinessScreen()));
      await tester.pumpAndSettle();

      erwarteAusserhalbDerLeisten(
          tester, find.byType(FloatingActionButton), 'der Aktionsknopf');
    });

    testWidgets('Listeninhalt bleibt oberhalb der Navigationsleiste',
        (tester) async {
      await tester.pumpWidget(_mitLeisten(await _daten(), const HabitsScreen()));
      await tester.pumpAndSettle();

      final hoehe = tester.getSize(find.byType(MaterialApp)).height;
      final liste = tester.getRect(find.byType(Scrollable).first);
      expect(liste.bottom, lessThanOrEqualTo(hoehe - _systemLeisten.bottom),
          reason: 'die Liste reicht unter die Navigationsleiste');
    });
  });

  group('Ladescreen', () {
    testWidgets('Inhalt liegt zwischen den Systemleisten', (tester) async {
      await tester.pumpWidget(const AriseApp());
      await tester.pump();

      final r = tester.getRect(find.text('ARISE'));
      final hoehe = tester.getSize(find.byType(MaterialApp)).height;
      expect(r.top, greaterThanOrEqualTo(0.0));
      expect(r.bottom, lessThanOrEqualTo(hoehe));

      // Mindestanzeigedauer des Ladescreens auslaufen lassen, sonst bleibt
      // beim Testende ein Timer offen.
      await tester.pumpAndSettle(const Duration(seconds: 2));
    });
  });
}
