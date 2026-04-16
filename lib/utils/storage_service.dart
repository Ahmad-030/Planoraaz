import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class StorageService {
  static const String _prefsName = 'planoraaz_prefs';
  static const String _keyProfile = 'user_profile';
  static const String _keyTasks = 'hour_tasks';
  static const String _keyHabits = 'habits';
  static const String _keyGoals = 'goals';
  static const String _keyJournal = 'journal_entries';

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static SharedPreferences get prefs {
    if (_prefs == null) throw Exception('StorageService not initialized');
    return _prefs!;
  }

  // ── Profile ──────────────────────────────────────────────────────────────
  static UserProfile loadProfile() {
    final raw = prefs.getString(_keyProfile);
    if (raw == null) return UserProfile();
    try {
      return UserProfile.fromMap(jsonDecode(raw));
    } catch (_) {
      return UserProfile();
    }
  }

  static Future<void> saveProfile(UserProfile p) async {
    await prefs.setString(_keyProfile, jsonEncode(p.toMap()));
  }

  // ── Tasks ─────────────────────────────────────────────────────────────────
  static List<HourTask> loadTasks() {
    final raw = prefs.getString(_keyTasks);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => HourTask.fromMap(e)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveTasks(List<HourTask> tasks) async {
    await prefs.setString(_keyTasks, jsonEncode(tasks.map((t) => t.toMap()).toList()));
  }

  // ── Habits ────────────────────────────────────────────────────────────────
  static List<Habit> loadHabits() {
    final raw = prefs.getString(_keyHabits);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => Habit.fromMap(e)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveHabits(List<Habit> habits) async {
    await prefs.setString(_keyHabits, jsonEncode(habits.map((h) => h.toMap()).toList()));
  }

  // ── Goals ─────────────────────────────────────────────────────────────────
  static List<Goal> loadGoals() {
    final raw = prefs.getString(_keyGoals);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => Goal.fromMap(e)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveGoals(List<Goal> goals) async {
    await prefs.setString(_keyGoals, jsonEncode(goals.map((g) => g.toMap()).toList()));
  }

  // ── Journal ───────────────────────────────────────────────────────────────
  static List<JournalEntry> loadJournal() {
    final raw = prefs.getString(_keyJournal);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => JournalEntry.fromMap(e)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveJournal(List<JournalEntry> entries) async {
    await prefs.setString(_keyJournal, jsonEncode(entries.map((e) => e.toMap()).toList()));
  }

  // ── Reset ─────────────────────────────────────────────────────────────────
  static Future<void> resetAll() async {
    await prefs.remove(_keyProfile);
    await prefs.remove(_keyTasks);
    await prefs.remove(_keyHabits);
    await prefs.remove(_keyGoals);
    await prefs.remove(_keyJournal);
  }

  // ── Backup / Export ───────────────────────────────────────────────────────
  static String exportBackup() {
    final data = {
      'profile': loadProfile().toMap(),
      'tasks': loadTasks().map((t) => t.toMap()).toList(),
      'habits': loadHabits().map((h) => h.toMap()).toList(),
      'goals': loadGoals().map((g) => g.toMap()).toList(),
      'journal': loadJournal().map((e) => e.toMap()).toList(),
      'exportedAt': DateTime.now().toIso8601String(),
    };
    return jsonEncode(data);
  }
}
