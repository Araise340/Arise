import 'package:flutter/foundation.dart';

import '../models/business_idea.dart';
import '../models/calendar_event.dart';
import '../models/dream_entry.dart';
import '../models/habit.dart';
import '../models/note_category.dart';
import '../models/todo_item.dart';
import '../models/training_category.dart';
import '../services/business_storage_service.dart';
import '../services/calendar_storage_service.dart';
import '../services/dream_storage_service.dart';
import '../services/habit_storage_service.dart';
import '../services/notes_storage_service.dart';
import '../services/storage_service.dart';
import '../services/todo_storage_service.dart';

/// Die Datenbereiche der App. Jeder wird unabhängig geladen, damit ein
/// defekter Bereich die übrigen nicht mitreißt.
enum Domain { todos, training, notes, calendar, business, habits, dreams }

/// Zentraler Datenspeicher.
///
/// Vorher hat jeder Screen seine Daten in `initState` selbst aus den
/// SharedPreferences gelesen. Beim Seitenwechsel war dadurch jedes Mal kurz
/// ein leerer Scaffold mit Ladekreis zu sehen, bevor der Inhalt einsprang —
/// die Seite baute sich sichtbar neu auf.
///
/// Jetzt wird einmal beim Start alles geladen und im Speicher gehalten. Die
/// Screens lesen daraus und rendern ihren endgültigen Inhalt schon im ersten
/// Frame.
class AppData extends ChangeNotifier {
  AppData({
    TodoStorageService? todoStorage,
    StorageService? trainingStorage,
    NotesStorageService? notesStorage,
    CalendarStorageService? calendarStorage,
    BusinessStorageService? businessStorage,
    HabitStorageService? habitStorage,
    DreamStorageService? dreamStorage,
  }) : _todoStorage = todoStorage ?? TodoStorageService(),
       _trainingStorage = trainingStorage ?? StorageService(),
       _notesStorage = notesStorage ?? NotesStorageService(),
       _calendarStorage = calendarStorage ?? CalendarStorageService(),
       _businessStorage = businessStorage ?? BusinessStorageService(),
       _habitStorage = habitStorage ?? HabitStorageService(),
       _dreamStorage = dreamStorage ?? DreamStorageService();

  final TodoStorageService _todoStorage;
  final StorageService _trainingStorage;
  final NotesStorageService _notesStorage;
  final CalendarStorageService _calendarStorage;
  final BusinessStorageService _businessStorage;
  final HabitStorageService _habitStorage;
  final DreamStorageService _dreamStorage;

  List<TodoItem> todos = [];
  List<TrainingCategory> trainingCategories = [];
  List<NoteCategory> noteCategories = [];
  List<CalendarEvent> calendarEvents = [];
  List<BusinessIdea> businessIdeas = [];
  List<Habit> habits = [];
  Map<String, DreamEntry> dreams = {};

  final Set<Domain> _failed = {};

  /// True, solange ein Bereich nicht gelesen werden konnte. Der zugehörige
  /// Screen zeigt dann einen Hinweis und speichert nicht, damit der defekte
  /// Stand erhalten bleibt.
  bool hasError(Domain d) => _failed.contains(d);

  bool get hasAnyError => _failed.isNotEmpty;

  bool _loaded = false;
  bool get isLoaded => _loaded;

  /// Lädt alle Bereiche parallel. Wird einmal im Ladescreen aufgerufen.
  Future<void> loadAll() async {
    await Future.wait(Domain.values.map(_loadDomain));
    _loaded = true;
    notifyListeners();
  }

  /// Lädt einen einzelnen Bereich neu (für „Erneut versuchen").
  Future<void> reload(Domain d) async {
    await _loadDomain(d);
    notifyListeners();
  }

  Future<void> _loadDomain(Domain d) async {
    try {
      switch (d) {
        case Domain.todos:
          todos = await _todoStorage.loadTodos();
        case Domain.training:
          trainingCategories = await _trainingStorage.loadCategories();
        case Domain.notes:
          noteCategories = await _notesStorage.loadNoteCategories();
        case Domain.calendar:
          calendarEvents = await _calendarStorage.loadEvents();
        case Domain.business:
          businessIdeas = await _businessStorage.loadIdeas();
        case Domain.habits:
          habits = await _habitStorage.loadHabits();
        case Domain.dreams:
          dreams = await _dreamStorage.loadEntries();
      }
      _failed.remove(d);
    } catch (_) {
      // Defekte oder migrierte Daten dürfen die App nicht blockieren.
      _failed.add(d);
    }
  }

  /// Meldet eine Änderung in [d]: benachrichtigt die Oberfläche und schreibt
  /// den Bereich weg. Bei einem Lesefehler wird nicht geschrieben, damit der
  /// gespeicherte Stand nicht überschrieben wird.
  Future<void> save(Domain d) async {
    notifyListeners();
    if (_failed.contains(d)) return;
    switch (d) {
      case Domain.todos:
        await _todoStorage.saveTodos(todos);
      case Domain.training:
        await _trainingStorage.saveCategories(trainingCategories);
      case Domain.notes:
        await _notesStorage.saveNoteCategories(noteCategories);
      case Domain.calendar:
        await _calendarStorage.saveEvents(calendarEvents);
      case Domain.business:
        await _businessStorage.saveIdeas(businessIdeas);
      case Domain.habits:
        await _habitStorage.saveHabits(habits);
      case Domain.dreams:
        await _dreamStorage.saveEntries(dreams);
    }
  }
}
