import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../theme/app_theme.dart';

// ─── Glowing Container ────────────────────────────────────────────────────
class GlowCard extends StatelessWidget {
  final Widget child;
  final Color? glowColor;
  final EdgeInsets? padding;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;

  const GlowCard({super.key, required this.child, this.glowColor, this.padding, this.borderRadius, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: padding ?? const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.card,
          borderRadius: borderRadius ?? BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border),
          boxShadow: glowColor != null ? [
            BoxShadow(color: (glowColor ?? AppTheme.accent).withOpacity(0.15), blurRadius: 20, spreadRadius: 0),
          ] : null,
        ),
        child: child,
      ),
    );
  }
}

// ─── Section Header ───────────────────────────────────────────────────────
class SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const SectionHeader({super.key, required this.title, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: GoogleFonts.dmSans(
          fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
        if (action != null)
          GestureDetector(
            onTap: onAction,
            child: Text(action!, style: GoogleFonts.dmSans(
              fontSize: 13, color: AppTheme.accent, fontWeight: FontWeight.w600)),
          ),
      ],
    );
  }
}

// ─── Category Chip ────────────────────────────────────────────────────────
class CategoryChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback? onTap;

  const CategoryChip({super.key, required this.label, required this.color, this.selected = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.2) : AppTheme.cardAlt,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? color : AppTheme.border),
        ),
        child: Text(label, style: GoogleFonts.dmSans(
          fontSize: 12, fontWeight: FontWeight.w600,
          color: selected ? color : AppTheme.textSecondary)),
      ),
    );
  }
}

// ─── Progress Ring ────────────────────────────────────────────────────────
class ProgressRing extends StatelessWidget {
  final double percent;
  final double radius;
  final Color color;
  final String? label;

  const ProgressRing({super.key, required this.percent, this.radius = 60, this.color = AppTheme.accent, this.label});

  @override
  Widget build(BuildContext context) {
    return CircularPercentIndicator(
      radius: radius,
      lineWidth: 8,
      percent: percent.clamp(0.0, 1.0),
      backgroundColor: AppTheme.border,
      progressColor: color,
      circularStrokeCap: CircularStrokeCap.round,
      center: label != null
          ? Text(label!, style: GoogleFonts.dmSans(
              fontSize: radius * 0.28, fontWeight: FontWeight.w700, color: AppTheme.textPrimary))
          : null,
    );
  }
}

// ─── Stat Card ────────────────────────────────────────────────────────────
class StatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  const StatCard({super.key, required this.value, required this.label, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 12),
          Text(value, style: GoogleFonts.dmSans(
            fontSize: 24, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
          const SizedBox(height: 2),
          Text(label, style: GoogleFonts.dmSans(fontSize: 12, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }
}

// ─── Empty State ──────────────────────────────────────────────────────────
class EmptyState extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyState({super.key, required this.emoji, required this.title, required this.subtitle, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          Text(title, style: GoogleFonts.dmSans(
            fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
          const SizedBox(height: 8),
          Text(subtitle, textAlign: TextAlign.center, style: GoogleFonts.dmSans(
            fontSize: 14, color: AppTheme.textSecondary)),
          if (actionLabel != null) ...[
            const SizedBox(height: 24),
            ElevatedButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1),
    );
  }
}

// ─── Category color/icon helpers ─────────────────────────────────────────
Color categoryColor(String cat) {
  switch (cat) {
    case 'focus': return AppTheme.accent;
    case 'work': return const Color(0xFF00D4AA);
    case 'rest': return const Color(0xFF9C5FFF);
    case 'study': return const Color(0xFFFFB347);
    case 'personal': return const Color(0xFFFF6B6B);
    default: return AppTheme.accent;
  }
}

IconData categoryIcon(String cat) {
  switch (cat) {
    case 'focus': return Icons.center_focus_strong_rounded;
    case 'work': return Icons.work_rounded;
    case 'rest': return Icons.self_improvement_rounded;
    case 'study': return Icons.school_rounded;
    case 'personal': return Icons.person_rounded;
    default: return Icons.circle;
  }
}

// ─── Mood helpers ──────────────────────────────────────────────────────────
String moodEmoji(String mood) {
  switch (mood) {
    case 'happy': return '😄';
    case 'sad': return '😔';
    case 'energized': return '⚡';
    case 'tired': return '😴';
    default: return '😐';
  }
}
