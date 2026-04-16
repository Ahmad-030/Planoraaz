import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});
  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (_, prov, __) {
        final active = prov.goals.where((g) => !g.isCompleted).toList();
        final done = prov.goals.where((g) => g.isCompleted).toList();
        return Scaffold(
          backgroundColor: AppTheme.bg,
          body: NestedScrollView(
            headerSliverBuilder: (_, __) => [
              SliverAppBar(
                backgroundColor: AppTheme.bg,
                pinned: true,
                title: Text('Goals', style: GoogleFonts.dmSans(
                  fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
                bottom: TabBar(
                  controller: _tab,
                  labelColor: AppTheme.accent,
                  unselectedLabelColor: AppTheme.textSecondary,
                  indicatorColor: AppTheme.accent,
                  labelStyle: GoogleFonts.dmSans(fontWeight: FontWeight.w700),
                  tabs: [Tab(text: 'Active (${active.length})'), Tab(text: 'Done (${done.length})')],
                ),
              ),
            ],
            body: TabBarView(
              controller: _tab,
              children: [
                _buildGoalList(active, prov, isActive: true),
                _buildGoalList(done, prov, isActive: false),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showAddGoal(context, prov),
            backgroundColor: AppTheme.accent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: const Icon(Icons.add_rounded, color: Colors.white),
          ),
        );
      },
    );
  }

  Widget _buildGoalList(List<Goal> goals, AppProvider prov, {required bool isActive}) {
    if (goals.isEmpty) {
      return EmptyState(
        emoji: isActive ? '🎯' : '🏆',
        title: isActive ? 'No active goals' : 'No completed goals',
        subtitle: isActive ? 'Add your first life goal!' : 'Complete goals to see them here.',
        actionLabel: isActive ? '+ Add Goal' : null,
        onAction: isActive ? () => _showAddGoal(context, prov) : null,
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: goals.length,
      itemBuilder: (_, i) => _buildGoalCard(goals[i], prov, i),
    );
  }

  Widget _buildGoalCard(Goal goal, AppProvider prov, int i) {
    final color = _goalColor(goal.category);
    final daysLeft = DateTime.parse(goal.deadline).difference(DateTime.now()).inDays;

    return GestureDetector(
      onTap: () => _showGoalDetail(goal, prov),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(goal.category.toUpperCase(),
                    style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
                ),
                const Spacer(),
                if (!goal.isCompleted)
                  Text(daysLeft > 0 ? '$daysLeft days left' : 'Overdue',
                    style: GoogleFonts.dmSans(fontSize: 12,
                      color: daysLeft > 0 ? AppTheme.textSecondary : AppTheme.error)),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    final updated = Goal(
                      id: goal.id, title: goal.title, description: goal.description,
                      category: goal.category, progress: goal.isCompleted ? goal.progress : 1.0,
                      deadline: goal.deadline, milestones: goal.milestones,
                      milestonesDone: goal.milestonesDone,
                      isCompleted: !goal.isCompleted, createdAt: goal.createdAt,
                    );
                    prov.updateGoal(updated);
                  },
                  child: Icon(
                    goal.isCompleted ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                    color: goal.isCompleted ? AppTheme.accentAlt : AppTheme.textMuted, size: 22),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(goal.title, style: GoogleFonts.dmSans(
              fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
            if (goal.description.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(goal.description, style: GoogleFonts.dmSans(fontSize: 13, color: AppTheme.textSecondary),
                maxLines: 2, overflow: TextOverflow.ellipsis),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: goal.progress.clamp(0.0, 1.0),
                      backgroundColor: AppTheme.border,
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                      minHeight: 6,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text('${(goal.progress * 100).round()}%',
                  style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w700, color: color)),
              ],
            ),
          ],
        ),
      ).animate(delay: Duration(milliseconds: 60 * i)).fadeIn().slideY(begin: 0.1),
    );
  }

  Color _goalColor(String cat) {
    switch (cat) {
      case 'career': return AppTheme.accent;
      case 'health': return AppTheme.accentAlt;
      case 'finance': return AppTheme.accentGold;
      case 'learning': return const Color(0xFF60EFFF);
      default: return AppTheme.accentWarm;
    }
  }

  void _showAddGoal(BuildContext context, AppProvider prov) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String category = 'personal';
    DateTime deadline = DateTime.now().add(const Duration(days: 30));

    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, ss) => Container(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            decoration: const BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(
                  color: AppTheme.border, borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 20),
                Text('New Goal', style: GoogleFonts.dmSans(fontSize: 20, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
                const SizedBox(height: 16),
                TextField(controller: titleCtrl, autofocus: true,
                  style: GoogleFonts.dmSans(color: AppTheme.textPrimary),
                  decoration: const InputDecoration(hintText: 'Goal title', prefixIcon: Icon(Icons.flag_outlined, color: AppTheme.textMuted))),
                const SizedBox(height: 12),
                TextField(controller: descCtrl,
                  style: GoogleFonts.dmSans(color: AppTheme.textPrimary),
                  decoration: const InputDecoration(hintText: 'Description (optional)', prefixIcon: Icon(Icons.description_outlined, color: AppTheme.textMuted))),
                const SizedBox(height: 16),
                // Category
                Wrap(
                  spacing: 8, runSpacing: 8,
                  children: ['personal', 'career', 'health', 'finance', 'learning'].map((c) =>
                    GestureDetector(
                      onTap: () => ss(() => category = c),
                      child: CategoryChip(label: c, color: _goalColor(c), selected: category == c),
                    ),
                  ).toList(),
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx, initialDate: deadline,
                      firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 1825)),
                      builder: (c, child) => Theme(
                        data: Theme.of(c).copyWith(colorScheme: const ColorScheme.dark(primary: AppTheme.accent)),
                        child: child!),
                    );
                    if (picked != null) ss(() => deadline = picked);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: AppTheme.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.border)),
                    child: Row(children: [
                      const Icon(Icons.calendar_today_rounded, color: AppTheme.textMuted, size: 16),
                      const SizedBox(width: 10),
                      Text('Deadline: ${DateFormat('MMM d, yyyy').format(deadline)}',
                        style: GoogleFonts.dmSans(color: AppTheme.textSecondary)),
                    ]),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(width: double.infinity, child: ElevatedButton(
                  onPressed: () {
                    if (titleCtrl.text.trim().isEmpty) return;
                    final g = prov.createGoal(
                      title: titleCtrl.text.trim(), description: descCtrl.text.trim(),
                      category: category, deadline: DateFormat('yyyy-MM-dd').format(deadline),
                    );
                    prov.addGoal(g);
                    Navigator.pop(ctx);
                  },
                  child: const Text('Add Goal'),
                )),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showGoalDetail(Goal goal, AppProvider prov) {
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => GoalDetailScreen(goal: goal, prov: prov)));
  }
}

