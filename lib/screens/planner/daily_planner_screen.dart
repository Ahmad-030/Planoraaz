import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'add_task_sheet.dart';

class DailyPlannerScreen extends StatefulWidget {
  const DailyPlannerScreen({super.key});

  @override
  State<DailyPlannerScreen> createState() => _DailyPlannerScreenState();
}

class _DailyPlannerScreenState extends State<DailyPlannerScreen> {
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, prov, _) {
        final tasks = prov.tasksForDate(_selectedDate);
        final taskMap = {for (final t in tasks) t.hour: t};

        return Scaffold(
          backgroundColor: AppTheme.bg,
          body: CustomScrollView(
            slivers: [
              // Header
              SliverAppBar(
                backgroundColor: AppTheme.bg,
                pinned: true,
                expandedHeight: 120,
                flexibleSpace: FlexibleSpaceBar(
                  background: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 52, 24, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Daily Planner', style: GoogleFonts.dmSans(
                          fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
                        const SizedBox(height: 4),
                        Text(DateFormat('EEEE, MMMM d').format(_selectedDate),
                          style: GoogleFonts.dmSans(fontSize: 13, color: AppTheme.accent)),
                      ],
                    ),
                  ),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.copy_all_rounded, color: AppTheme.textSecondary),
                    tooltip: 'Copy to tomorrow',
                    onPressed: () => _copyToTomorrow(context, prov),
                  ),
                  IconButton(
                    icon: const Icon(Icons.calendar_month_rounded, color: AppTheme.textSecondary),
                    onPressed: () => _pickDate(context),
                  ),
                ],
              ),

              // Date Carousel
              SliverToBoxAdapter(child: _buildDateCarousel()),

              // Hour grid
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) {
                      final hour = i;
                      final task = taskMap[hour];
                      return _buildHourRow(hour, task, prov).animate(
                        delay: Duration(milliseconds: 10 * i)).fadeIn(duration: 200.ms);
                    },
                    childCount: 24,
                  ),
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _addTask(context, hour: DateTime.now().hour),
            backgroundColor: AppTheme.accent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            label: Text('Add Task', style: GoogleFonts.dmSans(fontWeight: FontWeight.w700, color: Colors.white)),
            icon: const Icon(Icons.add_rounded, color: Colors.white),
          ),
        );
      },
    );
  }

  Widget _buildDateCarousel() {
    return SizedBox(
      height: 72,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
        itemCount: 14,
        itemBuilder: (_, i) {
          final date = DateTime.now().subtract(const Duration(days: 3)).add(Duration(days: i));
          final isSelected = _isSameDay(date, _selectedDate);
          final isToday = _isSameDay(date, DateTime.now());
          return GestureDetector(
            onTap: () => setState(() => _selectedDate = date),
            child: AnimatedContainer(
              duration: 200.ms,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.accent : AppTheme.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isToday && !isSelected ? AppTheme.accent : AppTheme.border),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(DateFormat('EEE').format(date).toUpperCase(),
                    style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.white70 : AppTheme.textSecondary)),
                  const SizedBox(height: 2),
                  Text('${date.day}', style: GoogleFonts.dmSans(
                    fontSize: 16, fontWeight: FontWeight.w800,
                    color: isSelected ? Colors.white : isToday ? AppTheme.accent : AppTheme.textPrimary)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHourRow(int hour, HourTask? task, AppProvider prov) {
    final isNow = DateTime.now().hour == hour && _isSameDay(_selectedDate, DateTime.now());
    final color = task != null ? categoryColor(task.category) : AppTheme.textMuted;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Time label
          SizedBox(
            width: 52,
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                '${hour.toString().padLeft(2,'0')}:00',
                style: GoogleFonts.dmSans(
                  fontSize: 12, fontWeight: FontWeight.w600,
                  color: isNow ? AppTheme.accent : AppTheme.textMuted),
              ),
            ),
          ),
          // Line + dot
          Column(
            children: [
              const SizedBox(height: 16),
              Container(
                width: 10, height: 10,
                decoration: BoxDecoration(
                  color: isNow ? AppTheme.accent : task != null ? color : AppTheme.border,
                  shape: BoxShape.circle,
                ),
              ),
              if (hour < 23)
                Expanded(
                  child: Container(
                    width: 1.5,
                    color: isNow ? AppTheme.accent.withOpacity(0.3) : AppTheme.border,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          // Task or empty slot
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: task != null
                  ? _buildTaskBlock(task, color, prov)
                  : _buildEmptySlot(hour),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskBlock(HourTask task, Color color, AppProvider prov) {
    return GestureDetector(
      onTap: () => prov.toggleTaskDone(task.id),
      onLongPress: () => _showTaskOptions(task, prov),
      child: AnimatedContainer(
        duration: 200.ms,
        margin: const EdgeInsets.only(top: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: task.isDone ? AppTheme.cardAlt : color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: task.isDone ? AppTheme.border : color.withOpacity(0.4)),
        ),
        child: Row(
          children: [
            Container(
              width: 28, height: 28,
              decoration: BoxDecoration(
                color: task.isDone ? AppTheme.border : color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(categoryIcon(task.category), size: 14,
                color: task.isDone ? AppTheme.textMuted : color),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(task.title, style: GoogleFonts.dmSans(
                    fontSize: 13, fontWeight: FontWeight.w600,
                    color: task.isDone ? AppTheme.textMuted : AppTheme.textPrimary,
                    decoration: task.isDone ? TextDecoration.lineThrough : null)),
                  if (task.note != null && task.note!.isNotEmpty)
                    Text(task.note!, style: GoogleFonts.dmSans(fontSize: 11, color: AppTheme.textMuted)),
                ],
              ),
            ),
            if (task.isDone)
              const Icon(Icons.check_circle_rounded, color: AppTheme.accentAlt, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptySlot(int hour) {
    return GestureDetector(
      onTap: () => _addTask(context, hour: hour),
      child: Container(
        margin: const EdgeInsets.only(top: 4),
        height: 40,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppTheme.border.withOpacity(0.4), style: BorderStyle.solid),
        ),
        child: Center(
          child: Text('+ Add task', style: GoogleFonts.dmSans(
            fontSize: 12, color: AppTheme.textMuted)),
        ),
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  void _addTask(BuildContext context, {int? hour}) {
    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (_) => AddTaskSheet(selectedDate: _selectedDate, prefilledHour: hour),
    );
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context, initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(colorScheme: const ColorScheme.dark(primary: AppTheme.accent)),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _copyToTomorrow(BuildContext context, AppProvider prov) async {
    final tomorrow = _selectedDate.add(const Duration(days: 1));
    await prov.copyTasksToDate(_selectedDate, tomorrow);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Tasks copied to ${DateFormat('MMM d').format(tomorrow)}'),
          backgroundColor: AppTheme.card,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))));
    }
  }

  void _showTaskOptions(HourTask task, AppProvider prov) {
    showModalBottomSheet(
      context: context, backgroundColor: AppTheme.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded, color: AppTheme.error),
              title: Text('Delete Task', style: GoogleFonts.dmSans(color: AppTheme.error)),
              onTap: () {
                prov.deleteTask(task.id);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
