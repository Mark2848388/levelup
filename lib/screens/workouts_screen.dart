import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/workout_model.dart';
import 'add_workout_screen.dart';

class WorkoutsScreen extends StatefulWidget {
  const WorkoutsScreen({super.key});

  @override
  State<WorkoutsScreen> createState() => _WorkoutsScreenState();
}

class _WorkoutsScreenState extends State<WorkoutsScreen> {
  String _filter = 'Все';

  final filters = ['Все', 'Силовые', 'Бег', 'Плавание'];

  IconData _iconFromName(String name) {
    const map = {
      'fitness_center': Icons.fitness_center,
      'directions_run': Icons.directions_run,
      'pool': Icons.pool,
      'terrain': Icons.terrain,
      'directions_bike': Icons.directions_bike,
      'self_improvement': Icons.self_improvement,
      'sports_basketball': Icons.sports_basketball,
      'sports_soccer': Icons.sports_soccer,
      'sports_mma': Icons.sports_mma,
      'whatshot': Icons.whatshot,
      'accessibility_new': Icons.accessibility_new,
      'rowing': Icons.rowing,
      'sports_tennis': Icons.sports_tennis,
      'sports_gymnastics': Icons.sports_gymnastics,
      'directions_walk': Icons.directions_walk,
    };
    return map[name] ?? Icons.fitness_center;
  }

  @override
  Widget build(BuildContext context) {
    final types = WorkoutCatalog.types;
    final filtered = _filter == 'Все'
        ? types
        : types.where((t) {
            if (_filter == 'Силовые') return t.category == 'Силовые';
            if (_filter == 'Бег') return t.id == 'running';
            if (_filter == 'Плавание') return t.id == 'swimming';
            return true;
          }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Тренировки'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final f = filters[i];
                final selected = f == _filter;
                return ChoiceChip(
                  label: Text(f),
                  selected: selected,
                  onSelected: (_) => setState(() => _filter = f),
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.surfaceLight,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                  side: BorderSide(
                    color: selected ? AppColors.primary : AppColors.border,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.15,
              ),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final t = filtered[index];
                return Material(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => AddWorkoutScreen(type: t),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _iconFromName(t.icon),
                            size: 32,
                            color: AppColors.primaryLight,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            t.name,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '+${t.baseXp} XP',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.xp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
