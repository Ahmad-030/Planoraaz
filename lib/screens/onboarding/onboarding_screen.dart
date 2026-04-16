import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _ctrl = PageController();
  int _page = 0;

  final List<_OnboardPage> _pages = const [
    _OnboardPage(
      emoji: '🔒',
      gradient: [Color(0xFF6C63FF), Color(0xFF9C5FFF)],
      title: 'Fully Private',
      subtitle: 'Your data never leaves your device.\nNo internet. No tracking. No accounts.',
      badge: 'Zero Permissions',
    ),
    _OnboardPage(
      emoji: '⏰',
      gradient: [Color(0xFF00D4AA), Color(0xFF00A896)],
      title: 'Design Your Time',
      subtitle: 'Plan every hour of your day with a powerful visual block system.',
      badge: 'Hour-by-Hour Planner',
    ),
    _OnboardPage(
      emoji: '🎯',
      gradient: [Color(0xFFFFB347), Color(0xFFFF8E53)],
      title: 'Build Real Habits',
      subtitle: 'Track habits, grow streaks, and achieve the goals that matter.',
      badge: 'Streak System',
    ),
    _OnboardPage(
      emoji: '📊',
      gradient: [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
      title: 'See Your Progress',
      subtitle: 'Get deep insights into your productivity, patterns, and performance.',
      badge: 'Smart Analytics',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Skip
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: TextButton(
                  onPressed: _skip,
                  child: Text('Skip', style: GoogleFonts.dmSans(color: AppTheme.textSecondary)),
                ),
              ),
            ),
            // Pages
            Expanded(
              child: PageView.builder(
                controller: _ctrl,
                onPageChanged: (i) => setState(() => _page = i),
                itemCount: _pages.length,
                itemBuilder: (_, i) => _buildPage(_pages[i]),
              ),
            ),
            // Dots
            _buildDots(),
            const SizedBox(height: 24),
            // Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _next,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    backgroundColor: AppTheme.accent,
                  ),
                  child: Text(
                    _page == _pages.length - 1 ? "Let's Begin →" : "Next →",
                    style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(_OnboardPage page) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icon circle
          Container(
            width: 140, height: 140,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: page.gradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(40),
              boxShadow: [BoxShadow(
                color: page.gradient.first.withOpacity(0.4),
                blurRadius: 40, spreadRadius: 0,
              )],
            ),
            child: Center(child: Text(page.emoji, style: const TextStyle(fontSize: 60))),
          ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
          const SizedBox(height: 32),
          // Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: page.gradient.first.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: page.gradient.first.withOpacity(0.4)),
            ),
            child: Text(page.badge, style: GoogleFonts.dmSans(
              fontSize: 12, fontWeight: FontWeight.w600, color: page.gradient.first)),
          ).animate().fadeIn(delay: 200.ms),
          const SizedBox(height: 16),
          Text(page.title, textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(fontSize: 30, fontWeight: FontWeight.w800, color: AppTheme.textPrimary),
          ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2),
          const SizedBox(height: 12),
          Text(page.subtitle, textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(fontSize: 16, color: AppTheme.textSecondary, height: 1.6),
          ).animate().fadeIn(delay: 400.ms),
        ],
      ),
    );
  }

  Widget _buildDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_pages.length, (i) =>
        AnimatedContainer(
          duration: 300.ms,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: _page == i ? 24 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: _page == i ? AppTheme.accent : AppTheme.textMuted,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
  }

  void _next() {
    if (_page < _pages.length - 1) {
      _ctrl.nextPage(duration: 400.ms, curve: Curves.easeInOut);
    } else {
      _skip();
    }
  }

  void _skip() => Navigator.pushReplacementNamed(context, '/setup');
}

class _OnboardPage {
  final String emoji;
  final List<Color> gradient;
  final String title;
  final String subtitle;
  final String badge;
  const _OnboardPage({
    required this.emoji, required this.gradient, required this.title,
    required this.subtitle, required this.badge,
  });
}
