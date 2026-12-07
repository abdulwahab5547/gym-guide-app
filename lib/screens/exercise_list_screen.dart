import 'package:flutter/material.dart';

import '../data/exercise_repository.dart';
import '../models/exercise.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/exercise_card.dart';
import 'search_screen.dart';

/// Exercises for a single muscle group, with a quick difficulty filter.
class ExerciseListScreen extends StatefulWidget {
  const ExerciseListScreen({super.key, required this.group});

  final MuscleGroup group;

  @override
  State<ExerciseListScreen> createState() => _ExerciseListScreenState();
}

class _ExerciseListScreenState extends State<ExerciseListScreen> {
  Difficulty? _difficulty;

  @override
  Widget build(BuildContext context) {
    final all = ExerciseRepository.instance.byGroup(widget.group);
    final exercises = _difficulty == null
        ? all
        : all.where((e) => e.difficulty == _difficulty).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.group.label} Exercises'),
        actions: [
          IconButton(
            tooltip: 'Search & filter',
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SearchScreen(initialGroup: widget.group),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              children: [
                _chip('All', _difficulty == null,
                    () => setState(() => _difficulty = null)),
                for (final d in Difficulty.values)
                  _chip(d.label, _difficulty == d,
                      () => setState(() => _difficulty = d)),
              ],
            ),
          ),
          Expanded(
            child: exercises.isEmpty
                ? const EmptyState(
                    message: 'No exercises at this level for this muscle group.')
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    itemCount: exercises.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => ExerciseCard(exercises[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        labelStyle: TextStyle(
          color: selected ? Colors.black : Colors.white,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
        ),
        selectedColor: AppColors.accent,
        onSelected: (_) => onTap(),
      ),
    );
  }
}
