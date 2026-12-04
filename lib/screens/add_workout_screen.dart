import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/workout_model.dart';
import '../providers/app_provider.dart';
import '../widgets/gradient_button.dart';

class AddWorkoutScreen extends StatefulWidget {
  final WorkoutType type;
  const AddWorkoutScreen({super.key, required this.type});

  @override
  State<AddWorkoutScreen> createState() => _AddWorkoutScreenState();
}

class _AddWorkoutScreenState extends State<AddWorkoutScreen> {
  int _hours = 0;
  int _minutes = 45;
  final _caloriesCtrl = TextEditingController(text: '450');
  final _distanceCtrl = TextEditingController(text: '8.5');
  String _difficulty = 'Средне';
  bool _saving = false;

  @override
  void dispose() {
    _caloriesCtrl.dispose();
    _distanceCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final duration = _hours * 60 + _minutes;
    final calories = int.tryParse(_caloriesCtrl.text);
    final distance = double.tryParse(_distanceCtrl.text.replaceAll(',', '.'));
    await context.read<AppProvider>().addWorkout(
          type: widget.type,
          durationMinutes: duration,
          calories: calories,
          distanceKm: distance,
          difficulty: _difficulty,
        );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('+${widget.type.baseXp} XP за ${widget.type.name}!'),
          backgroundColor: AppColors.primary,
        ),
      );
      Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final xpPreview = widget.type.baseXp +
        (_difficulty == 'Сложно' ? 30 : _difficulty == 'Легко' ? -20 : 0);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.type.name),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(Icons.directions_run, size: 36, color: AppColors.primaryLight),
              ),
            ),
            const SizedBox(height: 28),
            const Text('Длительность', style: _labelStyle),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _numberBox(
                    value: _hours.toString().padLeft(2, '0'),
                    label: 'ч',
                    onMinus: () => setState(() => _hours = (_hours - 1).clamp(0, 9)),
                    onPlus: () => setState(() => _hours = (_hours + 1).clamp(0, 9)),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text(':', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                ),
                Expanded(
                  child: _numberBox(
                    value: _minutes.toString().padLeft(2, '0'),
                    label: 'мин',
                    onMinus: () => setState(() => _minutes = (_minutes - 5).clamp(0, 59)),
                    onPlus: () => setState(() => _minutes = (_minutes + 5).clamp(0, 59)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text('Калории (опц.)', style: _labelStyle),
            const SizedBox(height: 8),
            TextField(
              controller: _caloriesCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.local_fire_department, color: AppColors.streak),
                suffixText: 'ккал',
              ),
            ),
            const SizedBox(height: 20),
            const Text('Дистанция (опц.)', style: _labelStyle),
            const SizedBox(height: 8),
            TextField(
              controller: _distanceCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.place_outlined, color: AppColors.primaryLight),
                suffixText: 'км',
              ),
            ),
            const SizedBox(height: 24),
            const Text('Уровень сложности', style: _labelStyle),
            const SizedBox(height: 10),
            Row(
              children: ['Легко', 'Средне', 'Сложно'].map((d) {
                final selected = d == _difficulty;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Center(child: Text(d)),
                      selected: selected,
                      onSelected: (_) => setState(() => _difficulty = d),
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.surfaceLight,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : AppColors.textSecondary,
                      ),
                      side: BorderSide(
                        color: selected ? AppColors.primary : AppColors.border,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 36),
            GradientButton(
              text: 'Сохранить тренировку',
              onPressed: _save,
              isLoading: _saving,
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                '★ +$xpPreview XP',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.xp,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const _labelStyle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );

  Widget _numberBox({
    required String value,
    required String label,
    required VoidCallback onMinus,
    required VoidCallback onPlus,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: onMinus,
                icon: const Icon(Icons.remove_circle_outline, size: 22),
                color: AppColors.textMuted,
              ),
              Text(
                value,
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              IconButton(
                onPressed: onPlus,
                icon: const Icon(Icons.add_circle_outline, size: 22),
                color: AppColors.primaryLight,
              ),
            ],
          ),
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
        ],
      ),
    );
  }
}
