class DreamEntry {
  final String date; // "yyyy-MM-dd"
  String content;
  DateTime lastModified;

  DreamEntry({
    required this.date,
    this.content = '',
    DateTime? lastModified,
  }) : lastModified = lastModified ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'date': date,
        'content': content,
        'lastModified': lastModified.toIso8601String(),
      };

  factory DreamEntry.fromJson(Map<String, dynamic> json) => DreamEntry(
        date: json['date'] as String,
        content: json['content'] as String? ?? '',
        lastModified:
            DateTime.tryParse(json['lastModified'] as String? ?? '') ??
                DateTime.now(),
      );
}
