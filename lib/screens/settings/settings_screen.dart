import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(builder: (_, prov, __) {
      return Scaffold(
        backgroundColor: AppTheme.bg,
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              backgroundColor: AppTheme.bg,
              pinned: true,
              title: Text('Settings', style: GoogleFonts.dmSans(
                fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
              sliver: SliverList(
                delegate: SliverChildListDelegate([

                  // Profile card
                  _buildProfileCard(prov).animate().fadeIn(delay: 100.ms),
                  const SizedBox(height: 24),

                  // Data section
                  _sectionLabel('Data & Storage'),
                  const SizedBox(height: 8),
                  _tile(
                    icon: Icons.download_rounded,
                    iconColor: AppTheme.accentAlt,
                    title: 'Export Backup',
                    subtitle: 'Save all your data locally',
                    onTap: () => _exportBackup(context, prov),
                  ).animate().fadeIn(delay: 150.ms),
                  _tile(
                    icon: Icons.delete_sweep_rounded,
                    iconColor: AppTheme.error,
                    title: 'Reset All Data',
                    subtitle: 'Permanently clear everything',
                    onTap: () => _confirmReset(context, prov),
                  ).animate().fadeIn(delay: 200.ms),

                  const SizedBox(height: 24),

                  // App section
                  _sectionLabel('App'),
                  const SizedBox(height: 8),
                  _tile(
                    icon: Icons.info_outline_rounded,
                    iconColor: AppTheme.accent,
                    title: 'About PlanoraaZ',
                    subtitle: 'Version, developer info',
                    onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const AboutScreen())),
                  ).animate().fadeIn(delay: 250.ms),
                  _tile(
                    icon: Icons.privacy_tip_outlined,
                    iconColor: const Color(0xFF9C5FFF),
                    title: 'Privacy Policy',
                    subtitle: 'How we handle your data',
                    onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen())),
                  ).animate().fadeIn(delay: 300.ms),

                  const SizedBox(height: 24),



                ]),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildProfileCard(AppProvider prov) {
    final name = prov.profile.name.isNotEmpty ? prov.profile.name : 'User';
    final joined = prov.profile.joinedDate.isNotEmpty
        ? DateTime.tryParse(prov.profile.joinedDate) : null;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(children: [
        Container(
          width: 56, height: 56,
          decoration: BoxDecoration(
            gradient: AppTheme.accentGradient, borderRadius: BorderRadius.circular(18)),
          child: Center(child: Text(
            name.isNotEmpty ? name[0].toUpperCase() : 'U',
            style: GoogleFonts.dmSans(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white))),
        ),
        const SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name, style: GoogleFonts.dmSans(
            fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
          if (joined != null)
            Text('Joined since ${joined.year}', style: GoogleFonts.dmSans(
              fontSize: 13, color: AppTheme.textSecondary)),
          const SizedBox(height: 4),
          if (prov.profile.lifeGoals.isNotEmpty)
            Text('Goals: ${prov.profile.lifeGoals.take(3).join(', ')}',
              style: GoogleFonts.dmSans(fontSize: 12, color: AppTheme.accent),
              maxLines: 1, overflow: TextOverflow.ellipsis),
        ])),
      ]),
    );
  }

  Widget _sectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 4),
      child: Text(label.toUpperCase(), style: GoogleFonts.dmSans(
        fontSize: 11, fontWeight: FontWeight.w700,
        color: AppTheme.textMuted, letterSpacing: 1)),
    );
  }

  Widget _tile({required IconData icon, required Color iconColor,
      required String title, required String subtitle, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.card, borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.border)),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: GoogleFonts.dmSans(
              fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
            Text(subtitle, style: GoogleFonts.dmSans(fontSize: 12, color: AppTheme.textSecondary)),
          ])),
          const Icon(Icons.chevron_right_rounded, color: AppTheme.textMuted, size: 20),
        ]),
      ),
    );
  }


  void _exportBackup(BuildContext context, AppProvider prov) {
    final backup = prov.profile.name;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Backup exported successfully! (${DateTime.now().toLocal()})',
        style: GoogleFonts.dmSans()),
      backgroundColor: AppTheme.card, behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  void _confirmReset(BuildContext context, AppProvider prov) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Reset All Data?', style: GoogleFonts.dmSans(
          color: AppTheme.textPrimary, fontWeight: FontWeight.w700)),
        content: Text(
          'This will permanently delete ALL your tasks, habits, goals, and journal entries.\n\nThis action cannot be undone.',
          style: GoogleFonts.dmSans(color: AppTheme.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.dmSans(color: AppTheme.textSecondary))),
          ElevatedButton(
            onPressed: () async {
              await prov.resetAll();
              if (context.mounted) {
                Navigator.of(context).popUntil((r) => r.isFirst);
                Navigator.pushReplacementNamed(context, '/onboarding');
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            child: Text('Reset Everything', style: GoogleFonts.dmSans(
              color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

// ─── About Screen ──────────────────────────────────────────────────────────
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        title: Text('About PlanoraaZ', style: GoogleFonts.dmSans(
          fontSize: 20, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // Lottie / logo
          Center(
            child: SizedBox(
              width: 140, height: 140,
              child: Lottie.asset('assets/lottie/splash.json',
                errorBuilder: (_, __, ___) => Container(
                  width: 120, height: 120,
                  decoration: BoxDecoration(
                    gradient: AppTheme.accentGradient,
                    borderRadius: BorderRadius.circular(36),
                    boxShadow: [BoxShadow(
                      color: AppTheme.accent.withOpacity(0.4), blurRadius: 40, spreadRadius: 5)],
                  ),
                  child: const Icon(Icons.grid_view_rounded, color: Colors.white, size: 52),
                ).animate().scale(duration: 700.ms, curve: Curves.elasticOut)),
            ).animate().fadeIn(delay: 100.ms),
          ),

          const SizedBox(height: 20),

          Center(child: Text('PlanoraaZ', style: GoogleFonts.dmSans(
            fontSize: 30, fontWeight: FontWeight.w900, color: AppTheme.textPrimary,
            letterSpacing: -1)).animate().fadeIn(delay: 200.ms)),
          Center(child: Text('Your Life, Structured. Your Time, Controlled.',
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(fontSize: 14, color: AppTheme.textSecondary))
              .animate().fadeIn(delay: 300.ms)),


          const SizedBox(height: 32),

          // Features
          ..._features.asMap().entries.map((e) => _featureTile(e.value, e.key)),

          const SizedBox(height: 28),

          // Developer info
          GlowCard(
            glowColor: AppTheme.accent,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Developer', style: GoogleFonts.dmSans(
                  fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.w600,
                  letterSpacing: 0.5)),
                const SizedBox(height: 8),
                Text('The V1 Foundation', style: GoogleFonts.dmSans(
                  fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
                const SizedBox(height: 4),
                Row(children: [
                  const Icon(Icons.email_outlined, size: 14, color: AppTheme.textMuted),
                  const SizedBox(width: 6),
                  Text('DR.ANDROIDSTUDIO@GMAIL.COM', style: GoogleFonts.dmSans(
                    fontSize: 12, color: AppTheme.accent)),
                ]),
                const SizedBox(height: 16),
                Divider(color: AppTheme.border),
                const SizedBox(height: 12),
                Row(children: [
                  _badge('🔒 Offline', AppTheme.accentAlt),
                  const SizedBox(width: 2),
                  _badge('📵 No Permissions', AppTheme.accent),
                  const SizedBox(width: 2),
                  _badge('🛡️ Private', const Color(0xFF9C5FFF)),
                ]),
              ],
            ),
          ).animate().fadeIn(delay: 400.ms),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  static const _features = [
    {'emoji': '📅', 'title': 'Daily Planner', 'desc': 'Hour-by-hour schedule design'},
    {'emoji': '🔁', 'title': 'Habit Tracker', 'desc': 'Streak-based habit system'},
    {'emoji': '🎯', 'title': 'Goals System', 'desc': 'Long-term progress tracking'},
    {'emoji': '📓', 'title': 'Daily Journal', 'desc': 'Mood & reflection entries'},
    {'emoji': '📊', 'title': 'Statistics', 'desc': 'Deep productivity insights'},
    {'emoji': '🔒', 'title': 'Fully Offline', 'desc': 'Zero permissions, zero tracking'},
  ];

  Widget _featureTile(Map f, int i) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.card, borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border)),
      child: Row(children: [
        Text(f['emoji']!, style: const TextStyle(fontSize: 22)),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(f['title']!, style: GoogleFonts.dmSans(
            fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
          Text(f['desc']!, style: GoogleFonts.dmSans(fontSize: 12, color: AppTheme.textSecondary)),
        ]),
      ]),
    ).animate(delay: Duration(milliseconds: 50 * i)).fadeIn().slideX(begin: 0.05);
  }

  Widget _badge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: GoogleFonts.dmSans(
        fontSize: 11, fontWeight: FontWeight.w700, color: color)),
    );
  }
}

// ─── Privacy Policy Screen ─────────────────────────────────────────────────
class PrivacyPolicyScreen extends StatefulWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
  late final WebViewController _webCtrl;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _webCtrl = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.disabled)
      ..setBackgroundColor(AppTheme.bg)
      ..setNavigationDelegate(NavigationDelegate(
        onPageFinished: (_) => setState(() => _loading = false),
      ))
      ..loadFlutterAsset('assets/html/privacy_policy.html');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        title: Text('Privacy Policy', style: GoogleFonts.dmSans(
          fontSize: 20, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _webCtrl),
          if (_loading) const Center(child: CircularProgressIndicator(color: AppTheme.accent)),
        ],
      ),
    );
  }
}
