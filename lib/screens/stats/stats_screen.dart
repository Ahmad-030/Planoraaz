import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (_, prov, __) {
        final weekly = prov.weeklyStats;
        final habitsDoneToday = prov.habits.where((h) => h.isDoneToday()).length;

        return Scaffold(
          backgroundColor: AppTheme.bg,
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                backgroundColor: AppTheme.bg,
                pinned: true,
                title: Text('Statistics', style: GoogleFonts.dmSans(
                  fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([

                    // Quick stats row 1
                    Row(children: [
                      Expanded(child: StatCard(
                        value: '${prov.todayProgress}%',
                        label: 'Today Progress',
                        icon: Icons.today_rounded,
                        color: AppTheme.accent,
                      )),
                      const SizedBox(width: 12),
                      Expanded(child: StatCard(
                        value: '$habitsDoneToday/${prov.habits.length}',
                        label: 'Habits Today',
                        icon: Icons.repeat_rounded,
                        color: AppTheme.accentAlt,
                      )),
                    ]).animate().fadeIn(delay: 100.ms),
                    const SizedBox(height: 12),

                    // Quick stats row 2
                    Row(children: [
                      Expanded(child: StatCard(
                        value: '${prov.longestHabitStreak}',
                        label: 'Best Streak 🔥',
                        icon: Icons.local_fire_department_rounded,
                        color: AppTheme.accentWarm,
                      )),
                      const SizedBox(width: 12),
                      Expanded(child: StatCard(
                        value: '${prov.totalTasksAllTime}',
                        label: 'All-Time Done',
                        icon: Icons.check_circle_rounded,
                        color: AppTheme.accentGold,
                      )),
                    ]).animate().fadeIn(delay: 150.ms),

                    const SizedBox(height: 28),

                    // Weekly bar chart
                    SectionHeader(title: '7-Day Task Completion'),
                    const SizedBox(height: 14),
                    GlowCard(
                      glowColor: AppTheme.accent,
                      padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
                      child: SizedBox(
                        height: 200,
                        child: BarChart(
                          BarChartData(
                            alignment: BarChartAlignment.spaceAround,
                            maxY: _maxY(weekly),
                            barTouchData: BarTouchData(
                              enabled: true,
                              touchTooltipData: BarTouchTooltipData(
                                // tooltipBgColor: AppTheme.cardAlt,
                                getTooltipItem: (group, _, rod, __) => BarTooltipItem(
                                  '${rod.toY.toInt()} done',
                                  GoogleFonts.dmSans(color: AppTheme.accent, fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                            titlesData: FlTitlesData(
                              bottomTitles: AxisTitles(sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (v, _) {
                                  final idx = v.toInt();
                                  if (idx < 0 || idx >= weekly.length) return const SizedBox();
                                  final day = weekly[idx]['day'] as DateTime;
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(DateFormat('E').format(day),
                                      style: GoogleFonts.dmSans(fontSize: 11, color: AppTheme.textMuted)),
                                  );
                                },
                              )),
                              leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            ),
                            gridData: FlGridData(
                              show: true,
                              getDrawingHorizontalLine: (_) =>
                                  FlLine(color: AppTheme.border, strokeWidth: 1),
                              drawVerticalLine: false,
                            ),
                            borderData: FlBorderData(show: false),
                            barGroups: List.generate(weekly.length, (i) {
                              final d = weekly[i];
                              final total = (d['total'] as int).toDouble();
                              final done = (d['done'] as int).toDouble();
                              return BarChartGroupData(x: i, barRods: [
                                BarChartRodData(
                                  toY: done,
                                  color: AppTheme.accent,
                                  width: 24,
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                                  backDrawRodData: BackgroundBarChartRodData(
                                    show: true,
                                    toY: _maxY(weekly),
                                    color: AppTheme.border.withOpacity(0.3),
                                  ),
                                ),
                              ]);
                            }),
                          ),
                        ),
                      ),
                    ).animate().fadeIn(delay: 200.ms),

                    const SizedBox(height: 28),

                    // Weekly completion rate line
                    SectionHeader(title: 'Completion Rate (%)'),
                    const SizedBox(height: 14),
                    GlowCard(
                      glowColor: AppTheme.accentAlt,
                      padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
                      child: SizedBox(
                        height: 160,
                        child: LineChart(
                          LineChartData(
                            minY: 0, maxY: 100,
                            gridData: FlGridData(
                              show: true,
                              getDrawingHorizontalLine: (_) => FlLine(color: AppTheme.border, strokeWidth: 1),
                              drawVerticalLine: false,
                            ),
                            borderData: FlBorderData(show: false),
                            titlesData: FlTitlesData(
                              bottomTitles: AxisTitles(sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (v, _) {
                                  final idx = v.toInt();
                                  if (idx < 0 || idx >= weekly.length) return const SizedBox();
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(DateFormat('E').format(weekly[idx]['day'] as DateTime),
                                      style: GoogleFonts.dmSans(fontSize: 10, color: AppTheme.textMuted)),
                                  );
                                },
                              )),
                              leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            ),
                            lineBarsData: [
                              LineChartBarData(
                                spots: List.generate(weekly.length, (i) {
                                  final rate = (weekly[i]['rate'] as double) * 100;
                                  return FlSpot(i.toDouble(), rate);
                                }),
                                isCurved: true,
                                color: AppTheme.accentAlt,
                                barWidth: 2.5,
                                dotData: FlDotData(
                                  show: true,
                                  getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                                    radius: 4, color: AppTheme.accentAlt,
                                    strokeWidth: 2, strokeColor: AppTheme.bg),
                                ),
                                belowBarData: BarAreaData(
                                  show: true,
                                  gradient: LinearGradient(
                                    colors: [AppTheme.accentAlt.withOpacity(0.3), Colors.transparent],
                                    begin: Alignment.topCenter, end: Alignment.bottomCenter,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ).animate().fadeIn(delay: 250.ms),

                    const SizedBox(height: 28),

                    // Habit Streaks
                    if (prov.habits.isNotEmpty) ...[
                      SectionHeader(title: 'Habit Streaks'),
                      const SizedBox(height: 12),
                      ...List.generate(prov.habits.length, (i) {
                        final h = prov.habits[i];
                        final streakPct = h.streak > 0 ? (h.streak / 30).clamp(0.0, 1.0) : 0.0;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppTheme.card,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppTheme.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Text(h.icon, style: const TextStyle(fontSize: 20)),
                                const SizedBox(width: 10),
                                Expanded(child: Text(h.title, style: GoogleFonts.dmSans(
                                  fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary))),
                                const Icon(Icons.local_fire_department_rounded,
                                  color: AppTheme.accentWarm, size: 16),
                                const SizedBox(width: 4),
                                Text('${h.streak}d', style: GoogleFonts.dmSans(
                                  fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.accentWarm)),
                              ]),
                              const SizedBox(height: 10),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: streakPct,
                                  backgroundColor: AppTheme.border,
                                  valueColor: const AlwaysStoppedAnimation(AppTheme.accentWarm),
                                  minHeight: 4,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text('${h.streak} / 30 day streak goal',
                                style: GoogleFonts.dmSans(fontSize: 11, color: AppTheme.textMuted)),
                            ],
                          ),
                        ).animate(delay: Duration(milliseconds: 60 * i)).fadeIn().slideX(begin: 0.05);
                      }),
                    ],

                    const SizedBox(height: 28),

                    // Goals progress
                    if (prov.goals.isNotEmpty) ...[
                      SectionHeader(title: 'Goals Progress'),
                      const SizedBox(height: 12),
                      ...List.generate(prov.goals.length, (i) {
                        final g = prov.goals[i];
                        final color = _goalColor(g.category);
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppTheme.card,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppTheme.border),
                          ),
                          child: Row(children: [
                            Container(
                              width: 8, height: 48,
                              decoration: BoxDecoration(
                                color: color, borderRadius: BorderRadius.circular(4)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(g.title, style: GoogleFonts.dmSans(
                                    fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                                    maxLines: 1, overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 6),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: g.progress.clamp(0.0, 1.0),
                                      backgroundColor: AppTheme.border,
                                      valueColor: AlwaysStoppedAnimation(color),
                                      minHeight: 5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text('${(g.progress * 100).round()}%',
                              style: GoogleFonts.dmSans(
                                fontSize: 14, fontWeight: FontWeight.w700, color: color)),
                          ]),
                        ).animate(delay: Duration(milliseconds: 60 * i)).fadeIn();
                      }),
                    ],

                  ]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  double _maxY(List<Map<String, dynamic>> weekly) {
    final max = weekly.map((d) => d['total'] as int).fold(0, (a, b) => a > b ? a : b);
    return (max < 5 ? 5 : max + 1).toDouble();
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
