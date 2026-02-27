class NoteCategory {
  final String id;
  String name;
  String content;
  DateTime lastModified;

  NoteCategory({
    required this.id,
    required this.name,
    this.content = '',
    DateTime? lastModified,
  }) : lastModified = lastModified ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'content': content,
        'lastModified': lastModified.toIso8601String(),
      };

  factory NoteCategory.fromJson(Map<String, dynamic> json) => NoteCategory(
        id: json['id'] as String,
        name: json['name'] as String,
        content: json['content'] as String? ?? '',
        lastModified: DateTime.tryParse(json['lastModified'] as String? ?? '') ??
            DateTime.now(),
      );
}
