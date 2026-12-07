import 'package:flutter/material.dart';

import '../data/exercise_repository.dart';
import '../models/exercise.dart';
import '../theme.dart';
import '../widgets/exercise_card.dart';
import '../widgets/muscle_group_card.dart';
import 'exercise_list_screen.dart';
import 'search_screen.dart';

/// Exercise Library: browse by muscle group, search, or scroll all exercises.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = ExerciseRepository.instance;
    final exercises = repo.all;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.fitness_center, color: AppColors.accent),
                        SizedBox(width: 10),
                        Text('GymGuide',
                            style: TextStyle(
                                fontSize: 26, fontWeight: FontWeight.w800)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Your exercise tutorial library',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 18),
                    _SearchBarButton(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const SearchScreen(autofocus: true),
                        ),
                      ),
                    ),
                    const SizedBox(height: 26),
                    const _SectionTitle('Browse by Muscle Group'),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              sliver: SliverGrid.count(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.55,
                children: [
                  for (final group in MuscleGroup.values)
                    MuscleGroupCard(
                      group: group,
                      count: repo.countFor(group),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ExerciseListScreen(group: group),
                        ),
                      ),
                    ),
                  _AllExercisesCard(
                    count: exercises.length,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SearchScreen(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    const Expanded(child: _SectionTitle('All Exercises')),
                    TextButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const SearchScreen(),
                        ),
                      ),
                      icon: const Icon(Icons.tune, size: 18),
                      label: const Text('Filter'),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              sliver: SliverList.separated(
                itemCount: exercises.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, i) => ExerciseCard(exercises[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700));
  }
}

class _SearchBarButton extends StatelessWidget {
  const _SearchBarButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          child: Row(
            children: [
              Icon(Icons.search, color: AppColors.textMuted),
              SizedBox(width: 12),
              Expanded(
                child: Text('Search exercises, e.g. "squat"',
                    style: TextStyle(color: AppColors.textMuted)),
              ),
              Icon(Icons.tune, color: AppColors.textMuted, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _AllExercisesCard extends StatelessWidget {
  const _AllExercisesCard({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.accent,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Icon(Icons.apps, color: Colors.black, size: 26),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('All Exercises',
                      style: TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w800)),
                  Text('$count tutorials',
                      style:
                          const TextStyle(color: Colors.black87, fontSize: 12)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
