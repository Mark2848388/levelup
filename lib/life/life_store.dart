import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../life/life_models.dart';
import '../services/notification_service.dart';

class LifeStore extends ChangeNotifier {
  static const _tasksKey = 'levelup.life.tasks.v1';
  static const _goalsKey = 'levelup.life.goals.v1';
  static const _moneyKey = 'levelup.life.money.v1';

  final _uuid = const Uuid();
  SharedPreferences? _prefs;
  List<LifeTask> _tasks = [];
  List<LifeGoal> _goals = [];
  List<MoneyEntry> _money = [];
  bool isReady = false;

  List<LifeTask> get tasks => List.unmodifiable(_tasks);
  List<LifeGoal> get goals => List.unmodifiable(_goals);
  List<MoneyEntry> get moneyEntries => List.unmodifiable(_money);

  Future<void> init() async {
    if (isReady) return;
    _prefs = await SharedPreferences.getInstance();
    _tasks = _decodeList(_prefs!.getString(_tasksKey), LifeTask.fromJson);
    _goals = _decodeList(_prefs!.getString(_goalsKey), LifeGoal.fromJson);
    _money = _decodeList(_prefs!.getString(_moneyKey), MoneyEntry.fromJson);
    isReady = true;
    notifyListeners();
  }

  Future<void> _ensureReady() async {
    if (!isReady) await init();
  }

  List<T> _decodeList<T>(String? raw, T Function(Map<String, dynamic>) factory) {
    if (raw == null || raw.isEmpty) return <T>[];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(factory)
          .toList();
    } catch (_) {
      return <T>[];
    }
  }

  Future<void> _saveTasks() async {
    await _prefs?.setString(_tasksKey, jsonEncode(_tasks.map((e) => e.toJson()).toList()));
    notifyListeners();
  }

  Future<void> _saveGoals() async {
    await _prefs?.setString(_goalsKey, jsonEncode(_goals.map((e) => e.toJson()).toList()));
    notifyListeners();
  }

  Future<void> _saveMoney() async {
    await _prefs?.setString(_moneyKey, jsonEncode(_money.map((e) => e.toJson()).toList()));
    notifyListeners();
  }

  List<LifeTask> tasksFor(DateTime date) {
    return _tasks.where((task) =>
      task.scheduledAt.year == date.year &&
      task.scheduledAt.month == date.month &&
      task.scheduledAt.day == date.day
    ).toList()..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
  }

  int completedTasksFor(DateTime date) => tasksFor(date).where((e) => e.isDone).length;

  Future<void> addTask({
    required String title,
    String notes = '',
    required DateTime scheduledAt,
    DateTime? reminderAt,
    int priority = 1,
  }) async {
    await _ensureReady();
    final task = LifeTask(
      id: _uuid.v4(),
      title: title.trim(),
      notes: notes.trim(),
      scheduledAt: scheduledAt,
      reminderAt: reminderAt,
      priority: priority,
    );
    _tasks.add(task);
    if (reminderAt != null) {
      await NotificationService.schedule(
        id: task.id.hashCode & 0x7fffffff,
        title: 'LevelUp · Напоминание',
        body: task.title,
        at: reminderAt,
      );
    }
    await _saveTasks();
  }

  Future<void> toggleTask(String id) async {
    await _ensureReady();
    final index = _tasks.indexWhere((e) => e.id == id);
    if (index < 0) return;
    final task = _tasks[index];
    final updated = task.copyWith(isDone: !task.isDone);
    _tasks[index] = updated;
    if (updated.isDone) {
      await NotificationService.cancel(id.hashCode & 0x7fffffff);
    } else if (updated.reminderAt != null) {
      await NotificationService.schedule(
        id: id.hashCode & 0x7fffffff,
        title: 'LevelUp · Напоминание',
        body: updated.title,
        at: updated.reminderAt!,
      );
    }
    await _saveTasks();
  }

  Future<void> deleteTask(String id) async {
    await _ensureReady();
    _tasks.removeWhere((e) => e.id == id);
    await NotificationService.cancel(id.hashCode & 0x7fffffff);
    await _saveTasks();
  }

  Future<void> addGoal({
    required String title,
    required double target,
    String unit = '',
    DateTime? deadline,
  }) async {
    await _ensureReady();
    _goals.add(LifeGoal(
      id: _uuid.v4(),
      title: title.trim(),
      target: target,
      unit: unit.trim(),
      deadline: deadline,
    ));
    await _saveGoals();
  }

  Future<void> updateGoalProgress(String id, double value) async {
    await _ensureReady();
    final index = _goals.indexWhere((e) => e.id == id);
    if (index < 0) return;
    _goals[index] = _goals[index].copyWith(current: value.clamp(0, _goals[index].target).toDouble());
    await _saveGoals();
  }

  Future<void> deleteGoal(String id) async {
    await _ensureReady();
    _goals.removeWhere((e) => e.id == id);
    await _saveGoals();
  }

  Future<void> addMoneyEntry({
    required String title,
    required String category,
    required double amount,
    required bool isIncome,
    DateTime? createdAt,
  }) async {
    await _ensureReady();
    if (amount <= 0) return;
    _money.insert(0, MoneyEntry(
      id: _uuid.v4(),
      title: title.trim(),
      category: category,
      amount: amount,
      isIncome: isIncome,
      createdAt: createdAt ?? DateTime.now(),
    ));
    await _saveMoney();
  }

  Future<void> deleteMoneyEntry(String id) async {
    await _ensureReady();
    _money.removeWhere((e) => e.id == id);
    await _saveMoney();
  }

  double get currentMonthIncome => _monthTotal(true);
  double get currentMonthExpenses => _monthTotal(false);
  double _monthTotal(bool income) {
    final now = DateTime.now();
    return _money.where((e) =>
      e.isIncome == income &&
      e.createdAt.year == now.year &&
      e.createdAt.month == now.month
    ).fold<double>(0, (sum, e) => sum + e.amount);
  }
}
