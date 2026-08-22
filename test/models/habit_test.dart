import 'package:flutter_test/flutter_test.dart';
import 'package:arise/models/habit.dart';
import 'package:arise/utils/date_utils.dart' as du;

/// Fester Bezugstag, damit die Tests nicht um Mitternacht kippen.
final _heute = DateTime(2026, 3, 15, 12, 0);
final _gestern = DateTime(2026, 3, 14, 12, 0);

Habit _habit({bool isDone = false, String? lastDone, int streak = 0}) => Habit(
  id: 'h1',
  name: 'Meditieren',
  isDone: isDone,
  lastDoneDate: lastDone,
  streak: streak,
);

void main() {
  group('markDone', () {
    test('startet den Streak bei 1', () {
      final h = _habit();
      du.withFixedClock(_heute, h.markDone);
      expect(h.streak, 1);
      expect(h.isDone, isTrue);
      expect(h.lastDoneDate, '2026-03-15');
    });

    test('erhöht den Streak bei Erledigung am Folgetag', () {
      final h = _habit(streak: 5, lastDone: du.dateKey(_gestern));
      du.withFixedClock(_heute, h.markDone);
      expect(h.streak, 6);
    });

    test('ändert den Streak nicht bei erneutem Erledigen am selben Tag', () {
      final h = _habit(streak: 3, lastDone: du.dateKey(_heute), isDone: true);
      du.withFixedClock(_heute, h.markDone);
      expect(h.streak, 3);
    });

    test('setzt den Streak nach einem ausgelassenen Tag zurück', () {
      final h = _habit(streak: 9, lastDone: '2026-03-10');
      du.withFixedClock(_heute, h.markDone);
      expect(h.streak, 1);
    });
  });

  group('unmarkDone', () {
    test('nimmt einen frisch gesetzten Streak vollständig zurück', () {
      final h = _habit();
      du.withFixedClock(_heute, () {
        h.markDone();
        h.unmarkDone();
      });
      expect(h.streak, 0);
      expect(h.isDone, isFalse);
      expect(
        h.lastDoneDate,
        isNull,
        reason:
            'lastDoneDate muss zurückgesetzt werden, sonst blockiert '
            'es ein erneutes markDone',
      );
    });

    test('stellt den Zustand vor markDone wieder her (Streak 5 -> 6 -> 5)', () {
      final h = _habit(streak: 5, lastDone: du.dateKey(_gestern));
      du.withFixedClock(_heute, () {
        h.markDone();
        expect(h.streak, 6);
        h.unmarkDone();
      });
      expect(h.streak, 5);
      expect(h.lastDoneDate, '2026-03-14');
    });
  });

  group('Regression: Streak-Verlust durch Doppel-Tap', () {
    test('An/Aus/An führt zurück auf Streak 1, nicht auf 0', () {
      final h = _habit();
      du.withFixedClock(_heute, () {
        h.markDone();
        h.unmarkDone();
        h.markDone();
        expect(h.streak, 1);
        expect(h.isDoneToday, isTrue);
      });
    });

    test('versehentlicher Doppel-Tap verliert den laufenden Streak nicht', () {
      final h = _habit(streak: 5, lastDone: du.dateKey(_gestern));
      du.withFixedClock(_heute, () {
        h.markDone();
        h.unmarkDone();
        h.markDone();
      });
      expect(h.streak, 6, reason: 'der Tag darf nicht verloren gehen');
    });
  });

  group('isDoneToday', () {
    test('ist false, wenn die Erledigung von gestern stammt', () {
      final h = _habit(isDone: true, lastDone: du.dateKey(_gestern), streak: 2);
      expect(du.withFixedClock(_heute, () => h.isDoneToday), isFalse);
    });

    test('ist true direkt nach markDone', () {
      final h = _habit();
      expect(
        du.withFixedClock(_heute, () {
          h.markDone();
          return h.isDoneToday;
        }),
        isTrue,
      );
    });
  });

  test('JSON-Roundtrip erhält alle Felder', () {
    final h = _habit(isDone: true, lastDone: '2026-03-15', streak: 7);
    final back = Habit.fromJson(h.toJson());
    expect(back.id, h.id);
    expect(back.name, h.name);
    expect(back.isDone, isTrue);
    expect(back.lastDoneDate, '2026-03-15');
    expect(back.streak, 7);
  });

  test('fromJson füllt fehlende optionale Felder mit Defaults', () {
    final back = Habit.fromJson({'id': 'x', 'name': 'Lesen'});
    expect(back.isDone, isFalse);
    expect(back.streak, 0);
    expect(back.lastDoneDate, isNull);
  });
}
