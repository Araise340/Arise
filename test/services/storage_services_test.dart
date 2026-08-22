import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:arise/models/business_idea.dart';
import 'package:arise/models/calendar_event.dart';
import 'package:arise/models/dream_entry.dart';
import 'package:arise/models/exercise.dart';
import 'package:arise/models/habit.dart';
import 'package:arise/models/note_category.dart';
import 'package:arise/models/todo_item.dart';
import 'package:arise/models/training_category.dart';
import 'package:arise/services/business_storage_service.dart';
import 'package:arise/services/calendar_storage_service.dart';
import 'package:arise/services/dream_storage_service.dart';
import 'package:arise/services/habit_storage_service.dart';
import 'package:arise/services/notes_storage_service.dart';
import 'package:arise/services/storage_service.dart';
import 'package:arise/services/todo_storage_service.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('Leerer Speicher liefert leere Sammlung statt null', () {
    test('HabitStorageService', () async {
      expect(await HabitStorageService().loadHabits(), isEmpty);
    });
    test('TodoStorageService', () async {
      expect(await TodoStorageService().loadTodos(), isEmpty);
    });
    test('BusinessStorageService', () async {
      expect(await BusinessStorageService().loadIdeas(), isEmpty);
    });
    test('CalendarStorageService', () async {
      expect(await CalendarStorageService().loadEvents(), isEmpty);
    });
    test('NotesStorageService', () async {
      expect(await NotesStorageService().loadNoteCategories(), isEmpty);
    });
    test('StorageService', () async {
      expect(await StorageService().loadCategories(), isEmpty);
    });
    test('DreamStorageService', () async {
      expect(await DreamStorageService().loadEntries(), isEmpty);
    });
  });

  group('Speichern und Laden', () {
    test('Habits überstehen den Roundtrip', () async {
      final s = HabitStorageService();
      await s.saveHabits([
        Habit(id: '1', name: 'Laufen', streak: 4, lastDoneDate: '2026-03-15'),
        Habit(id: '2', name: 'Lesen'),
      ]);
      final back = await s.loadHabits();
      expect(back, hasLength(2));
      expect(back[0].name, 'Laufen');
      expect(back[0].streak, 4);
      expect(back[1].name, 'Lesen');
    });

    test('Todos überstehen den Roundtrip', () async {
      final s = TodoStorageService();
      await s.saveTodos([
        TodoItem(id: '1', text: 'Einkaufen', date: '2026-03-15', isDone: true),
      ]);
      final back = await s.loadTodos();
      expect(back.single.text, 'Einkaufen');
      expect(back.single.isDone, isTrue);
    });

    test('Trainingskategorien behalten ihre Übungen', () async {
      final s = StorageService();
      await s.saveCategories([
        TrainingCategory(
          id: '1',
          name: 'Push',
          exercises: [Exercise(id: 'a', name: 'Bankdrücken', maxWeight: 90.5)],
        ),
      ]);
      final back = await s.loadCategories();
      expect(back.single.exercises.single.maxWeight, 90.5);
    });

    test('Traum-Einträge behalten ihre Schlüssel', () async {
      final s = DreamStorageService();
      await s.saveEntries({
        '2026-03-15': DreamEntry(date: '2026-03-15', content: 'Flug'),
      });
      final back = await s.loadEntries();
      expect(back.keys, contains('2026-03-15'));
      expect(back['2026-03-15']!.content, 'Flug');
    });

    test('Notizen überstehen den Roundtrip', () async {
      final s = NotesStorageService();
      await s.saveNoteCategories([
        NoteCategory(id: '1', name: 'Ideen', content: 'Inhalt'),
      ]);
      expect((await s.loadNoteCategories()).single.content, 'Inhalt');
    });

    test('Kalender-Events überstehen den Roundtrip', () async {
      final s = CalendarStorageService();
      await s.saveEvents([
        CalendarEvent(id: '1', text: 'Termin', date: '2026-05-01'),
      ]);
      expect((await s.loadEvents()).single.date, '2026-05-01');
    });

    test('Business-Ideen überstehen den Roundtrip', () async {
      final s = BusinessStorageService();
      await s.saveIdeas([BusinessIdea(id: '1', text: 'Idee', isDone: true)]);
      expect((await s.loadIdeas()).single.isDone, isTrue);
    });

    test('Speichern ersetzt den vorherigen Stand vollständig', () async {
      final s = HabitStorageService();
      await s.saveHabits([
        Habit(id: '1', name: 'A'),
        Habit(id: '2', name: 'B'),
      ]);
      await s.saveHabits([Habit(id: '3', name: 'C')]);
      final back = await s.loadHabits();
      expect(back, hasLength(1));
      expect(back.single.name, 'C');
    });

    test('leere Liste speichern ergibt leere Liste', () async {
      final s = HabitStorageService();
      await s.saveHabits([Habit(id: '1', name: 'A')]);
      await s.saveHabits([]);
      expect(await s.loadHabits(), isEmpty);
    });
  });

  group('Defekte Daten', () {
    test('werfen (und werden vom Screen abgefangen)', () async {
      SharedPreferences.setMockInitialValues({'habits': 'kein-json'});
      expect(HabitStorageService().loadHabits(), throwsA(anything));
    });

    test('die Dienste trennen ihre Schlüssel sauber', () async {
      await HabitStorageService().saveHabits([Habit(id: '1', name: 'A')]);
      expect(await TodoStorageService().loadTodos(), isEmpty);
      expect(await BusinessStorageService().loadIdeas(), isEmpty);
    });
  });
}