// ─── Goal Detail Screen ───────────────────────────────────────────────────
class GoalDetailScreen extends StatelessWidget {
  final Goal goal;
  final AppProvider prov;

  const GoalDetailScreen({super.key, required this.goal, required this.prov});

  @override
  Widget build(BuildContext context) {
    final color = _goalColor(goal.category);
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        title: Text('Goal Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.error),
            onPressed: () { prov.deleteGoal(goal.id); Navigator.pop(context); },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [color.withOpacity(0.2), color.withOpacity(0.05)]),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(goal.category.toUpperCase(), style: GoogleFonts.dmSans(
                  fontSize: 11, fontWeight: FontWeight.w700, color: color, letterSpacing: 1)),
                const SizedBox(height: 8),
                Text(goal.title, style: GoogleFonts.dmSans(
                  fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
                if (goal.description.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(goal.description, style: GoogleFonts.dmSans(fontSize: 14, color: AppTheme.textSecondary)),
                ],
                const SizedBox(height: 16),
                ProgressRing(percent: goal.progress, radius: 50, color: color,
                  label: '${(goal.progress * 100).round()}%'),
              ],
            ),
          ).animate().fadeIn().slideY(begin: 0.1),
          const SizedBox(height: 24),
          // Progress slider
          Text('Adjust Progress', style: GoogleFonts.dmSans(
            fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
          const SizedBox(height: 8),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: color, thumbColor: color,
              inactiveTrackColor: AppTheme.border,
              overlayColor: color.withOpacity(0.2),
            ),
            child: Slider(
              value: goal.progress,
              onChanged: (v) {
                final updated = Goal(
                  id: goal.id, title: goal.title, description: goal.description,
                  category: goal.category, progress: v, deadline: goal.deadline,
                  milestones: goal.milestones, milestonesDone: goal.milestonesDone,
                  isCompleted: v >= 1.0, createdAt: goal.createdAt,
                );
                prov.updateGoal(updated);
              },
            ),
          ),
          const SizedBox(height: 24),
          // Deadline
          GlowCard(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
                  child: Icon(Icons.calendar_today_rounded, color: color, size: 18),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Deadline', style: GoogleFonts.dmSans(fontSize: 12, color: AppTheme.textSecondary)),
                    Text(DateFormat('MMMM d, yyyy').format(DateTime.parse(goal.deadline)),
                      style: GoogleFonts.dmSans(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                  ],
                ),
              ],
            ),
          ).animate().fadeIn(delay: 200.ms),
        ],
      ),
    );
  }

  Color _goalColor(String cat) {
    switch (cat) {
      case 'career': return AppTheme.accent;
      case 'health': return AppTheme.accentAlt;
      case 'finance': return AppTheme.accentGold;
      case 'learning': return const Color(0xFF60EFFF);
      default: return AppTheme.accentWarm;
    }
  }
}
