class CalendarEvent {
  final String id;
  String text;
  String date; // "yyyy-MM-dd"

  CalendarEvent({
    required this.id,
    required this.text,
    required this.date,
  });

  static String dateKey(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'date': date,
      };

  factory CalendarEvent.fromJson(Map<String, dynamic> json) => CalendarEvent(
        id: json['id'] as String,
        text: json['text'] as String,
        date: json['date'] as String,
      );
}
