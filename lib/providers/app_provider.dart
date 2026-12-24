import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';
import '../models/workout_model.dart';
import '../models/habit_model.dart';
import '../models/challenge_model.dart';
import '../models/achievement_model.dart';
import '../services/supabase_service.dart';

class AppProvider extends ChangeNotifier {
  final _uuid = const Uuid();

  UserModel? _user;
  bool _isLoading = true;
  bool _isAuthenticated = false;
  List<WorkoutModel> _workouts = [];
  List<HabitModel> _habits = [];
  List<ChallengeModel> _challenges = [];
  List<UserModel> _friends = [];
  List<UserModel> _leaderboard = [];
  List<AchievementModel> _achievements = [];
  int _todayCalories = 1240;
  int _calorieGoal = 2000;
  int _protein = 82;
  int _fat = 48;
  int _carbs = 120;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  List<WorkoutModel> get workouts => _workouts;
  List<HabitModel> get habits => _habits;
  List<ChallengeModel> get challenges => _challenges;
  List<UserModel> get friends => _friends;
  List<UserModel> get leaderboard => _leaderboard;
  List<AchievementModel> get achievements => _achievements;
  int get todayCalories => _todayCalories;
  int get calorieGoal => _calorieGoal;
  int get protein => _protein;
  int get fat => _fat;
  int get carbs => _carbs;

  int get completedHabitsToday =>
      _habits.where((h) => h.isCompletedToday).length;

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();
    await SupabaseService.init();
    if (SupabaseService.isReady) {
      final currentUser = SupabaseService.client!.auth.currentUser;
      if (currentUser != null) {
        try {
          await _loadUserFromSupabase(currentUser.id);
          _isAuthenticated = true;
        } catch (error) {
          debugPrint('Session restore error: $error');
          _isAuthenticated = false;
        }
      }
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loginAsDemo() async {
    _isLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 600));
    _loadDemoData();
    _isAuthenticated = true;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loginWithEmail(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      if (SupabaseService.isReady) {
        final res = await SupabaseService.client!.auth
            .signInWithPassword(email: email, password: password);
        if (res.user != null) {
          await _loadUserFromSupabase(res.user!.id);
          _isAuthenticated = true;
        }
      } else {
        // Demo mode
        await loginAsDemo();
        return;
      }
    } catch (e) {
      debugPrint('Login error: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> register(String username, String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      if (SupabaseService.isReady) {
        final res = await SupabaseService.client!.auth.signUp(
          email: email,
          password: password,
          data: {'username': username},
        );
        if (res.user != null) {
          // Create profile
          await SupabaseService.client!.from('profiles').upsert({
            'id': res.user!.id,
            'display_name': username,
            'level': 1,
            'xp': 0,
            'rank': 'bronze',
            'current_streak': 0,
            'best_streak': 0,
            'total_xp': 0,
          });
          await _loadUserFromSupabase(res.user!.id);
          _isAuthenticated = true;
        }
      } else {
        await loginAsDemo();
        return;
      }
    } catch (e) {
      debugPrint('Register error: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    if (SupabaseService.isReady) {
      await SupabaseService.client!.auth.signOut();
    }
    _user = null;
    _isAuthenticated = false;
    _workouts = [];
    _habits = [];
    notifyListeners();
  }

  Future<void> _loadUserFromSupabase(String userId) async {
    final data = await SupabaseService.client!
        .from('profiles')
        .select()
        .eq('id', userId)
        .single();
    _user = UserModel.fromJson(data);
    // Load other data...
  }

