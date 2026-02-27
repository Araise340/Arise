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
    return lastDoneDate == _todayString();
  }

  static String _todayString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  static String _yesterdayString() {
    final y = DateTime.now().subtract(const Duration(days: 1));
    return '${y.year}-${y.month.toString().padLeft(2, '0')}-${y.day.toString().padLeft(2, '0')}';
  }

  void markDone() {
    final today = _todayString();
    final yesterday = _yesterdayString();
    if (lastDoneDate == yesterday) {
      streak += 1;
    } else if (lastDoneDate != today) {
      streak = 1;
    }
    isDone = true;
    lastDoneDate = today;
  }

  void unmarkDone() {
    isDone = false;
    if (streak > 0) streak -= 1;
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
