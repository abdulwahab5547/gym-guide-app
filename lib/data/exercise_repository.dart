import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/exercise.dart';

/// Loads the exercise library and answers all queries in memory.
///
/// Data comes from the bundled `assets/data/exercises.json`. To move to a
/// backend (e.g. Firestore) later, only [load] needs to change – the JSON
/// shape stays the same.
class ExerciseRepository {
  ExerciseRepository._();
  static final ExerciseRepository instance = ExerciseRepository._();

  List<Exercise> _all = const [];
  Map<String, Exercise> _byId = const {};

  List<Exercise> get all => _all;

  Future<void> load() async {
    if (_all.isNotEmpty) return;
    final raw = await rootBundle.loadString('assets/data/exercises.json');
    final list = (jsonDecode(raw) as List<dynamic>)
        .map((e) => Exercise.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    _all = List.unmodifiable(list);
    _byId = {for (final e in list) e.id: e};
  }

  Exercise? byId(String id) => _byId[id];

  List<Exercise> byGroup(MuscleGroup group) =>
      _all.where((e) => e.muscleGroup == group).toList();

  int countFor(MuscleGroup group) =>
      _all.where((e) => e.muscleGroup == group).length;

  /// All equipment names used in the library, sorted.
  List<String> get equipmentOptions =>
      (_all.expand((e) => e.equipment).toSet().toList()..sort());

  /// Explicit related exercises first, topped up with others from the same
  /// muscle group so there is always something to explore.
  List<Exercise> related(Exercise exercise, {int max = 5}) {
    final result = <Exercise>[
      for (final id in exercise.relatedIds)
        if (_byId[id] != null) _byId[id]!,
    ];
    for (final e in byGroup(exercise.muscleGroup)) {
      if (result.length >= max) break;
      if (e.id != exercise.id && !result.contains(e)) result.add(e);
    }
    return result.take(max).toList();
  }

  List<Exercise> search({
    String query = '',
    Set<MuscleGroup> groups = const {},
    Set<String> equipment = const {},
    Set<Difficulty> difficulties = const {},
  }) {
    final q = query.trim().toLowerCase();
    return _all.where((e) {
      if (q.isNotEmpty &&
          !e.name.toLowerCase().contains(q) &&
          !e.targetMuscles.any((m) => m.toLowerCase().contains(q))) {
        return false;
      }
      if (groups.isNotEmpty && !groups.contains(e.muscleGroup)) return false;
      if (equipment.isNotEmpty && !e.equipment.any(equipment.contains)) {
        return false;
      }
      if (difficulties.isNotEmpty && !difficulties.contains(e.difficulty)) {
        return false;
      }
      return true;
    }).toList();
  }
}
