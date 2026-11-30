import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class ProgressRadarChart extends StatelessWidget {
  final Map<String, double> stats;
  final double maxValue;

  const ProgressRadarChart({
    super.key,
    required this.stats,
    this.maxValue = 100,
  });

  @override
  Widget build(BuildContext context) {
    final entries = stats.entries.toList();
    if (entries.isEmpty) {
      return const SizedBox(
        height: 220,
        child: Center(child: Text('Нет данных')),
      );
    }

    final values = entries.map((e) => e.value.clamp(0, maxValue)).toList();
    final labels = entries.map((e) => _label(e.key)).toList();

    return SizedBox(
      height: 260,
      child: RadarChart(
        RadarChartData(
          dataSets: [
            RadarDataSet(
              fillColor: const Color(0xFF6C5CE7).withOpacity(0.25),
              borderColor: const Color(0xFF6C5CE7),
              entryRadius: 3,
              dataEntries: values
                  .map((v) => RadarEntry(value: v.toDouble()))
                  .toList(),
              borderWidth: 2.5,
            ),
          ],
          radarBackgroundColor: Colors.transparent,
          borderData: FlBorderData(show: false),
          radarBorderData: const BorderSide(color: Colors.white12, width: 1),
          titlePositionPercentageOffset: 0.18,
          titleTextStyle: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
          getTitle: (index, angle) {
            return RadarChartTitle(text: labels[index], angle: angle);
          },
          tickCount: 4,
          ticksTextStyle: const TextStyle(color: Colors.transparent, fontSize: 0),
          tickBorderData: const BorderSide(color: Colors.white10),
          gridBorderData: const BorderSide(color: Colors.white12, width: 1),
        ),
      ),
    );
  }

  String _label(String key) {
    switch (key) {
      case 'strength':
        return 'Сила';
      case 'endurance':
        return 'Выносливость';
      case 'discipline':
        return 'Дисциплина';
      case 'consistency':
        return 'Стабильность';
      case 'focus':
        return 'Фокус';
      default:
        return key;
    }
  }
}
