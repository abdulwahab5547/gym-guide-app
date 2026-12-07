import 'package:flutter/material.dart';

import '../data/exercise_repository.dart';
import '../models/exercise.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/exercise_card.dart';

/// Search by name and filter by muscle group, equipment and difficulty.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.autofocus = false, this.initialGroup});

  final bool autofocus;
  final MuscleGroup? initialGroup;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  final _groups = <MuscleGroup>{};
  final _equipment = <String>{};
  final _difficulties = <Difficulty>{};

  @override
  void initState() {
    super.initState();
    if (widget.initialGroup != null) _groups.add(widget.initialGroup!);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _hasFilters =>
      _controller.text.isNotEmpty ||
      _groups.isNotEmpty ||
      _equipment.isNotEmpty ||
      _difficulties.isNotEmpty;

  void _clear() {
    setState(() {
      _controller.clear();
      _groups.clear();
      _equipment.clear();
      _difficulties.clear();
    });
  }

  void _toggle<T>(Set<T> set, T value) {
    setState(() => set.contains(value) ? set.remove(value) : set.add(value));
  }

  @override
  Widget build(BuildContext context) {
    final repo = ExerciseRepository.instance;
    final results = repo.search(
      query: _controller.text,
      groups: _groups,
      equipment: _equipment,
      difficulties: _difficulties,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search & Filter'),
        actions: [
          if (_hasFilters)
            TextButton(onPressed: _clear, child: const Text('Clear all')),
        ],
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: TextField(
                  controller: _controller,
                  autofocus: widget.autofocus,
                  textInputAction: TextInputAction.search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Exercise name or muscle',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _controller.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () =>
                                setState(() => _controller.clear()),
                          ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: _FilterRow(
                title: 'Muscle group',
                children: [
                  for (final g in MuscleGroup.values)
                    _filterChip(g.label, _groups.contains(g),
                        () => _toggle(_groups, g)),
                ],
              ),
            ),
            SliverToBoxAdapter(
              child: _FilterRow(
                title: 'Equipment',
                children: [
                  for (final e in repo.equipmentOptions)
                    _filterChip(e, _equipment.contains(e),
                        () => _toggle(_equipment, e)),
                ],
              ),
            ),
            SliverToBoxAdapter(
              child: _FilterRow(
                title: 'Difficulty',
                children: [
                  for (final d in Difficulty.values)
                    _filterChip(d.label, _difficulties.contains(d),
                        () => _toggle(_difficulties, d)),
                ],
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
              sliver: SliverToBoxAdapter(
                child: Text(
                  '${results.length} ${results.length == 1 ? 'exercise' : 'exercises'} found',
                  style: const TextStyle(color: AppColors.textMuted),
                ),
              ),
            ),
            if (results.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                    message: 'No exercises match your search.\n'
                        'Try a different name or remove some filters.'),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                sliver: SliverList.separated(
                  itemCount: results.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => ExerciseCard(results[i]),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        labelStyle: TextStyle(
          color: selected ? Colors.black : Colors.white,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
        ),
        onSelected: (_) => onTap(),
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  const _FilterRow({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
          child: Text(title,
              style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 13,
                  fontWeight: FontWeight.w600)),
        ),
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: children,
          ),
        ),
      ],
    );
  }
}
