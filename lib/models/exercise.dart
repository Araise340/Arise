class Exercise {
  final String id;
  String name;
  double? maxWeight;
  bool isDone;
  String? lastDoneDate;

  Exercise({
    required this.id,
    required this.name,
    this.maxWeight,
    this.isDone = false,
    this.lastDoneDate,
  });

  bool get isDoneToday {
    if (!isDone || lastDoneDate == null) return false;
    return lastDoneDate == _todayString();
  }

  static String _todayString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'maxWeight': maxWeight,
        'isDone': isDone,
        'lastDoneDate': lastDoneDate,
      };

  factory Exercise.fromJson(Map<String, dynamic> json) => Exercise(
        id: json['id'] as String,
        name: json['name'] as String,
        maxWeight: (json['maxWeight'] as num?)?.toDouble(),
        isDone: json['isDone'] as bool? ?? false,
        lastDoneDate: json['lastDoneDate'] as String?,
      );
}
