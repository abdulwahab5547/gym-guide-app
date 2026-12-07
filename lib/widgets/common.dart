import 'package:flutter/material.dart';

import '../models/exercise.dart';
import '../theme.dart';

class DifficultyBadge extends StatelessWidget {
  const DifficultyBadge(this.difficulty, {super.key});

  final Difficulty difficulty;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: difficulty.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        difficulty.label,
        style: TextStyle(
          color: difficulty.color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Small rounded label used for muscles and equipment.
class InfoTag extends StatelessWidget {
  const InfoTag(this.label, {super.key, this.icon, this.color});

  final String label;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Colors.white;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: c),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(label, style: TextStyle(fontSize: 13, color: c)),
          ),
        ],
      ),
    );
  }
}

/// YouTube thumbnail with a coloured icon fallback (offline, missing video).
class ExerciseThumbnail extends StatelessWidget {
  const ExerciseThumbnail(this.exercise, {super.key, this.iconSize = 32});

  final Exercise exercise;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final group = exercise.muscleGroup;
    final fallback = Container(
      color: group.color.withValues(alpha: 0.18),
      alignment: Alignment.center,
      child: Icon(group.icon, color: group.color, size: iconSize),
    );
    if (exercise.videoId == null) return fallback;
    return Image.network(
      exercise.thumbnailUrl,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => fallback,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : fallback,
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off, size: 48, color: AppColors.textMuted),
            const SizedBox(height: 12),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textMuted)),
          ],
        ),
      ),
    );
  }
}
