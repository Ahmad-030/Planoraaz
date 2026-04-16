import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../journal/journal_screen.dart';

class TodaySummaryScreen extends StatelessWidget {
  const TodaySummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(builder: (_, prov, __) {
      final now = DateTime.now();
      final tasks = prov.tasksForDate(now);
      final done = tasks.where((t) => t.isDone).toList();
      final missed = tasks.where((t) => !t.isDone).toList();
      final habitsToday = prov.habits;
      final habitsDone = habitsToday.where((h) => h.isDoneToday()).toList();
      final progress = prov.todayProgress;
      final score = _calcScore(progress, habitsDone.length, habitsToday.length);
      final journalEntry = prov.journalForDate(now);

      return Scaffold(
        backgroundColor: AppTheme.bg,
        appBar: AppBar(
          title: Text('Today\'s Summary', style: GoogleFonts.dmSans(
            fontSize: 20, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Date header
            Text(DateFormat('EEEE, MMMM d').format(now),
              style: GoogleFonts.dmSans(fontSize: 14, color: AppTheme.textSecondary),
            ).animate().fadeIn(),

            const SizedBox(height: 20),

            // Score card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _scoreGradient(score),
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [BoxShadow(
                  color: _scoreGradient(score).first.withOpacity(0.3),
                  blurRadius: 20, offset: const Offset(0, 8))],
              ),
              child: Column(
                children: [
                  Text(_scoreEmoji(score), style: const TextStyle(fontSize: 56))
                    .animate().scale(delay: 300.ms, duration: 600.ms, curve: Curves.elasticOut),
                  const SizedBox(height: 12),
                  Text('$score', style: GoogleFonts.dmSans(
                    fontSize: 52, fontWeight: FontWeight.w900, color: Colors.white))
                    .animate().fadeIn(delay: 400.ms),
                  Text('Productivity Score', style: GoogleFonts.dmSans(
                    fontSize: 14, color: Colors.white70, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 16),
                  Text(_scoreMessage(score), textAlign: TextAlign.center,
                    style: GoogleFonts.dmSans(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w600)),
                ],
              ),
            ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),

            const SizedBox(height: 24),

            // Stats row
            Row(children: [
              _summaryTile('${done.length}', 'Completed', Icons.check_circle_rounded, AppTheme.accentAlt),
              const SizedBox(width: 12),
              _summaryTile('${missed.length}', 'Missed', Icons.cancel_rounded, AppTheme.accentWarm),
              const SizedBox(width: 12),
              _summaryTile('${habitsDone.length}/${habitsToday.length}', 'Habits', Icons.repeat_rounded, AppTheme.accent),
            ]).animate().fadeIn(delay: 200.ms),

            const SizedBox(height: 24),

            // Completed tasks
            if (done.isNotEmpty) ...[
              SectionHeader(title: '✅ Completed (${done.length})'),
              const SizedBox(height: 10),
              ...done.map((t) => _taskRow(t.title, true, categoryColor(t.category))),
              const SizedBox(height: 20),
            ],

            // Missed tasks
            if (missed.isNotEmpty) ...[
              SectionHeader(title: '❌ Missed (${missed.length})'),
              const SizedBox(height: 10),
              ...missed.map((t) => _taskRow(t.title, false, AppTheme.textMuted)),
              const SizedBox(height: 20),
            ],

            // Habits done
            if (habitsDone.isNotEmpty) ...[
              SectionHeader(title: '🔁 Habits Done Today'),
              const SizedBox(height: 10),
              ...habitsDone.map((h) => _habitRow(h.icon, h.title, h.streak)),
              const SizedBox(height: 20),
            ],

            // Reflection prompt
            GlowCard(
              glowColor: AppTheme.accent,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Text('📓', style: TextStyle(fontSize: 20)),
                    const SizedBox(width: 8),
                    Text('Daily Reflection', style: GoogleFonts.dmSans(
                      fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                  ]),
                  const SizedBox(height: 8),
                  Text(
                    journalEntry != null
                        ? '✅ You\'ve already written today\'s entry.'
                        : 'End your day with a reflection. How did it go?',
                    style: GoogleFonts.dmSans(fontSize: 13, color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => JournalEditorScreen(
                          existing: journalEntry, prov: prov))),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: journalEntry != null ? AppTheme.cardAlt : AppTheme.accent),
                      child: Text(
                        journalEntry != null ? 'View Entry' : 'Write Reflection',
                        style: GoogleFonts.dmSans(fontWeight: FontWeight.w700,
                          color: journalEntry != null ? AppTheme.textSecondary : Colors.white)),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 350.ms),

            const SizedBox(height: 32),
          ],
        ),
      );
    });
  }

  Widget _summaryTile(String val, String label, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Text(val, style: GoogleFonts.dmSans(
              fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
            Text(label, style: GoogleFonts.dmSans(fontSize: 11, color: AppTheme.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _taskRow(String title, bool done, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.card, borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.border)),
      child: Row(children: [
        Icon(done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
          color: color, size: 16),
        const SizedBox(width: 10),
        Expanded(child: Text(title, style: GoogleFonts.dmSans(
          fontSize: 13, color: done ? AppTheme.textSecondary : AppTheme.textMuted,
          decoration: done ? TextDecoration.lineThrough : null))),
      ]),
    );
  }

  Widget _habitRow(String emoji, String title, int streak) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.card, borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.accentAlt.withOpacity(0.3))),
      child: Row(children: [
        Text(emoji, style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 10),
        Expanded(child: Text(title, style: GoogleFonts.dmSans(fontSize: 13, color: AppTheme.textPrimary))),
        if (streak > 0) Row(children: [
          const Icon(Icons.local_fire_department_rounded, color: AppTheme.accentWarm, size: 14),
          const SizedBox(width: 2),
          Text('$streak', style: GoogleFonts.dmSans(
            fontSize: 12, color: AppTheme.accentWarm, fontWeight: FontWeight.w700)),
        ]),
      ]),
    );
  }

  int _calcScore(int taskProgress, int habitsDone, int habitsTotal) {
    final taskScore = taskProgress * 0.7;
    final habitScore = habitsTotal > 0 ? (habitsDone / habitsTotal) * 30 : 30;
    return (taskScore + habitScore).round().clamp(0, 100);
  }

  String _scoreEmoji(int score) {
    if (score >= 90) return '🏆';
    if (score >= 70) return '🌟';
    if (score >= 50) return '💪';
    if (score >= 30) return '📈';
    return '🌱';
  }

  String _scoreMessage(int score) {
    if (score >= 90) return 'Outstanding! You crushed it today!';
    if (score >= 70) return 'Great work! Keep the momentum going.';
    if (score >= 50) return 'Solid progress. Tomorrow, even better.';
    if (score >= 30) return 'Every step counts. Keep going!';
    return 'Small steps build big habits. Start fresh tomorrow.';
  }

  List<Color> _scoreGradient(int score) {
    if (score >= 70) return [AppTheme.accentAlt, const Color(0xFF00A896)];
    if (score >= 40) return [AppTheme.accent, const Color(0xFF9C5FFF)];
    return [AppTheme.accentWarm, const Color(0xFFFF8E53)];
  }
}