  void _loadDemoData() {
    _user = const UserModel(
      id: 'demo-user',
      username: 'Марк',
      email: 'mark@levelup.app',
      level: 42,
      xp: 3250,
      xpToNext: 5000,
      rank: 'Грандмастер',
      streakDays: 12,
      totalWorkouts: 124,
      totalXp: 8750,
      isOnline: true,
    );

    _workouts = [
      WorkoutModel(
        id: 'w1',
        userId: 'demo-user',
        typeId: 'running',
        typeName: 'Бег',
        icon: 'directions_run',
        durationMinutes: 45,
        calories: 450,
        distanceKm: 8.5,
        difficulty: 'Средне',
        xpEarned: 120,
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
      ),
      WorkoutModel(
        id: 'w2',
        userId: 'demo-user',
        typeId: 'strength',
        typeName: 'Силовые',
        icon: 'fitness_center',
        durationMinutes: 60,
        calories: 380,
        difficulty: 'Сложно',
        xpEarned: 150,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];

    _habits = [
      HabitModel(
        id: 'h1',
        userId: 'demo-user',
        title: 'Пить 2л воды',
        isCompletedToday: true,
        streak: 12,
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
      ),
      HabitModel(
        id: 'h2',
        userId: 'demo-user',
        title: 'Сделать зарядку',
        isCompletedToday: true,
        streak: 8,
        createdAt: DateTime.now().subtract(const Duration(days: 20)),
      ),
      HabitModel(
        id: 'h3',
        userId: 'demo-user',
        title: 'Читать 30 мин',
        isCompletedToday: false,
        streak: 3,
        createdAt: DateTime.now().subtract(const Duration(days: 15)),
      ),
      HabitModel(
        id: 'h4',
        userId: 'demo-user',
        title: 'Рано лечь спать',
        isCompletedToday: false,
        streak: 0,
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
      ),
      HabitModel(
        id: 'h5',
        userId: 'demo-user',
        title: 'Нет сахара',
        isCompletedToday: true,
        streak: 5,
        createdAt: DateTime.now().subtract(const Duration(days: 12)),
      ),
    ];

    _friends = [
      const UserModel(id: 'f1', username: 'ShadowRex', level: 38, totalXp: 12540, isOnline: true, rank: 'Грандмастер'),
      const UserModel(id: 'f2', username: 'AnimeGym', level: 35, totalXp: 11200, isOnline: true, rank: 'Алмаз'),
      const UserModel(id: 'f3', username: 'FitLegend', level: 33, totalXp: 9800, isOnline: false, rank: 'Алмаз'),
      const UserModel(id: 'f4', username: 'KiraFitness', level: 31, totalXp: 8700, isOnline: true, rank: 'Золото'),
      const UserModel(id: 'f5', username: 'DevilSport', level: 28, totalXp: 7200, isOnline: false, rank: 'Золото'),
    ];

    _leaderboard = [
      const UserModel(id: 'f1', username: 'ShadowRex', level: 38, totalXp: 12540, rank: 'Грандмастер'),
      _user!,
      const UserModel(id: 'f2', username: 'Mark228', level: 36, totalXp: 11200, rank: 'Алмаз'),
      const UserModel(id: 'f4', username: 'KiraFitness', level: 31, totalXp: 9800, rank: 'Золото'),
      const UserModel(id: 'f6', username: 'Youko', level: 29, totalXp: 9100, rank: 'Золото'),
      const UserModel(id: 'f3', username: 'FitLegend', level: 33, totalXp: 8700, rank: 'Алмаз'),
    ];

    _challenges = [
      ChallengeModel(
        id: 'c1',
        title: 'Битва на выносливость',
        description: 'Кто наберёт больше XP за эту неделю?',
        challengerId: 'demo-user',
        challengerName: 'Ты',
        opponentId: 'f1',
        opponentName: 'ShadowRex',
        challengerXp: 8750,
        opponentXp: 9120,
        rewardXp: 1000,
        endsAt: DateTime.now().add(const Duration(days: 3, hours: 12)),
        status: 'active',
        isJoined: true,
      ),
    ];

    _achievements = [
      const AchievementModel(id: 'a1', title: 'Первые шаги', description: 'Заверши первую тренировку', icon: 'directions_walk', isUnlocked: true),
      const AchievementModel(id: 'a2', title: 'Стрик 7 дней', description: 'Тренируйся 7 дней подряд', icon: 'local_fire_department', isUnlocked: true),
      const AchievementModel(id: 'a3', title: 'Железный волк', description: '100 силовых тренировок', icon: 'fitness_center', isUnlocked: true),
      const AchievementModel(id: 'a4', title: 'Мастер спорта', description: 'Достигни 30 уровня', icon: 'emoji_events', isUnlocked: true),
      const AchievementModel(id: 'a5', title: 'Грандмастер тренировок', description: 'Достигни ранга Грандмастер', icon: 'military_tech', isUnlocked: true),
      const AchievementModel(id: 'a6', title: 'Король привычек', description: 'Выполни 50 привычек', icon: 'workspace_premium', isUnlocked: false),
      const AchievementModel(id: 'a7', title: 'Марафонец', description: 'Пробеги 100 км', icon: 'directions_run', isUnlocked: false),
      const AchievementModel(id: 'a8', title: 'Социальная бабочка', description: 'Добавь 10 друзей', icon: 'people', isUnlocked: false),
    ];
  }

  Future<void> addWorkout({
    required WorkoutType type,
    required int durationMinutes,
    int? calories,
    double? distanceKm,
    required String difficulty,
    List<WorkoutExercise> exercises = const [],
    String? notes,
  }) async {
    if (_user == null) return;
    final setCount = exercises.fold<int>(0, (sum, exercise) => sum + exercise.sets.length);
    final difficultyBonus = difficulty == 'Сложно' ? 20 : difficulty == 'Легко' ? -10 : 0;
    final earned = type.baseXp + (durationMinutes ~/ 10) * 8 + (setCount * 4).clamp(0, 40) + difficultyBonus;
    final xp = earned.clamp(20, 400).toInt();
    final workout = WorkoutModel(
      id: _uuid.v4(),
      userId: _user!.id,
      typeId: type.id,
      typeName: type.name,
      icon: type.icon,
      durationMinutes: durationMinutes,
      calories: calories,
      distanceKm: distanceKm,
      difficulty: difficulty,
      xpEarned: xp,
      createdAt: DateTime.now(),
      notes: notes,
      exercises: exercises,
    );
    _workouts.insert(0, workout);

    final newXp = _user!.xp + xp;
    final newTotal = _user!.totalXp + xp;
    var newLevel = _user!.level;
    var xpToNext = _user!.xpToNext;
    var remaining = newXp;
    while (remaining >= xpToNext) {
      remaining -= xpToNext;
      newLevel++;
      xpToNext = 500 + newLevel * 50;
    }
    final rank = _rankName(newLevel);
    _user = _user!.copyWith(
      xp: remaining,
      xpToNext: xpToNext,
      level: newLevel,
      totalXp: newTotal,
      totalWorkouts: _user!.totalWorkouts + 1,
      rank: rank,
    );
    if (calories != null) _todayCalories += calories;
    notifyListeners();
  }

  String _rankName(int level) {
    if (level >= 80) return 'Грандмастер';
    if (level >= 60) return 'Мастер';
    if (level >= 45) return 'Алмаз';
    if (level >= 30) return 'Платина';
    if (level >= 18) return 'Золото';
    if (level >= 8) return 'Серебро';
    return 'Бронза';
  }

  void toggleHabit(String habitId) {
    final idx = _habits.indexWhere((h) => h.id == habitId);
    if (idx < 0) return;
    final h = _habits[idx];
    final nowCompleted = !h.isCompletedToday;
    _habits[idx] = h.copyWith(
      isCompletedToday: nowCompleted,
      streak: nowCompleted ? h.streak + 1 : (h.streak > 0 ? h.streak - 1 : 0),
    );
    if (nowCompleted && _user != null) {
      _user = _user!.copyWith(xp: _user!.xp + 50, totalXp: _user!.totalXp + 50);
    }
    notifyListeners();
  }

  Future<void> addHabit(String title) async {
    _habits.add(HabitModel(
      id: _uuid.v4(),
      userId: _user!.id,
      title: title,
      createdAt: DateTime.now(),
    ));
    notifyListeners();
  }
}
