import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  DateTime _selectedDate = DateTime.now();

  final List<String> _prompts = [
    "What's one win you had today?",
    "What challenged you today and how did you handle it?",
    "What are you grateful for today?",
    "What did you learn today?",
    "How did your energy levels feel today?",
    "What would you do differently tomorrow?",
    "Describe your mood in 3 words.",
    "What task are you most proud of completing?",
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(builder: (_, prov, __) {
      final entries = prov.journal
        ..sort((a, b) => b.date.compareTo(a.date));

      return Scaffold(
        backgroundColor: AppTheme.bg,
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              backgroundColor: AppTheme.bg,
              pinned: true,
              title: Text('Journal', style: GoogleFonts.dmSans(
                fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
              actions: [
                IconButton(
                  icon: const Icon(Icons.edit_rounded, color: AppTheme.accent),
                  onPressed: () => _openEditor(context, prov, null),
                ),
              ],
            ),

            // Today entry card
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                child: _buildTodayCard(prov),
              ).animate().fadeIn(delay: 100.ms),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),

            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverToBoxAdapter(
                child: SectionHeader(title: 'Past Entries (${entries.length})'),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),

            if (entries.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: EmptyState(
                    emoji: '📓',
                    title: 'No journal entries yet',
                    subtitle: 'Start writing to reflect on your journey.',
                    actionLabel: '+ Write First Entry',
                    onAction: () => _openEditor(context, prov, null),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => _buildEntryCard(entries[i], prov, i),
                    childCount: entries.length,
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildTodayCard(AppProvider prov) {
    final todayKey = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final entry = prov.journalForDate(DateTime.now());
    final prompt = _prompts[DateTime.now().day % _prompts.length];

    return GestureDetector(
      onTap: () => _openEditor(context, prov, entry),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [const Color(0xFF6C63FF).withOpacity(0.2), const Color(0xFF9C5FFF).withOpacity(0.05)],
            begin: Alignment.topLeft, end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.accent.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.accent.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text("TODAY", style: GoogleFonts.dmSans(
                  fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.accent, letterSpacing: 1)),
              ),
              const Spacer(),
              if (entry != null)
                Text(moodEmoji(entry.mood), style: const TextStyle(fontSize: 22))
              else
                const Icon(Icons.add_circle_outline_rounded, color: AppTheme.accent),
            ]),
            const SizedBox(height: 12),
            if (entry == null) ...[
              Text('Daily Reflection', style: GoogleFonts.dmSans(
                fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
              const SizedBox(height: 6),
              Text('"$prompt"', style: GoogleFonts.dmSans(
                fontSize: 13, color: AppTheme.textSecondary, fontStyle: FontStyle.italic)),
              const SizedBox(height: 14),
              Text('Tap to write today\'s entry →', style: GoogleFonts.dmSans(
                fontSize: 13, color: AppTheme.accent, fontWeight: FontWeight.w600)),
            ] else ...[
              Text(DateFormat('EEEE, MMMM d').format(DateTime.now()),
                style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
              const SizedBox(height: 8),
              Text(entry.content, maxLines: 3, overflow: TextOverflow.ellipsis,
                style: GoogleFonts.dmSans(fontSize: 13, color: AppTheme.textSecondary, height: 1.5)),
              const SizedBox(height: 10),
              Row(children: [
                _prodBadge(entry.productivity),
                const Spacer(),
                Text('Edit entry →', style: GoogleFonts.dmSans(
                  fontSize: 12, color: AppTheme.accent, fontWeight: FontWeight.w600)),
              ]),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEntryCard(JournalEntry entry, AppProvider prov, int i) {
    final date = DateTime.parse(entry.date.replaceAll(RegExp(r'-(\d)-'), '-0\$1-'));
    return GestureDetector(
      onTap: () => _openEditor(context, prov, entry),
      onLongPress: () => _confirmDelete(context, prov, entry),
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
            Row(children: [
              Text(moodEmoji(entry.mood), style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(DateFormat('EEEE, MMM d').format(DateTime.tryParse(entry.date) ?? DateTime.now()),
                  style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                Text(DateFormat('h:mm a').format(DateTime.parse(entry.createdAt)),
                  style: GoogleFonts.dmSans(fontSize: 11, color: AppTheme.textMuted)),
              ])),
              _prodBadge(entry.productivity),
            ]),
            const SizedBox(height: 10),
            Text(entry.content, maxLines: 2, overflow: TextOverflow.ellipsis,
              style: GoogleFonts.dmSans(fontSize: 13, color: AppTheme.textSecondary, height: 1.5)),
          ],
        ),
      ).animate(delay: Duration(milliseconds: 50 * i)).fadeIn().slideY(begin: 0.08),
    );
  }

  Widget _prodBadge(int prod) {
    final color = prod >= 7 ? AppTheme.accentAlt : prod >= 4 ? AppTheme.accentGold : AppTheme.accentWarm;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(6)),
      child: Text('$prod/10', style: GoogleFonts.dmSans(
        fontSize: 11, fontWeight: FontWeight.w700, color: color)),
    );
  }

  void _openEditor(BuildContext ctx, AppProvider prov, JournalEntry? existing) {
    Navigator.push(ctx, MaterialPageRoute(
      builder: (_) => JournalEditorScreen(existing: existing, prov: prov)));
  }

  void _confirmDelete(BuildContext ctx, AppProvider prov, JournalEntry entry) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.card,
        title: Text('Delete Entry?', style: GoogleFonts.dmSans(color: AppTheme.textPrimary, fontWeight: FontWeight.w700)),
        content: Text('This entry will be permanently removed.', style: GoogleFonts.dmSans(color: AppTheme.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: GoogleFonts.dmSans(color: AppTheme.textSecondary))),
          TextButton(onPressed: () { prov.deleteJournalEntry(entry.id); Navigator.pop(ctx); },
            child: Text('Delete', style: GoogleFonts.dmSans(color: AppTheme.error, fontWeight: FontWeight.w700))),
        ],
      ),
    );
  }
}

