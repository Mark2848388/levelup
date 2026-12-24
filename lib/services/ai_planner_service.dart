import 'dart:convert';

import 'package:http/http.dart' as http;

import '../life/life_models.dart';

class AiPlannerService {
  static final Uri _endpoint = Uri.parse(
    'https://throbbing-grass-315c.claudebote8.workers.dev/v1/chat/completions',
  );

  Future<String> createDayPlan(DateTime day, List<LifeTask> tasks) async {
    final taskLines = tasks.isEmpty
        ? 'На этот день задач пока нет.'
        : tasks.map((task) {
            final time = '${task.scheduledAt.hour.toString().padLeft(2, '0')}:${task.scheduledAt.minute.toString().padLeft(2, '0')}';
            return '- $time | ${task.title} | приоритет ${task.priority} | ${task.isDone ? 'выполнено' : 'не выполнено'}';
          }).join('\\n');

    return _ask(
      'Ты — практичный ИИ-планировщик LevelUp. Составь реалистичный план дня на русском. '
      'Не добавляй вымышленные обязательства, оставляй перерывы, не перегружай расписание. '
      'Если длительность задач неизвестна, предложи примерные блоки и пометь их как оценку. '
      'Дата: ${day.toIso8601String().substring(0, 10)}.\\nЗадачи:\\n$taskLines',
    );
  }

  Future<String> eveningReview({
    required DateTime day,
    required List<LifeTask> tasks,
    required int completedHabits,
    required int totalHabits,
    required int workouts,
  }) async {
    final completed = tasks.where((e) => e.isDone).length;
    final pending = tasks.where((e) => !e.isDone).map((e) => e.title).join(', ');
    return _ask(
      'Подведи короткие и поддерживающие итоги дня пользователя LevelUp на русском. '
      'Не выдумывай достижения и не осуждай. Дата: ${day.toIso8601String().substring(0, 10)}. '
      'Задач выполнено: $completed из ${tasks.length}. Незавершённые: ${pending.isEmpty ? 'нет' : pending}. '
      'Привычки: $completedHabits из $totalHabits. Тренировок: $workouts. '
      'Дай 2-3 конкретных предложения на завтра.',
    );
  }

  Future<String> _ask(String prompt) async {
    final response = await http
        .post(
          _endpoint,
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({
            'model': 'openai/gpt-oss-120b',
            'messages': [
              {
                'role': 'system',
                'content': 'Ты — спокойный и конкретный помощник по планированию. Отвечай кратко, структурированно и без выдуманных фактов.',
              },
              {'role': 'user', 'content': prompt},
            ],
            'temperature': 0.4,
            'max_tokens': 900,
          }),
        )
        .timeout(const Duration(seconds: 35));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('ИИ временно недоступен (${response.statusCode}). Попробуй позже.');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final choices = json['choices'] as List<dynamic>?;
    if (choices == null || choices.isEmpty) {
      throw Exception('ИИ вернул пустой ответ.');
    }
    final message = choices.first['message'] as Map<String, dynamic>?;
    final content = message?['content'];
    if (content is String && content.trim().isNotEmpty) return content.trim();
    throw Exception('Не удалось прочитать ответ ИИ.');
  }
}
