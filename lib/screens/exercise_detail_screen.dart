import 'package:flutter/material.dart';

import '../data/exercise_repository.dart';
import '../models/exercise.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/exercise_card.dart';
import '../widgets/tutorial_video.dart';

/// Full tutorial: video, info, step-by-step guide, tips, mistakes, safety,
/// and related exercises.
class ExerciseDetailScreen extends StatelessWidget {
  const ExerciseDetailScreen({super.key, required this.exercise});

  final Exercise exercise;

  static Future<void> open(BuildContext context, Exercise exercise) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ExerciseDetailScreen(exercise: exercise),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final related = ExerciseRepository.instance.related(exercise);
    final group = exercise.muscleGroup;

    return Scaffold(
      appBar: AppBar(title: Text(exercise.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          TutorialVideo(exercise: exercise),
          const SizedBox(height: 4),

          // ---- Exercise information ----
          Text(exercise.name,
              style:
                  const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Row(
            children: [
              DifficultyBadge(exercise.difficulty),
              const SizedBox(width: 8),
              Icon(group.icon, size: 16, color: group.color),
              const SizedBox(width: 4),
              Text(group.label,
                  style: TextStyle(
                      color: group.color, fontWeight: FontWeight.w600)),
            ],
          ),
          if (exercise.summary.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(exercise.summary,
                style: const TextStyle(
                    color: AppColors.textMuted, fontSize: 15, height: 1.4)),
          ],
          const SizedBox(height: 18),
          _InfoCard(exercise: exercise),

          // ---- Step-by-step guide ----
          _Section(
            icon: Icons.accessibility_new,
            title: 'Starting Position',
            child: _Paragraph(exercise.startingPosition),
          ),
          _Section(
            icon: Icons.format_list_numbered,
            title: 'Step-by-Step Movement',
            child: _NumberedList(exercise.steps),
          ),
          _Section(
            icon: Icons.air,
            title: 'Breathing',
            child: _Paragraph(exercise.breathing),
          ),
          _Section(
            icon: Icons.check_circle_outline,
            title: 'Form Tips',
            color: const Color(0xFF66BB6A),
            child: _BulletList(exercise.formTips,
                icon: Icons.check, color: const Color(0xFF66BB6A)),
          ),

          // ---- Mistakes & safety ----
          _Section(
            icon: Icons.cancel_outlined,
            title: 'Common Mistakes',
            color: const Color(0xFFEF5350),
            child: _BulletList(exercise.commonMistakes,
                icon: Icons.close, color: const Color(0xFFEF5350)),
          ),
          _Section(
            icon: Icons.health_and_safety_outlined,
            title: 'Safety Tips',
            color: const Color(0xFFFFA726),
            child: _BulletList(exercise.safetyTips,
                icon: Icons.warning_amber_rounded,
                color: const Color(0xFFFFA726)),
          ),

          // ---- Related exercises ----
          if (related.isNotEmpty) ...[
            const SizedBox(height: 28),
            const Text('Related Exercises',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            const Text('Explore another tutorial',
                style: TextStyle(color: AppColors.textMuted)),
            const SizedBox(height: 12),
            SizedBox(
              height: 190,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: related.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (_, i) => ExerciseTile(related[i]),
              ),
            ),
          ],
          const SizedBox(height: 24),
          const Text(
            'Disclaimer: this guide is for educational purposes. Consult a '
            'qualified trainer or doctor if you have an injury or medical '
            'condition.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.exercise});

  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _InfoGroup(
              label: 'Target Muscles',
              items: exercise.targetMuscles,
              icon: Icons.gps_fixed,
              color: AppColors.accent,
            ),
            if (exercise.secondaryMuscles.isNotEmpty)
              _InfoGroup(
                label: 'Secondary Muscles',
                items: exercise.secondaryMuscles,
                icon: Icons.blur_on,
              ),
            _InfoGroup(
              label: 'Equipment',
              items: exercise.equipment,
              icon: Icons.fitness_center,
              isLast: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoGroup extends StatelessWidget {
  const _InfoGroup({
    required this.label,
    required this.items,
    required this.icon,
    this.color,
    this.isLast = false,
  });

  final String label;
  final List<String> items;
  final IconData icon;
  final Color? color;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in items) InfoTag(item, icon: icon, color: color),
            ],
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.title,
    required this.child,
    this.color = AppColors.accent,
  });

  final IconData icon;
  final String title;
  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(width: 8),
              Text(title,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _Paragraph extends StatelessWidget {
  const _Paragraph(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: const TextStyle(fontSize: 15, height: 1.5));
  }
}

class _NumberedList extends StatelessWidget {
  const _NumberedList(this.items);

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < items.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.accent,
                    shape: BoxShape.circle,
                  ),
                  child: Text('${i + 1}',
                      style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w800,
                          fontSize: 13)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(items[i],
                        style: const TextStyle(fontSize: 15, height: 1.45)),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _BulletList extends StatelessWidget {
  const _BulletList(this.items, {required this.icon, required this.color});

  final List<String> items;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 18, color: color),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(item,
                        style: const TextStyle(fontSize: 15, height: 1.4)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
