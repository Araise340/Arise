import 'package:flutter_test/flutter_test.dart';
import 'package:arise/models/business_idea.dart';
import 'package:arise/models/calendar_event.dart';
import 'package:arise/models/dream_entry.dart';
import 'package:arise/models/exercise.dart';
import 'package:arise/models/note_category.dart';
import 'package:arise/models/todo_item.dart';
import 'package:arise/models/training_category.dart';
import 'package:arise/utils/date_utils.dart' as du;

void main() {
  group('TodoItem', () {
    test('Roundtrip erhält alle Felder', () {
      final t = TodoItem(
        id: '1',
        text: 'Einkaufen',
        date: '2026-03-15',
        isDone: true,
      );
      final b = TodoItem.fromJson(t.toJson());
      expect(b.id, '1');
      expect(b.text, 'Einkaufen');
      expect(b.date, '2026-03-15');
      expect(b.isDone, isTrue);
    });

    test('isDone fehlt -> false', () {
      final b = TodoItem.fromJson({
        'id': '1',
        'text': 'x',
        'date': '2026-01-01',
      });
      expect(b.isDone, isFalse);
    });

    test('dateKey nutzt das gemeinsame Format', () {
      expect(
        TodoItem.dateKey(DateTime(2026, 1, 5)),
        du.dateKey(DateTime(2026, 1, 5)),
      );
      expect(TodoItem.dateKey(DateTime(2026, 1, 5)), '2026-01-05');
    });
  });

  group('CalendarEvent', () {
    test('Roundtrip erhält alle Felder', () {
      final e = CalendarEvent(id: '2', text: 'Zahnarzt', date: '2026-04-01');
      final b = CalendarEvent.fromJson(e.toJson());
      expect(b.id, '2');
      expect(b.text, 'Zahnarzt');
      expect(b.date, '2026-04-01');
    });

    test('dateKey nutzt das gemeinsame Format', () {
      expect(CalendarEvent.dateKey(DateTime(2026, 9, 7)), '2026-09-07');
    });
  });

  group('Exercise', () {
    test('Roundtrip inkl. Nachkommastelle beim Gewicht', () {
      final e = Exercise(
        id: '3',
        name: 'Bankdrücken',
        maxWeight: 82.5,
        isDone: true,
        lastDoneDate: '2026-03-15',
      );
      final b = Exercise.fromJson(e.toJson());
      expect(b.name, 'Bankdrücken');
      expect(b.maxWeight, 82.5);
      expect(b.lastDoneDate, '2026-03-15');
    });

    test('maxWeight darf null sein', () {
      final b = Exercise.fromJson({'id': '3', 'name': 'Klimmzüge'});
      expect(b.maxWeight, isNull);
      expect(b.isDone, isFalse);
    });

    test('ganzzahliges Gewicht aus JSON wird zu double', () {
      final b = Exercise.fromJson({'id': '3', 'name': 'x', 'maxWeight': 80});
      expect(b.maxWeight, 80.0);
      expect(b.maxWeight, isA<double>());
    });

    test('isDoneToday ist false, wenn die Erledigung von gestern stammt', () {
      final e = Exercise(
        id: '3',
        name: 'x',
        isDone: true,
        lastDoneDate: '2026-03-14',
      );
      expect(
        du.withFixedClock(DateTime(2026, 3, 15), () => e.isDoneToday),
        isFalse,
      );
    });

    test('isDoneToday ist true am selben Tag', () {
      final e = Exercise(
        id: '3',
        name: 'x',
        isDone: true,
        lastDoneDate: '2026-03-15',
      );
      expect(
        du.withFixedClock(DateTime(2026, 3, 15), () => e.isDoneToday),
        isTrue,
      );
    });
  });

  group('TrainingCategory', () {
    test('Roundtrip erhält verschachtelte Übungen', () {
      final c = TrainingCategory(
        id: '4',
        name: 'Push',
        exercises: [
          Exercise(id: 'a', name: 'Bankdrücken', maxWeight: 100),
          Exercise(id: 'b', name: 'Dips'),
        ],
      );
      final b = TrainingCategory.fromJson(c.toJson());
      expect(b.exercises, hasLength(2));
      expect(b.exercises[0].name, 'Bankdrücken');
      expect(b.exercises[0].maxWeight, 100.0);
      expect(b.exercises[1].name, 'Dips');
    });

    test('fehlende Übungsliste ergibt leere Liste, nicht null', () {
      final b = TrainingCategory.fromJson({'id': '4', 'name': 'Pull'});
      expect(b.exercises, isEmpty);
    });
  });

  group('BusinessIdea', () {
    test('Roundtrip erhält createdAt', () {
      final i = BusinessIdea(
        id: '5',
        text: 'App bauen',
        createdAt: DateTime(2026, 3, 15, 12),
        isDone: true,
      );
      final b = BusinessIdea.fromJson(i.toJson());
      expect(b.text, 'App bauen');
      expect(b.isDone, isTrue);
      expect(b.createdAt, DateTime(2026, 3, 15, 12));
    });

    test('unlesbares createdAt fällt auf jetzt zurück statt zu werfen', () {
      final b = BusinessIdea.fromJson({
        'id': '5',
        'text': 'x',
        'createdAt': 'quatsch',
      });
      expect(b.createdAt, isA<DateTime>());
    });
  });

  group('NoteCategory', () {
    test('Roundtrip erhält Inhalt und Zeitstempel', () {
      final n = NoteCategory(
        id: '6',
        name: 'Ideen',
        content: 'Text',
        lastModified: DateTime(2026, 3, 15, 8),
      );
      final b = NoteCategory.fromJson(n.toJson());
      expect(b.name, 'Ideen');
      expect(b.content, 'Text');
      expect(b.lastModified, DateTime(2026, 3, 15, 8));
    });

    test('fehlender Inhalt wird zu leerem String', () {
      final b = NoteCategory.fromJson({'id': '6', 'name': 'x'});
      expect(b.content, '');
    });
  });

  group('DreamEntry', () {
    test('Roundtrip erhält Inhalt und Datum', () {
      final d = DreamEntry(
        date: '2026-03-15',
        content: 'Traum',
        lastModified: DateTime(2026, 3, 15, 7),
      );
      final b = DreamEntry.fromJson(d.toJson());
      expect(b.date, '2026-03-15');
      expect(b.content, 'Traum');
      expect(b.lastModified, DateTime(2026, 3, 15, 7));
    });

    test('fehlender Inhalt wird zu leerem String', () {
      final b = DreamEntry.fromJson({'date': '2026-03-15'});
      expect(b.content, '');
    });
  });

  group('Sonderzeichen', () {
    test('Umlaute und Emojis überstehen den Roundtrip', () {
      final t = TodoItem(
        id: '1',
        text: 'Grüße & Übung 🏋️',
        date: '2026-03-15',
      );
      expect(TodoItem.fromJson(t.toJson()).text, 'Grüße & Übung 🏋️');
    });
  });
}
