import '../utils/date_utils.dart' as du;

class Habit {
  final String id;
  String name;
  bool isDone;
  String? lastDoneDate;
  int streak;

  Habit({
    required this.id,
    required this.name,
    this.isDone = false,
    this.lastDoneDate,
    this.streak = 0,
  });

  bool get isDoneToday {
    if (!isDone || lastDoneDate == null) return false;
    return lastDoneDate == du.todayKey();
  }

  void markDone() {
    final today = du.todayKey();
    final yesterday = du.yesterdayKey();
    if (lastDoneDate == yesterday) {
      streak += 1;
    } else if (lastDoneDate != today) {
      streak = 1;
    }
    isDone = true;
    lastDoneDate = today;
  }

  /// Nimmt die heutige Erledigung zurück.
  ///
  /// `lastDoneDate` wird dabei bewusst zurückgesetzt: bliebe es auf "heute"
  /// stehen, würde ein erneutes [markDone] in keinen der beiden Zweige laufen
  /// und der Streak bliebe fälschlich auf dem reduzierten Wert stehen.
  void unmarkDone() {
    isDone = false;
    if (streak > 0) streak -= 1;
    lastDoneDate = streak > 0 ? du.yesterdayKey() : null;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'isDone': isDone,
    'lastDoneDate': lastDoneDate,
    'streak': streak,
  };

  factory Habit.fromJson(Map<String, dynamic> json) => Habit(
    id: json['id'] as String,
    name: json['name'] as String,
    isDone: json['isDone'] as bool? ?? false,
    lastDoneDate: json['lastDoneDate'] as String?,
    streak: json['streak'] as int? ?? 0,
  );
}
