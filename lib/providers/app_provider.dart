import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';
import '../utils/storage_service.dart';

class AppProvider extends ChangeNotifier {
  static const _uuid = Uuid();

  UserProfile _profile = UserProfile();
  List<HourTask> _tasks = [];
  List<Habit> _habits = [];
  List<Goal> _goals = [];
  List<JournalEntry> _journal = [];

  UserProfile get profile => _profile;
  List<HourTask> get tasks => _tasks;
  List<Habit> get habits => _habits;
  List<Goal> get goals => _goals;
  List<JournalEntry> get journal => _journal;

  Future<void> load() async {
    _profile = StorageService.loadProfile();
    _tasks = StorageService.loadTasks();
    _habits = StorageService.loadHabits();
    _goals = StorageService.loadGoals();
    _journal = StorageService.loadJournal();
    notifyListeners();
  }

  String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';

  // ── Profile ──────────────────────────────────────────────────────────────
  Future<void> saveProfile(UserProfile p) async {
    _profile = p;
    await StorageService.saveProfile(p);
    notifyListeners();
  }

  // ── Tasks ─────────────────────────────────────────────────────────────────
  List<HourTask> tasksForDate(DateTime date) {
    final key = _dateKey(date);
    return _tasks.where((t) => t.date == key).toList()
      ..sort((a, b) => a.hour.compareTo(b.hour));
  }

  Future<void> addTask(HourTask task) async {
    _tasks.add(task);
    await StorageService.saveTasks(_tasks);
    notifyListeners();
  }

  Future<void> updateTask(HourTask task) async {
    final idx = _tasks.indexWhere((t) => t.id == task.id);
    if (idx >= 0) _tasks[idx] = task;
    await StorageService.saveTasks(_tasks);
    notifyListeners();
  }

  Future<void> deleteTask(String id) async {
    _tasks.removeWhere((t) => t.id == id);
    await StorageService.saveTasks(_tasks);
    notifyListeners();
  }

  Future<void> toggleTaskDone(String id) async {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx >= 0) _tasks[idx].isDone = !_tasks[idx].isDone;
    await StorageService.saveTasks(_tasks);
    notifyListeners();
  }

  HourTask createTask({required int hour, required String title, String category = 'work', required DateTime date, String? note}) {
    return HourTask(
      id: _uuid.v4(), hour: hour, title: title,
      category: category, date: _dateKey(date), note: note,
    );
  }

  // Today stats
  Map<String, int> get todayStats {
    final todayTasks = tasksForDate(DateTime.now());
    return {
      'total': todayTasks.length,
      'done': todayTasks.where((t) => t.isDone).length,
    };
  }

  int get todayProgress {
    final s = todayStats;
    if (s['total'] == 0) return 0;
    return ((s['done']! / s['total']!) * 100).round();
  }

  // Copy tasks to another day
  Future<void> copyTasksToDate(DateTime from, DateTime to) async {
    final fromTasks = tasksForDate(from);
    for (final t in fromTasks) {
      _tasks.add(HourTask(
        id: _uuid.v4(), hour: t.hour, title: t.title,
        category: t.category, date: _dateKey(to), note: t.note,
      ));
    }
    await StorageService.saveTasks(_tasks);
    notifyListeners();
  }

  // ── Habits ────────────────────────────────────────────────────────────────
  Future<void> addHabit(Habit h) async {
    _habits.add(h);
    await StorageService.saveHabits(_habits);
    notifyListeners();
  }

  Future<void> toggleHabitToday(String id) async {
    final idx = _habits.indexWhere((h) => h.id == id);
    if (idx < 0) return;
    final today = _dateKey(DateTime.now());
    final h = _habits[idx];
    if (h.completedDates.contains(today)) {
      h.completedDates.remove(today);
    } else {
      h.completedDates.add(today);
    }
    await StorageService.saveHabits(_habits);
    notifyListeners();
  }

  Future<void> deleteHabit(String id) async {
    _habits.removeWhere((h) => h.id == id);
    await StorageService.saveHabits(_habits);
    notifyListeners();
  }

  Habit createHabit({required String title, String icon = '⚡', String color = '#6C63FF'}) {
    return Habit(id: _uuid.v4(), title: title, icon: icon, color: color);
  }

  // ── Goals ─────────────────────────────────────────────────────────────────
  Future<void> addGoal(Goal g) async {
    _goals.add(g);
    await StorageService.saveGoals(_goals);
    notifyListeners();
  }

  Future<void> updateGoal(Goal g) async {
    final idx = _goals.indexWhere((x) => x.id == g.id);
    if (idx >= 0) _goals[idx] = g;
    await StorageService.saveGoals(_goals);
    notifyListeners();
  }

  Future<void> deleteGoal(String id) async {
    _goals.removeWhere((g) => g.id == id);
    await StorageService.saveGoals(_goals);
    notifyListeners();
  }

  Goal createGoal({required String title, String description = '', String category = 'personal', required String deadline}) {
    return Goal(
      id: _uuid.v4(), title: title, description: description,
      category: category, deadline: deadline,
      createdAt: DateTime.now().toIso8601String(),
    );
  }

  // ── Journal ───────────────────────────────────────────────────────────────
  JournalEntry? journalForDate(DateTime date) {
    final key = _dateKey(date);
    try {
      return _journal.firstWhere((e) => e.date == key);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveJournalEntry(JournalEntry entry) async {
    final idx = _journal.indexWhere((e) => e.id == entry.id);
    if (idx >= 0) {
      _journal[idx] = entry;
    } else {
      _journal.add(entry);
    }
    await StorageService.saveJournal(_journal);
    notifyListeners();
  }

  Future<void> deleteJournalEntry(String id) async {
    _journal.removeWhere((e) => e.id == id);
    await StorageService.saveJournal(_journal);
    notifyListeners();
  }

  JournalEntry createJournalEntry({required String date, String content = '', String mood = 'neutral'}) {
    return JournalEntry(
      id: _uuid.v4(), date: date, content: content, mood: mood,
      createdAt: DateTime.now().toIso8601String(),
    );
  }

  // ── Weekly Stats ──────────────────────────────────────────────────────────
  List<Map<String, dynamic>> get weeklyStats {
    final now = DateTime.now();
    return List.generate(7, (i) {
      final day = now.subtract(Duration(days: 6 - i));
      final dayTasks = tasksForDate(day);
      final total = dayTasks.length;
      final done = dayTasks.where((t) => t.isDone).length;
      return {
        'day': day,
        'total': total,
        'done': done,
        'rate': total == 0 ? 0.0 : done / total,
      };
    });
  }

  int get totalTasksAllTime => _tasks.where((t) => t.isDone).length;
  int get longestHabitStreak => _habits.isEmpty ? 0 : _habits.map((h) => h.streak).reduce((a, b) => a > b ? a : b);

  // ── Reset ─────────────────────────────────────────────────────────────────
  Future<void> resetAll() async {
    _profile = UserProfile();
    _tasks = [];
    _habits = [];
    _goals = [];
    _journal = [];
    await StorageService.resetAll();
    notifyListeners();
  }
}
