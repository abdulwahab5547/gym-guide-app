import 'package:flutter/material.dart';

/// Muscle groups the library is organised by.
enum MuscleGroup {
  chest('Chest', Icons.shield_outlined, Color(0xFFEF5350)),
  back('Back', Icons.accessibility_new, Color(0xFF42A5F5)),
  shoulders('Shoulders', Icons.expand_less, Color(0xFFAB47BC)),
  biceps('Biceps', Icons.fitness_center, Color(0xFFFFA726)),
  triceps('Triceps', Icons.sports_gymnastics, Color(0xFF26A69A)),
  legs('Legs', Icons.directions_run, Color(0xFF66BB6A)),
  abs('Abs', Icons.grid_view_rounded, Color(0xFFFFCA28));

  const MuscleGroup(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;

  static MuscleGroup fromName(String name) =>
      MuscleGroup.values.firstWhere((g) => g.name == name);
}

enum Difficulty {
  beginner('Beginner', Color(0xFF66BB6A)),
  intermediate('Intermediate', Color(0xFFFFA726)),
  advanced('Advanced', Color(0xFFEF5350));

  const Difficulty(this.label, this.color);

  final String label;
  final Color color;

  static Difficulty fromLabel(String label) =>
      Difficulty.values.firstWhere((d) => d.label == label);
}

class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.muscleGroup,
    required this.summary,
    required this.targetMuscles,
    required this.secondaryMuscles,
    required this.equipment,
    required this.difficulty,
    required this.videoId,
    required this.startingPosition,
    required this.steps,
    required this.breathing,
    required this.formTips,
    required this.commonMistakes,
    required this.safetyTips,
    required this.relatedIds,
  });

  final String id;
  final String name;
  final MuscleGroup muscleGroup;
  final String summary;
  final List<String> targetMuscles;
  final List<String> secondaryMuscles;
  final List<String> equipment;
  final Difficulty difficulty;
  final String? videoId;
  final String startingPosition;
  final List<String> steps;
  final String breathing;
  final List<String> formTips;
  final List<String> commonMistakes;
  final List<String> safetyTips;
  final List<String> relatedIds;

  factory Exercise.fromJson(Map<String, dynamic> json) {
    List<String> list(String key) =>
        (json[key] as List<dynamic>? ?? const []).cast<String>();
    final video = json['videoId'] as String?;
    return Exercise(
      id: json['id'] as String,
      name: json['name'] as String,
      muscleGroup: MuscleGroup.fromName(json['muscleGroup'] as String),
      summary: json['summary'] as String? ?? '',
      targetMuscles: list('targetMuscles'),
      secondaryMuscles: list('secondaryMuscles'),
      equipment: list('equipment'),
      difficulty: Difficulty.fromLabel(json['difficulty'] as String),
      videoId: (video == null || video.isEmpty) ? null : video,
      startingPosition: json['startingPosition'] as String? ?? '',
      steps: list('steps'),
      breathing: json['breathing'] as String? ?? '',
      formTips: list('formTips'),
      commonMistakes: list('commonMistakes'),
      safetyTips: list('safetyTips'),
      relatedIds: list('relatedIds'),
    );
  }

  String get thumbnailUrl => 'https://img.youtube.com/vi/$videoId/hqdefault.jpg';
}
