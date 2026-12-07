import 'package:flutter_test/flutter_test.dart';
import 'package:gymguide/data/exercise_repository.dart';
import 'package:gymguide/models/exercise.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() => ExerciseRepository.instance.load());

  test('library loads every muscle group', () {
    final repo = ExerciseRepository.instance;
    expect(repo.all.length, 35);
    for (final g in MuscleGroup.values) {
      expect(repo.countFor(g), greaterThan(0), reason: g.label);
    }
  });

  test('every exercise has full tutorial content and valid related links', () {
    final repo = ExerciseRepository.instance;
    for (final e in repo.all) {
      expect(e.videoId, isNotNull, reason: e.id);
      expect(e.steps, isNotEmpty, reason: e.id);
      expect(e.formTips, isNotEmpty, reason: e.id);
      expect(e.commonMistakes, isNotEmpty, reason: e.id);
      expect(e.safetyTips, isNotEmpty, reason: e.id);
      for (final id in e.relatedIds) {
        expect(repo.byId(id), isNotNull, reason: '${e.id} -> $id');
      }
      expect(repo.related(e), isNotEmpty);
    }
  });

  test('search and filters', () {
    final repo = ExerciseRepository.instance;
    expect(repo.search(query: 'squat').map((e) => e.id), contains('barbell-squat'));
    expect(repo.search(groups: {MuscleGroup.chest}).length, 5);
    final cable = repo.search(equipment: {'Cable'});
    expect(cable.every((e) => e.equipment.contains('Cable')), isTrue);
    final beginnerLegs = repo.search(
        groups: {MuscleGroup.legs}, difficulties: {Difficulty.beginner});
    expect(beginnerLegs.every((e) =>
        e.muscleGroup == MuscleGroup.legs &&
        e.difficulty == Difficulty.beginner), isTrue);
  });
}