// ─── Journal Editor ────────────────────────────────────────────────────────
class JournalEditorScreen extends StatefulWidget {
  final JournalEntry? existing;
  final AppProvider prov;

  const JournalEditorScreen({super.key, this.existing, required this.prov});

  @override
  State<JournalEditorScreen> createState() => _JournalEditorScreenState();
}

class _JournalEditorScreenState extends State<JournalEditorScreen> {
  late TextEditingController _ctrl;
  String _mood = 'neutral';
  int _productivity = 5;
  late String _date;

  final _moods = [
    {'id': 'happy', 'emoji': '😄', 'label': 'Happy'},
    {'id': 'energized', 'emoji': '⚡', 'label': 'Energized'},
    {'id': 'neutral', 'emoji': '😐', 'label': 'Neutral'},
    {'id': 'tired', 'emoji': '😴', 'label': 'Tired'},
    {'id': 'sad', 'emoji': '😔', 'label': 'Sad'},
  ];

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.existing?.content ?? '');
    _mood = widget.existing?.mood ?? 'neutral';
    _productivity = widget.existing?.productivity ?? 5;
    _date = widget.existing?.date ?? DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        title: Text(_date == DateFormat('yyyy-MM-dd').format(DateTime.now()) ? 'Today\'s Entry' : _date,
          style: GoogleFonts.dmSans(fontSize: 18, fontWeight: FontWeight.w700)),
        actions: [
          TextButton(
            onPressed: _save,
            child: Text('Save', style: GoogleFonts.dmSans(
              color: AppTheme.accent, fontWeight: FontWeight.w700, fontSize: 15)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Mood
          Text('How are you feeling?', style: GoogleFonts.dmSans(
            fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: _moods.map((m) => GestureDetector(
              onTap: () => setState(() => _mood = m['id']!),
              child: AnimatedContainer(
                duration: 200.ms,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _mood == m['id'] ? AppTheme.accent.withOpacity(0.2) : AppTheme.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _mood == m['id'] ? AppTheme.accent : AppTheme.border),
                ),
                child: Column(children: [
                  Text(m['emoji']!, style: const TextStyle(fontSize: 24)),
                  const SizedBox(height: 4),
                  Text(m['label']!, style: GoogleFonts.dmSans(
                    fontSize: 10, color: _mood == m['id'] ? AppTheme.accent : AppTheme.textMuted,
                    fontWeight: FontWeight.w600)),
                ]),
              ),
            )).toList(),
          ),

          const SizedBox(height: 24),

          // Productivity
          Row(children: [
            Text('Productivity: ', style: GoogleFonts.dmSans(
              fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
            Text('$_productivity / 10', style: GoogleFonts.dmSans(
              fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.accent)),
          ]),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: AppTheme.accent, thumbColor: AppTheme.accent,
              inactiveTrackColor: AppTheme.border, overlayColor: AppTheme.accent.withOpacity(0.2),
            ),
            child: Slider(
              value: _productivity.toDouble(),
              min: 1, max: 10, divisions: 9,
              onChanged: (v) => setState(() => _productivity = v.toInt()),
            ),
          ),

          const SizedBox(height: 16),

          // Writing area
          Text('Write your reflection', style: GoogleFonts.dmSans(
            fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: AppTheme.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.border),
            ),
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _ctrl,
              maxLines: 12,
              style: GoogleFonts.dmSans(color: AppTheme.textPrimary, fontSize: 15, height: 1.7),
              decoration: InputDecoration.collapsed(
                hintText: 'What\'s on your mind today? Write freely...',
                hintStyle: GoogleFonts.dmSans(color: AppTheme.textMuted),
              ),
            ),
          ),

          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
              child: Text('Save Entry', style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (_ctrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Please write something first.', style: GoogleFonts.dmSans()),
        backgroundColor: AppTheme.card, behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ));
      return;
    }
    final entry = JournalEntry(
      id: widget.existing?.id ?? const Uuid().v4(),
      date: _date,
      content: _ctrl.text.trim(),
      mood: _mood,
      productivity: _productivity,
      createdAt: widget.existing?.createdAt ?? DateTime.now().toIso8601String(),
    );
    await widget.prov.saveJournalEntry(entry);
    if (mounted) Navigator.pop(context);
  }
}
