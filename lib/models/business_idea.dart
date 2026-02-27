class BusinessIdea {
  final String id;
  String text;
  DateTime createdAt;
  bool isDone;

  BusinessIdea({
    required this.id,
    required this.text,
    DateTime? createdAt,
    this.isDone = false,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'createdAt': createdAt.toIso8601String(),
        'isDone': isDone,
      };

  factory BusinessIdea.fromJson(Map<String, dynamic> json) => BusinessIdea(
        id: json['id'] as String,
        text: json['text'] as String,
        createdAt:
            DateTime.tryParse(json['createdAt'] as String? ?? '') ??
                DateTime.now(),
        isDone: json['isDone'] as bool? ?? false,
      );
}
