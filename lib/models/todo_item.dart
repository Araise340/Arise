import '../utils/date_utils.dart' as du;

class TodoItem {
  final String id;
  String text;
  String date; // "yyyy-MM-dd"
  bool isDone;

  TodoItem({
    required this.id,
    required this.text,
    required this.date,
    this.isDone = false,
  });

  static String dateKey(DateTime dt) => du.dateKey(dt);

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'date': date,
    'isDone': isDone,
  };

  factory TodoItem.fromJson(Map<String, dynamic> json) => TodoItem(
    id: json['id'] as String,
    text: json['text'] as String,
    date: json['date'] as String,
    isDone: json['isDone'] as bool? ?? false,
  );
}
