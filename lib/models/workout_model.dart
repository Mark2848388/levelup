class WorkoutType {
  final String id;
  final String name;
  final String icon;
  final int baseXp;
  final String category; // силовые, кардио, etc.

  const WorkoutType({
    required this.id,
    required this.name,
    required this.icon,
    required this.baseXp,
    required this.category,
  });
}

class WorkoutModel {
  final String id;
  final String userId;
  final String typeId;
  final String typeName;
  final String icon;
  final int durationMinutes;
  final int? calories;
  final double? distanceKm;
  final String difficulty; // Легко, Средне, Сложно
  final int xpEarned;
  final DateTime createdAt;
  final String? notes;

  const WorkoutModel({
    required this.id,
    required this.userId,
    required this.typeId,
    required this.typeName,
    required this.icon,
    required this.durationMinutes,
    this.calories,
    this.distanceKm,
    this.difficulty = 'Средне',
    required this.xpEarned,
    required this.createdAt,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'type_id': typeId,
        'type_name': typeName,
        'icon': icon,
        'duration_minutes': durationMinutes,
        'calories': calories,
        'distance_km': distanceKm,
        'difficulty': difficulty,
        'xp_earned': xpEarned,
        'created_at': createdAt.toIso8601String(),
        'notes': notes,
      };

  factory WorkoutModel.fromJson(Map<String, dynamic> json) {
    return WorkoutModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      typeId: json['type_id'] as String? ?? '',
      typeName: json['type_name'] as String? ?? 'Тренировка',
      icon: json['icon'] as String? ?? 'fitness_center',
      durationMinutes: json['duration_minutes'] as int? ?? 0,
      calories: json['calories'] as int?,
      distanceKm: (json['distance_km'] as num?)?.toDouble(),
      difficulty: json['difficulty'] as String? ?? 'Средне',
      xpEarned: json['xp_earned'] as int? ?? 0,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
      notes: json['notes'] as String?,
    );
  }
}

class WorkoutCatalog {
  static const List<WorkoutType> types = [
    WorkoutType(id: 'strength', name: 'Силовые', icon: 'fitness_center', baseXp: 150, category: 'Силовые'),
    WorkoutType(id: 'running', name: 'Бег', icon: 'directions_run', baseXp: 120, category: 'Кардио'),
    WorkoutType(id: 'swimming', name: 'Плавание', icon: 'pool', baseXp: 130, category: 'Кардио'),
    WorkoutType(id: 'climbing', name: 'Скалолазание', icon: 'terrain', baseXp: 140, category: 'Силовые'),
    WorkoutType(id: 'cycling', name: 'Велоспорт', icon: 'directions_bike', baseXp: 120, category: 'Кардио'),
    WorkoutType(id: 'yoga', name: 'Йога', icon: 'self_improvement', baseXp: 100, category: 'Гибкость'),
    WorkoutType(id: 'basketball', name: 'Баскетбол', icon: 'sports_basketball', baseXp: 110, category: 'Спорт'),
    WorkoutType(id: 'football', name: 'Футбол', icon: 'sports_soccer', baseXp: 110, category: 'Спорт'),
    WorkoutType(id: 'boxing', name: 'Бокс', icon: 'sports_mma', baseXp: 140, category: 'Силовые'),
    WorkoutType(id: 'hiit', name: 'HIIT', icon: 'whatshot', baseXp: 160, category: 'Кардио'),
    WorkoutType(id: 'pilates', name: 'Пилатес', icon: 'accessibility_new', baseXp: 100, category: 'Гибкость'),
    WorkoutType(id: 'rowing', name: 'Гребля', icon: 'rowing', baseXp: 125, category: 'Кардио'),
    WorkoutType(id: 'tennis', name: 'Теннис', icon: 'sports_tennis', baseXp: 115, category: 'Спорт'),
    WorkoutType(id: 'crossfit', name: 'Кроссфит', icon: 'sports_gymnastics', baseXp: 170, category: 'Силовые'),
    WorkoutType(id: 'walking', name: 'Ходьба', icon: 'directions_walk', baseXp: 80, category: 'Кардио'),
  ];

  static WorkoutType? byId(String id) {
    try {
      return types.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }
}
