import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../planner/add_task_sheet.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, prov, _) {
        final now = DateTime.now();
        final tasks = prov.tasksForDate(now);
        final done = tasks.where((t) => t.isDone).length;
        final progress = prov.todayProgress;
        final name = prov.profile.name.isNotEmpty ? prov.profile.name : 'there';
        final hour = now.hour;
        final greeting = hour < 12 ? 'Good Morning' : hour < 17 ? 'Good Afternoon' : 'Good Evening';

        return Scaffold(
          backgroundColor: AppTheme.bg,
          body: CustomScrollView(
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(24, 56, 24, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(greeting, style: GoogleFonts.dmSans(
                                fontSize: 14, color: AppTheme.accent, fontWeight: FontWeight.w600)),
                              Text('$name 👋', style: GoogleFonts.dmSans(
                                fontSize: 26, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
                            ],
                          ),
                          GestureDetector(
                            onTap: () => _showTodaySummary(context, prov),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppTheme.card,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppTheme.border),
                              ),
                              child: const Icon(Icons.insights_rounded, color: AppTheme.accent, size: 22),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(DateFormat('EEEE, MMMM d').format(now),
                        style: GoogleFonts.dmSans(fontSize: 13, color: AppTheme.textSecondary)),
                    ],
                  ).animate().fadeIn(duration: 500.ms),
                ),
              ),

              // Progress Card
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: _buildProgressCard(progress, done, tasks.length, context, prov),
                ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 24)),

              // Quick Stats
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      SectionHeader(title: 'Quick Stats'),
                      const SizedBox(height: 12),
                      GridView.count(
                        shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2, childAspectRatio: 1.1,
                        mainAxisSpacing: 12, crossAxisSpacing: 12,
                        children: [
                          StatCard(value: '${prov.habits.length}', label: 'Active Habits',
                            icon: Icons.repeat_rounded, color: AppTheme.accentAlt),
                          StatCard(value: '${prov.goals.where((g) => !g.isCompleted).length}',
                            label: 'Active Goals', icon: Icons.flag_rounded, color: AppTheme.accentGold),
                          StatCard(value: '${prov.longestHabitStreak}', label: 'Best Streak',
                            icon: Icons.local_fire_department_rounded, color: AppTheme.accentWarm),
                          StatCard(value: '${prov.totalTasksAllTime}', label: 'Tasks Done',
                            icon: Icons.check_circle_rounded, color: AppTheme.accent),
                        ],
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 200.ms),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 24)),

              // Today's Tasks
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: SectionHeader(
                    title: "Today's Schedule",
                    action: 'Add Task',
                    onAction: () => _addTask(context),
                  ),
                ).animate().fadeIn(delay: 300.ms),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 12)),

              if (tasks.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: EmptyState(
                      emoji: '📅',
                      title: 'No tasks yet',
                      subtitle: 'Start planning your day!',
                      actionLabel: '+ Add First Task',
                      onAction: () => _addTask(context),
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) {
                      final task = tasks[i];
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                        child: _buildTaskTile(task, prov),
                      ).animate(delay: Duration(milliseconds: 50 * i)).fadeIn().slideX(begin: 0.05);
                    },
                    childCount: tasks.take(5).length,
                  ),
                ),

              // Habits Today
              SliverToBoxAdapter(child: _buildHabitsSection(prov).animate().fadeIn(delay: 400.ms)),

              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _addTask(context),
            backgroundColor: AppTheme.accent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
          ),
        );
      },
    );
  }

  Widget _buildProgressCard(int progress, int done, int total, BuildContext context, AppProvider prov) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppTheme.accentGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppTheme.accent.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Today's Progress", style: GoogleFonts.dmSans(
                  fontSize: 13, color: Colors.white70, fontWeight: FontWeight.w500)),
                const SizedBox(height: 6),
                Text('$done of $total tasks done', style: GoogleFonts.dmSans(
                  fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress / 100,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Text('$progress%', style: GoogleFonts.dmSans(
            fontSize: 42, fontWeight: FontWeight.w800, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildTaskTile(task, AppProvider prov) {
    final color = categoryColor(task.category);
    return GestureDetector(
      onTap: () => prov.toggleTaskDone(task.id),
      child: AnimatedContainer(
        duration: 200.ms,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: task.isDone ? AppTheme.cardAlt : AppTheme.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: task.isDone ? AppTheme.border : color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: task.isDone ? AppTheme.border : color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  '${task.hour.toString().padLeft(2,'0')}:00',
                  style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w700,
                    color: task.isDone ? AppTheme.textMuted : color),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(task.title, style: GoogleFonts.dmSans(
                fontSize: 14, fontWeight: FontWeight.w600,
                color: task.isDone ? AppTheme.textMuted : AppTheme.textPrimary,
                decoration: task.isDone ? TextDecoration.lineThrough : null),
              ),
            ),
            AnimatedContainer(
              duration: 200.ms,
              width: 22, height: 22,
              decoration: BoxDecoration(
                color: task.isDone ? color : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: task.isDone ? color : AppTheme.border, width: 1.5),
              ),
              child: task.isDone ? const Icon(Icons.check_rounded, color: Colors.white, size: 14) : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHabitsSection(AppProvider prov) {
    if (prov.habits.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 8),
          SectionHeader(title: "Habits Today"),
          const SizedBox(height: 12),
          ...prov.habits.take(4).map((h) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GestureDetector(
              onTap: () => prov.toggleHabitToday(h.id),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppTheme.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: h.isDoneToday() ? AppTheme.accentAlt.withOpacity(0.5) : AppTheme.border),
                ),
                child: Row(
                  children: [
                    Text(h.icon, style: const TextStyle(fontSize: 22)),
                    const SizedBox(width: 12),
                    Expanded(child: Text(h.title, style: GoogleFonts.dmSans(
                      fontSize: 14, fontWeight: FontWeight.w600,
                      color: h.isDoneToday() ? AppTheme.textMuted : AppTheme.textPrimary,
                      decoration: h.isDoneToday() ? TextDecoration.lineThrough : null))),
                    if (h.streak > 0) Row(children: [
                      const Icon(Icons.local_fire_department_rounded, color: AppTheme.accentWarm, size: 14),
                      const SizedBox(width: 2),
                      Text('${h.streak}', style: GoogleFonts.dmSans(
                        fontSize: 12, color: AppTheme.accentWarm, fontWeight: FontWeight.w700)),
                      const SizedBox(width: 8),
                    ]),
                    AnimatedContainer(
                      duration: 200.ms,
                      width: 22, height: 22,
                      decoration: BoxDecoration(
                        color: h.isDoneToday() ? AppTheme.accentAlt : Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: h.isDoneToday() ? AppTheme.accentAlt : AppTheme.border, width: 1.5),
                      ),
                      child: h.isDoneToday() ? const Icon(Icons.check_rounded, color: Colors.white, size: 14) : null,
                    ),
                  ],
                ),
              ),
            ),
          )).toList(),
        ],
      ),
    );
  }

  void _addTask(BuildContext context) {
    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (_) => const AddTaskSheet(),
    );
  }

  void _showTodaySummary(BuildContext context, AppProvider prov) {
    Navigator.pushNamed(context, '/today_summary');
  }
}
