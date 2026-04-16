import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'providers/app_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/onboarding/setup_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/summary/today_summary_screen.dart';
import 'theme/app_theme.dart';
import 'utils/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.init();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppTheme.bg,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const PlanoraaZApp());
}

class PlanoraaZApp extends StatelessWidget {
  const PlanoraaZApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppProvider(),
      child: MaterialApp(
        title: 'PlanoraaZ',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const ExitWrapper(child: SplashScreen()),
        routes: {
          '/onboarding': (_) => const ExitWrapper(child: OnboardingScreen()),
          '/setup': (_) => const SetupScreen(),
          '/home': (_) => const ExitWrapper(child: HomeScreen()),
          '/today_summary': (_) => const TodaySummaryScreen(),
        },
      ),
    );
  }
}

// ─── Double-Back Exit Wrapper ─────────────────────────────────────────────
class ExitWrapper extends StatefulWidget {
  final Widget child;
  const ExitWrapper({super.key, required this.child});

  @override
  State<ExitWrapper> createState() => _ExitWrapperState();
}

class _ExitWrapperState extends State<ExitWrapper> {
  DateTime? _lastBackPress;

  Future<bool> _onWillPop() async {
    final now = DateTime.now();
    final isFirstPress = _lastBackPress == null ||
        now.difference(_lastBackPress!) > const Duration(seconds: 2);

    if (isFirstPress) {
      _lastBackPress = now;
      _showExitDialog();
      return false;
    }
    return true;
  }

  void _showExitDialog() {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) => _ExitDialog(
        onExit: () {
          Navigator.of(context).pop(); // close dialog
          SystemNavigator.pop();
        },
        onCancel: () {
          Navigator.of(context).pop(); // close dialog
          _lastBackPress = null; // reset timer
        },
      ),
    );

    // Auto-dismiss after 2.5s if no action
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted && Navigator.canPop(context)) {
        Navigator.of(context, rootNavigator: true).pop();
        _lastBackPress = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: widget.child,
    );
  }
}

// ─── Exit Confirmation Dialog ─────────────────────────────────────────────
class _ExitDialog extends StatelessWidget {
  final VoidCallback onExit;
  final VoidCallback onCancel;

  const _ExitDialog({required this.onExit, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: AppTheme.card,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppTheme.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 40,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon
            Container(
              width: 64, height: 64,
              decoration: BoxDecoration(
                color: AppTheme.accentWarm.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.exit_to_app_rounded,
                color: AppTheme.accentWarm,
                size: 30,
              ),
            ),
            const SizedBox(height: 20),

            Text(
              'Exit PlanoraaZ?',
              style: GoogleFonts.dmSans(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your progress is saved automatically.\nSee you tomorrow! 👋',
              textAlign: TextAlign.center,
              style: GoogleFonts.dmSans(
                fontSize: 14,
                color: AppTheme.textSecondary,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 24),

            // Buttons
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onCancel,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    side: const BorderSide(color: AppTheme.border),
                    foregroundColor: AppTheme.textSecondary,
                  ),
                  child: Text(
                    'Stay',
                    style: GoogleFonts.dmSans(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: onExit,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: AppTheme.accentWarm,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    'Exit',
                    style: GoogleFonts.dmSans(
                      fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                ),
              ),
            ]),

            const SizedBox(height: 12),

            // Auto-dismiss hint
            Text(
              'Dialog auto-closes in 2.5s',
              style: GoogleFonts.dmSans(fontSize: 11, color: AppTheme.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
