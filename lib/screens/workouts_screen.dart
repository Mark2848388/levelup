import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/workout_model.dart';
import '../models/sport_type.dart';
import '../services/workout_service.dart';

class WorkoutsScreen extends StatefulWidget {
  final String userId;
  const WorkoutsScreen({super.key, required this.userId});
  @override
  State<WorkoutsScreen> createState() => _WorkoutsScreenState();
}

class _WorkoutsScreenState extends State<WorkoutsScreen> {
  final _service = WorkoutService();
  int _weekCalories = 0;

  @override
  void initState() {
    super.initState();
    _loadWeekCalories();
  }

  Future<void> _loadWeekCalories() async {
    final now = DateTime.now();
    final from = now.subtract(Duration(days: now.weekday - 1));
    final start = DateTime(from.year, from.month, from.day);
    final cals = await _service.caloriesInRange(widget.userId, start, now);
    if (mounted) setState(() => _weekCalories = cals);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Тренировки'),
        actions: [
          IconButton(
            onPressed: () => _showLog(context),
            icon: const Icon(Icons.add, color: Colors.white),
          ),
        ],
      ),
      body: Column(
        children: [
          // Weekly calories banner
          Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A22),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFFF6B6B).withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Text('🔥', style: TextStyle(fontSize: 22)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Калории за неделю: $_weekCalories ккал',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<WorkoutModel>>(
              stream: _service.workoutsStream(widget.userId),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Ошибка: ${snapshot.error}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final items = snapshot.data ?? [];
                if (items.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('🏋️', style: TextStyle(fontSize: 52)),
                        const SizedBox(height: 12),
                        const Text(
                          'Тренировок пока нет',
                          style: TextStyle(color: Colors.white, fontSize: 18),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Выбери вид спорта и запиши тренировку',
                          style: TextStyle(color: Colors.white54),
                        ),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          onPressed: () => _showLog(context),
                          icon: const Icon(Icons.add),
                          label: const Text('Записать тренировку'),
                        ),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final w = items[i];
                    final date =
                        DateFormat('d MMM yyyy · HH:mm').format(w.date.toLocal());
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1A22),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(w.sportType.emoji,
                                  style: const TextStyle(fontSize: 20)),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  w.title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 17,
                                  ),
                                ),
                              ),
                              Text(
                                '+${w.xpEarned} XP',
                                style: const TextStyle(
                                  color: Color(0xFF00CEC9),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '$date · ${w.durationMinutes} мин · ${w.sportType.title}',
                            style: const TextStyle(
                                color: Colors.white54, fontSize: 12),
                          ),
                          if (w.caloriesBurned > 0) ...[
                            const SizedBox(height: 4),
                            Text(
                              '🔥 ~${w.caloriesBurned} ккал',
                              style: const TextStyle(
                                  color: Color(0xFFFF6B6B), fontSize: 12),
                            ),
                          ],
                          if (w.exercises.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            ...w.exercises.map(
                              (e) => Padding(
                                padding: const EdgeInsets.only(bottom: 9),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      e.name,
                                      style: const TextStyle(
                                        color: Color(0xFFB9A6FF),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    ...e.sets.asMap().entries.map((entry) {
                                      final n = entry.key + 1;
                                      final s = entry.value;
                                      return Padding(
                                        padding: const EdgeInsets.only(
                                            left: 4, bottom: 2),
                                        child: Text(
                                          'Подход $n  ·  ${s.weight.toStringAsFixed(s.weight.truncateToDouble() == s.weight ? 0 : 1)} кг × ${s.reps}${s.rpe == null ? '' : ' · RPE ${s.rpe}'}',
                                          style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 12),
                                        ),
                                      );
                                    }),
                                  ],
                                ),
                              ),
                            ),
                          ],
                          if (w.notes != null && w.notes!.isNotEmpty)
                            Text(
                              'Заметка: ${w.notes}',
                              style: const TextStyle(
                                  color: Colors.white38, fontSize: 12),
                            ),
                          if (w.exercises.isNotEmpty) ...[
                            const Divider(color: Colors.white10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Объём: ${w.totalVolume.toStringAsFixed(0)} кг',
                                  style: const TextStyle(
                                      color: Colors.white54, fontSize: 12),
                                ),
                                Text(
                                  '${w.exercises.length} упражн.',
                                  style: const TextStyle(
                                      color: Colors.white54, fontSize: 12),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showLog(context),
        backgroundColor: const Color(0xFF6C5CE7),
        icon: const Icon(Icons.add),
        label: const Text('Тренировка'),
      ),
    );
  }

  void _showLog(BuildContext context) {
    final title = TextEditingController();
    final duration = TextEditingController(text: '45');
    final note = TextEditingController();
    final drafts = <_ExerciseDraft>[_ExerciseDraft()];
    var sport = SportType.strength;
    var showExercises = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF15151D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModal) {
            // Auto title from sport if empty
            if (title.text.isEmpty) {
              title.text = sport.title;
            }
            // Cardio sports often don't need sets
            showExercises = sport == SportType.strength ||
                sport == SportType.crossfit ||
                sport == SportType.boxing;

            return Padding(
              padding: EdgeInsets.only(
                left: 18,
                right: 18,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SizedBox(
                height: MediaQuery.of(ctx).size.height * 0.85,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Новая тренировка',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close, color: Colors.white54),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text('Вид спорта',
                        style: TextStyle(color: Colors.white70, fontSize: 13)),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 42,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: SportType.values.map((s) {
                          final selected = sport == s;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text('${s.emoji} ${s.title}'),
                              selected: selected,
                              onSelected: (_) {
                                setModal(() {
                                  sport = s;
                                  title.text = s.title;
                                });
                              },
                              selectedColor: const Color(0xFF6C5CE7),
                              labelStyle: TextStyle(
                                color:
                                    selected ? Colors.white : Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: title,
                      style: const TextStyle(color: Colors.white),
                      decoration: _dec('Название'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: duration,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white),
                      decoration: _dec('Длительность, минут'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: note,
                      style: const TextStyle(color: Colors.white),
                      decoration: _dec('Заметки (необязательно)'),
                    ),
                    if (showExercises) ...[
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Упражнения и подходы',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () =>
                                setModal(() => drafts.add(_ExerciseDraft())),
                            icon: const Icon(Icons.add),
                            label: const Text('Упражнение'),
                          ),
                        ],
                      ),
                      Expanded(
                        child: ListView.builder(
                          itemCount: drafts.length,
                          itemBuilder: (ctx, index) {
                            final d = drafts[index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFF20202B),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: d.name,
                                          style: const TextStyle(
                                              color: Colors.white),
                                          decoration:
                                              _dec('Название упражнения'),
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () => setModal(
                                            () => drafts.removeAt(index)),
                                        icon: const Icon(
                                            Icons.delete_outline,
                                            color: Colors.redAccent),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: d.muscle,
                                    style:
                                        const TextStyle(color: Colors.white),
                                    decoration: _dec(
                                        'Группа мышц (грудь, спина...)'),
                                  ),
                                  const SizedBox(height: 8),
                                  ...d.sets.asMap().entries.map((entry) {
                                    final si = entry.key;
                                    final s = entry.value;
                                    return Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 7),
                                      child: Row(
                                        children: [
                                          SizedBox(
                                            width: 28,
                                            child: Text(
                                              '#${si + 1}',
                                              style: const TextStyle(
                                                  color: Colors.white54),
                                            ),
                                          ),
                                          Expanded(
                                            child: TextField(
                                              controller: s.weight,
                                              keyboardType:
                                                  const TextInputType
                                                      .numberWithOptions(
                                                      decimal: true),
                                              style: const TextStyle(
                                                  color: Colors.white),
                                              decoration: _dec('Вес, кг'),
                                            ),
                                          ),
                                          const SizedBox(width: 7),
                                          Expanded(
                                            child: TextField(
                                              controller: s.reps,
                                              keyboardType:
                                                  TextInputType.number,
                                              style: const TextStyle(
                                                  color: Colors.white),
                                              decoration: _dec('Повторы'),
                                            ),
                                          ),
                                          const SizedBox(width: 7),
                                          SizedBox(
                                            width: 58,
                                            child: TextField(
                                              controller: s.rpe,
                                              keyboardType:
                                                  TextInputType.number,
                                              style: const TextStyle(
                                                  color: Colors.white),
                                              decoration: _dec('RPE'),
                                            ),
                                          ),
                                          IconButton(
                                            onPressed: () => setModal(
                                                () => d.sets.removeAt(si)),
                                            icon: const Icon(
                                              Icons.remove_circle_outline,
                                              color: Colors.white38,
                                              size: 20,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                  TextButton.icon(
                                    onPressed: () =>
                                        setModal(() => d.sets.add(_SetDraft())),
                                    icon: const Icon(Icons.add, size: 17),
                                    label: const Text('Добавить подход'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ] else
                      const Spacer(),
                    const SizedBox(height: 10),
                    Builder(builder: (context) {
                      final mins = int.tryParse(duration.text) ?? 45;
                      final est = estimateCalories(
                          sport: sport, durationMinutes: mins);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          '≈ $est ккал · MET ${sport.met}',
                          style: const TextStyle(color: Colors.white38),
                        ),
                      );
                    }),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () async {
                          final exercises = <WorkoutExercise>[];
                          if (showExercises) {
                            for (final d in drafts) {
                              if (d.name.text.trim().isEmpty) continue;
                              final sets = d.sets
                                  .map((s) => ExerciseSet(
                                        weight: double.tryParse(s.weight.text
                                                .replaceAll(',', '.')) ??
                                            0,
                                        reps: int.tryParse(s.reps.text) ?? 0,
                                        rpe: int.tryParse(s.rpe.text),
                                      ))
                                  .where((s) => s.reps > 0)
                                  .toList();
                              if (sets.isNotEmpty) {
                                exercises.add(WorkoutExercise(
                                  name: d.name.text.trim(),
                                  muscleGroup: d.muscle.text.trim().isEmpty
                                      ? 'full'
                                      : d.muscle.text.trim(),
                                  sets: sets,
                                ));
                              }
                            }
                          } else {
                            // Cardio placeholder exercise so volume/sets logic works
                            exercises.add(WorkoutExercise(
                              name: sport.title,
                              muscleGroup: 'cardio',
                              sets: [
                                ExerciseSet(
                                  weight: 0,
                                  reps: int.tryParse(duration.text) ?? 45,
                                ),
                              ],
                            ));
                          }

                          if (exercises.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'Добавь хотя бы одно упражнение и подход'),
                              ),
                            );
                            return;
                          }

                          final w = WorkoutModel.create(
                            userId: widget.userId,
                            title: title.text.trim().isEmpty
                                ? sport.title
                                : title.text.trim(),
                            durationMinutes:
                                int.tryParse(duration.text) ?? 45,
                            exercises: exercises,
                            sportType: sport,
                            notes: note.text.trim().isEmpty
                                ? null
                                : note.text.trim(),
                          );
                          await _service.saveWorkout(w);
                          await _loadWeekCalories();
                          if (ctx.mounted) Navigator.pop(ctx);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '+${w.xpEarned} XP · ~${w.caloriesBurned} ккал',
                                ),
                                backgroundColor: const Color(0xFF00CEC9),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        },
                        child: const Text('Сохранить'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  InputDecoration _dec(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
        filled: true,
        fillColor: const Color(0xFF0F0F13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      );
}

class _ExerciseDraft {
  final name = TextEditingController();
  final muscle = TextEditingController();
  final sets = <_SetDraft>[_SetDraft()];
}

class _SetDraft {
  final weight = TextEditingController();
  final reps = TextEditingController();
  final rpe = TextEditingController();
}
