/// Zentrale Datums-Helfer für die App.
///
/// Alle Screens und Modelle speichern Tages-Schlüssel im Format `yyyy-MM-dd`.
/// Diese Logik lag vorher sechsfach dupliziert im Code (in `Habit`, `Exercise`,
/// `TodoItem`, `CalendarEvent`, `CategoryScreen` und `DreamsScreen`) — hier gibt
/// es sie genau einmal.
library;

/// Formatiert [dt] als `yyyy-MM-dd` (lokale Zeit).
String dateKey(DateTime dt) =>
    '${dt.year.toString().padLeft(4, '0')}-'
    '${dt.month.toString().padLeft(2, '0')}-'
    '${dt.day.toString().padLeft(2, '0')}';

/// Liefert die aktuelle Zeit. Tests können das ersetzen, um Datums-Logik
/// deterministisch zu prüfen (siehe [withFixedClock]).
typedef Clock = DateTime Function();

DateTime _systemNow() => DateTime.now();

Clock _clock = _systemNow;

/// Die aktuell gültige Uhr. Produktionscode nutzt immer die Systemzeit.
DateTime now() => _clock();

/// Tages-Schlüssel für heute.
String todayKey() => dateKey(now());

/// Tages-Schlüssel für gestern.
String yesterdayKey() => dateKey(now().subtract(const Duration(days: 1)));

/// Prüft, ob [a] und [b] auf denselben Kalendertag fallen.
bool isSameDate(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Führt [body] mit einer festen Uhr aus und stellt danach die Systemzeit
/// wieder her. Nur für Tests gedacht.
T withFixedClock<T>(DateTime fixed, T Function() body) {
  final previous = _clock;
  _clock = () => fixed;
  try {
    return body();
  } finally {
    _clock = previous;
  }
}
