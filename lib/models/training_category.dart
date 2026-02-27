import 'exercise.dart';

class TrainingCategory {
  final String id;
  String name;
  List<Exercise> exercises;

  TrainingCategory({
    required this.id,
    required this.name,
    List<Exercise>? exercises,
  }) : exercises = exercises ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'exercises': exercises.map((e) => e.toJson()).toList(),
      };

  factory TrainingCategory.fromJson(Map<String, dynamic> json) =>
      TrainingCategory(
        id: json['id'] as String,
        name: json['name'] as String,
        exercises: (json['exercises'] as List<dynamic>?)
                ?.map((e) => Exercise.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
      );
}
