import 'dart:convert';

// ─── Task / Hour Block ─────────────────────────────────────────────────────
class HourTask {
  String id;
  int hour; // 0–23
  String title;
  String category; // focus, work, rest, study, personal
  bool isDone;
  String? note;
  String date; // yyyy-MM-dd

  HourTask({
    required this.id,
    required this.hour,
    required this.title,
    this.category = 'work',
    this.isDone = false,
    this.note,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
    'id': id, 'hour': hour, 'title': title, 'category': category,
    'isDone': isDone, 'note': note, 'date': date,
  };

  factory HourTask.fromMap(Map<String, dynamic> m) => HourTask(
    id: m['id'], hour: m['hour'], title: m['title'],
    category: m['category'] ?? 'work', isDone: m['isDone'] ?? false,
    note: m['note'], date: m['date'],
  );

  String toJson() => jsonEncode(toMap());
  factory HourTask.fromJson(String s) => HourTask.fromMap(jsonDecode(s));
}

// ─── Habit ─────────────────────────────────────────────────────────────────
class Habit {
  String id;
  String title;
  String icon;
  String color; // hex
  List<String> completedDates; // yyyy-MM-dd
  int targetDays; // weekly target

  Habit({
    required this.id,
    required this.title,
    this.icon = '⚡',
    this.color = '#6C63FF',
    List<String>? completedDates,
    this.targetDays = 7,
  }) : completedDates = completedDates ?? [];

  int get streak {
    if (completedDates.isEmpty) return 0;
    final sorted = [...completedDates]..sort((a, b) => b.compareTo(a));
    int s = 0;
    DateTime check = DateTime.now();
    for (int i = 0; i < 365; i++) {
      final key = '${check.year}-${check.month.toString().padLeft(2,'0')}-${check.day.toString().padLeft(2,'0')}';
      if (sorted.contains(key)) {
        s++;
        check = check.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return s;
  }

  bool isDoneToday() {
    final today = DateTime.now();
    final key = '${today.year}-${today.month.toString().padLeft(2,'0')}-${today.day.toString().padLeft(2,'0')}';
    return completedDates.contains(key);
  }

  Map<String, dynamic> toMap() => {
    'id': id, 'title': title, 'icon': icon, 'color': color,
    'completedDates': completedDates, 'targetDays': targetDays,
  };

  factory Habit.fromMap(Map<String, dynamic> m) => Habit(
    id: m['id'], title: m['title'], icon: m['icon'] ?? '⚡',
    color: m['color'] ?? '#6C63FF',
    completedDates: List<String>.from(m['completedDates'] ?? []),
    targetDays: m['targetDays'] ?? 7,
  );
}

// ─── Goal ──────────────────────────────────────────────────────────────────
class Goal {
  String id;
  String title;
  String description;
  String category; // career, health, finance, personal, learning
  double progress; // 0.0–1.0
  String deadline; // yyyy-MM-dd
  List<String> milestones;
  List<bool> milestonesDone;
  bool isCompleted;
  String createdAt;

  Goal({
    required this.id,
    required this.title,
    this.description = '',
    this.category = 'personal',
    this.progress = 0,
    required this.deadline,
    List<String>? milestones,
    List<bool>? milestonesDone,
    this.isCompleted = false,
    required this.createdAt,
  })  : milestones = milestones ?? [],
        milestonesDone = milestonesDone ?? [];

  Map<String, dynamic> toMap() => {
    'id': id, 'title': title, 'description': description,
    'category': category, 'progress': progress, 'deadline': deadline,
    'milestones': milestones, 'milestonesDone': milestonesDone,
    'isCompleted': isCompleted, 'createdAt': createdAt,
  };

  factory Goal.fromMap(Map<String, dynamic> m) => Goal(
    id: m['id'], title: m['title'], description: m['description'] ?? '',
    category: m['category'] ?? 'personal', progress: (m['progress'] ?? 0).toDouble(),
    deadline: m['deadline'], milestones: List<String>.from(m['milestones'] ?? []),
    milestonesDone: List<bool>.from(m['milestonesDone'] ?? []),
    isCompleted: m['isCompleted'] ?? false, createdAt: m['createdAt'],
  );
}

// ─── Journal Entry ─────────────────────────────────────────────────────────
class JournalEntry {
  String id;
  String date; // yyyy-MM-dd
  String content;
  String mood; // happy, neutral, sad, energized, tired
  String prompt;
  int productivity; // 1–10
  String createdAt;

  JournalEntry({
    required this.id,
    required this.date,
    required this.content,
    this.mood = 'neutral',
    this.prompt = '',
    this.productivity = 5,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id, 'date': date, 'content': content, 'mood': mood,
    'prompt': prompt, 'productivity': productivity, 'createdAt': createdAt,
  };

  factory JournalEntry.fromMap(Map<String, dynamic> m) => JournalEntry(
    id: m['id'], date: m['date'], content: m['content'], mood: m['mood'] ?? 'neutral',
    prompt: m['prompt'] ?? '', productivity: m['productivity'] ?? 5,
    createdAt: m['createdAt'],
  );
}

// ─── User Profile ──────────────────────────────────────────────────────────
class UserProfile {
  String name;
  List<String> lifeGoals;
  bool onboardingDone;
  String joinedDate;
  String theme; // dark (only option)

  UserProfile({
    this.name = '',
    List<String>? lifeGoals,
    this.onboardingDone = false,
    this.joinedDate = '',
    this.theme = 'dark',
  }) : lifeGoals = lifeGoals ?? [];

  Map<String, dynamic> toMap() => {
    'name': name, 'lifeGoals': lifeGoals,
    'onboardingDone': onboardingDone, 'joinedDate': joinedDate,
    'theme': theme,
  };

  factory UserProfile.fromMap(Map<String, dynamic> m) => UserProfile(
    name: m['name'] ?? '', lifeGoals: List<String>.from(m['lifeGoals'] ?? []),
    onboardingDone: m['onboardingDone'] ?? false,
    joinedDate: m['joinedDate'] ?? '', theme: m['theme'] ?? 'dark',
  );
}
