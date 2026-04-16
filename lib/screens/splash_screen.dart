import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lottie/lottie.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final provider = context.read<AppProvider>();
    await provider.load();
    await Future.delayed(const Duration(milliseconds: 2800));
    if (!mounted) return;
    final profile = provider.profile;
    if (!profile.onboardingDone) {
      Navigator.pushReplacementNamed(context, '/onboarding');
    } else {
      Navigator.pushReplacementNamed(context, '/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Lottie or fallback icon
            _buildLottie(),
            const SizedBox(height: 24),
            Text(
              'PlanoraaZ',
              style: GoogleFonts.dmSans(
                fontSize: 36, fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary, letterSpacing: -1.5,
              ),
            ).animate().fadeIn(delay: 400.ms, duration: 600.ms).slideY(begin: 0.3),
            const SizedBox(height: 8),
            Text(
              'Your Life, Structured.',
              style: GoogleFonts.dmSans(fontSize: 15, color: AppTheme.textSecondary),
            ).animate().fadeIn(delay: 700.ms, duration: 500.ms),
            const SizedBox(height: 60),
            _buildLoadingDots(),
          ],
        ),
      ),
    );
  }

  Widget _buildLottie() {
    // Attempt to load lottie, fallback to icon
    return SizedBox(
      width: 160, height: 160,
      child: Lottie.asset(
        'assets/lottie/splash.json',
        errorBuilder: (_, __, ___) => Container(
          width: 120, height: 120,
          decoration: BoxDecoration(
            gradient: AppTheme.accentGradient,
            borderRadius: BorderRadius.circular(36),
            boxShadow: [BoxShadow(color: AppTheme.accent.withOpacity(0.4), blurRadius: 40, spreadRadius: 5)],
          ),
          child: const Icon(Icons.grid_view_rounded, color: Colors.white, size: 52),
        ).animate().scale(delay: 200.ms, duration: 800.ms, curve: Curves.elasticOut),
      ),
    ).animate().fadeIn(duration: 600.ms);
  }

  Widget _buildLoadingDots() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) =>
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: 6, height: 6,
          decoration: BoxDecoration(
            color: AppTheme.accent, borderRadius: BorderRadius.circular(3)),
        ).animate(onPlay: (c) => c.repeat())
          .fadeIn(delay: Duration(milliseconds: 200 * i), duration: 400.ms)
          .then().fadeOut(duration: 400.ms),
      ),
    ).animate().fadeIn(delay: 1200.ms);
  }
}
