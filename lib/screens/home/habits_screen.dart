import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  final List<Map<String, dynamic>> _icons = const [
    {'e': '💪', 'l': 'Exercise'},
    {'e': '📚', 'l': 'Reading'},
    {'e': '💧', 'l': 'Hydration'},
    {'e': '🧘', 'l': 'Meditation'},
    {'e': '⚡', 'l': 'Energy'},
    {'e': '🌅', 'l': 'Morning'},
    {'e': '🌙', 'l': 'Evening'},
    {'e': '🥗', 'l': 'Diet'},
    {'e': '😴', 'l': 'Sleep'},
    {'e': '📝', 'l': 'Journal'},
    {'e': '🎯', 'l': 'Focus'},
    {'e': '🏃', 'l': 'Running'},
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(builder: (_, prov, __) {
      return Scaffold(
        backgroundColor: AppTheme.bg,
        appBar: AppBar(
          title: Text('Habits', style: GoogleFonts.dmSans(
            fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
          actions: [
            IconButton(
              icon: const Icon(Icons.add_rounded, color: AppTheme.accent),
              onPressed: () => _showAddHabit(context, prov),
            ),
          ],
        ),
        body: prov.habits.isEmpty
            ? EmptyState(
                emoji: '🔁',
                title: 'No habits yet',
                subtitle: 'Build consistency with daily habits.',
                actionLabel: '+ Add First Habit',
                onAction: () => _showAddHabit(context, prov),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: prov.habits.length,
                itemBuilder: (_, i) => _buildHabitCard(prov.habits[i], prov, i),
              ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _showAddHabit(context, prov),
          backgroundColor: AppTheme.accent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: const Icon(Icons.add_rounded, color: Colors.white),
        ),
      );
    });
  }

  Widget _buildHabitCard(habit, AppProvider prov, int i) {
    final done = habit.isDoneToday();
    final streak = habit.streak as int;

    return GestureDetector(
      onTap: () => prov.toggleHabitToday(habit.id),
      onLongPress: () {},
      child: AnimatedContainer(
        duration: 250.ms,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: done ? AppTheme.accentAlt.withOpacity(0.08) : AppTheme.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: done ? AppTheme.accentAlt.withOpacity(0.5) : AppTheme.border,
            width: done ? 1.5 : 1,
          ),
        ),
        child: Row(children: [
          AnimatedContainer(
            duration: 250.ms,
            width: 48, height: 48,
            decoration: BoxDecoration(
              color: done ? AppTheme.accentAlt.withOpacity(0.2) : AppTheme.cardAlt,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(child: Text(habit.icon, style: const TextStyle(fontSize: 24))),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(habit.title, style: GoogleFonts.dmSans(
              fontSize: 15, fontWeight: FontWeight.w700,
              color: done ? AppTheme.textSecondary : AppTheme.textPrimary,
              decoration: done ? TextDecoration.lineThrough : null)),
            const SizedBox(height: 4),
            Row(children: [
              const Icon(Icons.local_fire_department_rounded, size: 13, color: AppTheme.accentWarm),
              const SizedBox(width: 3),
              Text('$streak day streak', style: GoogleFonts.dmSans(
                fontSize: 12, color: streak > 0 ? AppTheme.accentWarm : AppTheme.textMuted,
                fontWeight: streak > 0 ? FontWeight.w600 : FontWeight.normal)),
            ]),
          ])),
          const SizedBox(width: 12),
          AnimatedContainer(
            duration: 250.ms,
            width: 28, height: 28,
            decoration: BoxDecoration(
              color: done ? AppTheme.accentAlt : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: done ? AppTheme.accentAlt : AppTheme.border, width: 1.5),
            ),
            child: done ? const Icon(Icons.check_rounded, color: Colors.white, size: 16) : null,
          ),
        ]),
      ),
    ).animate(delay: Duration(milliseconds: 60 * i)).fadeIn().slideY(begin: 0.1);
  }

  void _showAddHabit(BuildContext context, AppProvider prov) {
    final titleCtrl = TextEditingController();
    String selectedIcon = '⚡';

    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(builder: (ctx, ss) => Container(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          decoration: const BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(
                color: AppTheme.border, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 20),
              Text('New Habit', style: GoogleFonts.dmSans(
                fontSize: 20, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
              const SizedBox(height: 16),
              TextField(
                controller: titleCtrl, autofocus: true,
                style: GoogleFonts.dmSans(color: AppTheme.textPrimary),
                decoration: const InputDecoration(
                  hintText: 'Habit name (e.g. Morning Run)',
                  prefixIcon: Icon(Icons.repeat_rounded, color: AppTheme.textMuted)),
              ),
              const SizedBox(height: 20),
              Text('Pick an icon', style: GoogleFonts.dmSans(
                fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8, runSpacing: 8,
                children: _icons.map((ic) => GestureDetector(
                  onTap: () => ss(() => selectedIcon = ic['e']!),
                  child: AnimatedContainer(
                    duration: 150.ms,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: selectedIcon == ic['e'] ? AppTheme.accent.withOpacity(0.2) : AppTheme.card,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: selectedIcon == ic['e'] ? AppTheme.accent : AppTheme.border),
                    ),
                    child: Text(ic['e']!, style: const TextStyle(fontSize: 22)),
                  ),
                )).toList(),
              ),
              const SizedBox(height: 24),
              SizedBox(width: double.infinity, child: ElevatedButton(
                onPressed: () {
                  if (titleCtrl.text.trim().isEmpty) return;
                  final h = prov.createHabit(title: titleCtrl.text.trim(), icon: selectedIcon);
                  prov.addHabit(h);
                  Navigator.pop(ctx);
                },
                child: const Text('Add Habit'),
              )),
            ],
          ),
        ),
      )),
    );
  }
}
