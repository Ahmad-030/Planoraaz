import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class AddTaskSheet extends StatefulWidget {
  final DateTime? selectedDate;
  final int? prefilledHour;

  const AddTaskSheet({super.key, this.selectedDate, this.prefilledHour});

  @override
  State<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<AddTaskSheet> {
  final _ctrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String _category = 'work';
  late int _hour;

  final List<Map<String, dynamic>> _categories = [
    {'id': 'work', 'label': 'Work'},
    {'id': 'focus', 'label': 'Focus'},
    {'id': 'study', 'label': 'Study'},
    {'id': 'rest', 'label': 'Rest'},
    {'id': 'personal', 'label': 'Personal'},
  ];

  @override
  void initState() {
    super.initState();
    _hour = widget.prefilledHour ?? DateTime.now().hour;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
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
            // Handle
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(
              color: AppTheme.border, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 20),
            Text('Add Task', style: GoogleFonts.dmSans(
              fontSize: 20, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
            const SizedBox(height: 20),

            // Title
            TextField(
              controller: _ctrl,
              autofocus: true,
              style: GoogleFonts.dmSans(color: AppTheme.textPrimary, fontSize: 16),
              decoration: const InputDecoration(
                hintText: 'What are you working on?',
                prefixIcon: Icon(Icons.edit_outlined, color: AppTheme.textMuted),
              ),
            ),
            const SizedBox(height: 16),

            // Hour selector
            Row(
              children: [
                Text('Hour:', style: GoogleFonts.dmSans(fontSize: 14, color: AppTheme.textSecondary)),
                const SizedBox(width: 12),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(24, (i) =>
                        GestureDetector(
                          onTap: () => setState(() => _hour = i),
                          child: AnimatedContainer(
                            duration: 150.ms,
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: _hour == i ? AppTheme.accent : AppTheme.card,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: _hour == i ? AppTheme.accent : AppTheme.border),
                            ),
                            child: Text('${i.toString().padLeft(2,'0')}:00',
                              style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w600,
                                color: _hour == i ? Colors.white : AppTheme.textSecondary)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Category
            Row(
              children: [
                Text('Type:', style: GoogleFonts.dmSans(fontSize: 14, color: AppTheme.textSecondary)),
                const SizedBox(width: 12),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _categories.map((c) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: CategoryChip(
                          label: c['label'], color: categoryColor(c['id']),
                          selected: _category == c['id'],
                          onTap: () => setState(() => _category = c['id']),
                        ),
                      )).toList(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Note
            TextField(
              controller: _noteCtrl,
              style: GoogleFonts.dmSans(color: AppTheme.textPrimary, fontSize: 14),
              decoration: const InputDecoration(
                hintText: 'Add a note (optional)',
                prefixIcon: Icon(Icons.sticky_note_2_outlined, color: AppTheme.textMuted),
              ),
            ),
            const SizedBox(height: 24),

            // Save
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                child: const Text('Save Task'),
              ),
            ),
          ],
        ),
      ),
    ).animate().slideY(begin: 1, duration: 300.ms, curve: Curves.easeOut);
  }

  Future<void> _save() async {
    if (_ctrl.text.trim().isEmpty) return;
    final prov = context.read<AppProvider>();
    final task = prov.createTask(
      hour: _hour,
      title: _ctrl.text.trim(),
      category: _category,
      date: widget.selectedDate ?? DateTime.now(),
      note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
    );
    await prov.addTask(task);
    if (mounted) Navigator.pop(context);
  }
}
