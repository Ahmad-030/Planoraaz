import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _nameCtrl = TextEditingController();
  final Set<String> _selected = {};
  int _step = 0;

  final List<Map<String, dynamic>> _lifeGoals = [
    {'id': 'study', 'label': 'Study & Learn', 'emoji': '📚', 'color': AppTheme.accentGold},
    {'id': 'fitness', 'label': 'Fitness & Health', 'emoji': '💪', 'color': AppTheme.accentAlt},
    {'id': 'career', 'label': 'Career Growth', 'emoji': '🚀', 'color': AppTheme.accent},
    {'id': 'mindfulness', 'label': 'Mindfulness', 'emoji': '🧘', 'color': const Color(0xFF9C5FFF)},
    {'id': 'finance', 'label': 'Financial Goals', 'emoji': '💰', 'color': const Color(0xFF00D4AA)},
    {'id': 'creativity', 'label': 'Creativity', 'emoji': '🎨', 'color': AppTheme.accentWarm},
    {'id': 'family', 'label': 'Family & Social', 'emoji': '❤️', 'color': const Color(0xFFFF6B9D)},
    {'id': 'travel', 'label': 'Travel', 'emoji': '✈️', 'color': const Color(0xFF60EFFF)},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Progress bar
              _buildProgress(),
              const SizedBox(height: 40),
              Expanded(
                child: AnimatedSwitcher(
                  duration: 400.ms,
                  child: _step == 0 ? _buildNameStep() : _buildGoalsStep(),
                ),
              ),
              _buildContinueButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgress() {
    return Row(
      children: List.generate(2, (i) =>
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 3),
            height: 4,
            decoration: BoxDecoration(
              color: i <= _step ? AppTheme.accent : AppTheme.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNameStep() {
    return Column(
      key: const ValueKey('name'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('👋', style: const TextStyle(fontSize: 52)).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
        const SizedBox(height: 20),
        Text("What's your name?", style: GoogleFonts.dmSans(
          fontSize: 28, fontWeight: FontWeight.w800, color: AppTheme.textPrimary),
        ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.1),
        const SizedBox(height: 8),
        Text('This helps personalize your experience.',
          style: GoogleFonts.dmSans(fontSize: 15, color: AppTheme.textSecondary),
        ).animate().fadeIn(delay: 350.ms),
        const SizedBox(height: 32),
        TextField(
          controller: _nameCtrl,
          autofocus: true,
          style: GoogleFonts.dmSans(color: AppTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            hintText: 'Enter your name',
            prefixIcon: const Icon(Icons.person_outline, color: AppTheme.textMuted),
          ),
          onChanged: (_) => setState(() {}),
        ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2),
      ],
    );
  }

  Widget _buildGoalsStep() {
    return Column(
      key: const ValueKey('goals'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('🎯', style: const TextStyle(fontSize: 52)).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
        const SizedBox(height: 20),
        Text("What do you want to focus on?",
          style: GoogleFonts.dmSans(fontSize: 26, fontWeight: FontWeight.w800, color: AppTheme.textPrimary),
        ).animate().fadeIn(delay: 200.ms),
        const SizedBox(height: 8),
        Text('Select all that apply — you can change this later.',
          style: GoogleFonts.dmSans(fontSize: 14, color: AppTheme.textSecondary),
        ).animate().fadeIn(delay: 300.ms),
        const SizedBox(height: 24),
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, childAspectRatio: 2.5, crossAxisSpacing: 10, mainAxisSpacing: 10),
            itemCount: _lifeGoals.length,
            itemBuilder: (_, i) {
              final g = _lifeGoals[i];
              final sel = _selected.contains(g['id']);
              return GestureDetector(
                onTap: () => setState(() {
                  if (sel) _selected.remove(g['id']); else _selected.add(g['id']);
                }),
                child: AnimatedContainer(
                  duration: 200.ms,
                  decoration: BoxDecoration(
                    color: sel ? (g['color'] as Color).withOpacity(0.15) : AppTheme.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: sel ? g['color'] as Color : AppTheme.border, width: sel ? 1.5 : 1),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(g['emoji'] as String, style: const TextStyle(fontSize: 20)),
                      const SizedBox(width: 8),
                      Flexible(child: Text(g['label'] as String, style: GoogleFonts.dmSans(
                        fontSize: 13, fontWeight: FontWeight.w600,
                        color: sel ? g['color'] as Color : AppTheme.textSecondary),
                      )),
                    ],
                  ),
                ),
              ).animate(delay: Duration(milliseconds: i * 60)).fadeIn().slideY(begin: 0.2);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildContinueButton() {
    final canContinue = _step == 0 ? _nameCtrl.text.trim().isNotEmpty : true;
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: canContinue ? _continue : null,
        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
        child: Text(_step == 0 ? 'Continue →' : "Start My Journey 🚀",
          style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w700)),
      ),
    );
  }

  Future<void> _continue() async {
    if (_step == 0) {
      setState(() => _step = 1);
    } else {
      final provider = context.read<AppProvider>();
      final profile = UserProfile(
        name: _nameCtrl.text.trim(),
        lifeGoals: _selected.toList(),
        onboardingDone: true,
        joinedDate: DateTime.now().toIso8601String(),
      );
      await provider.saveProfile(profile);
      if (mounted) Navigator.pushReplacementNamed(context, '/home');
    }
  }
}
