import 'package:flutter/material.dart';
import '../../core/data/app_store.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/primary_button.dart';
import '../exercises/exercise_data.dart';

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});
  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  final title = TextEditingController(text: 'Strength session');
  final minutes = TextEditingController(text: '30');
  final sets = TextEditingController(text: '12');
  final selected = <String>{'Push-up', 'Bodyweight squat'};
  bool saving = false;
  late final List<String> options = ExerciseItem.all.map((exercise) => exercise.name).toList(growable: false);

  Future<void> save() async {
    final m = int.tryParse(minutes.text);
    final s = int.tryParse(sets.text);
    if (title.text.trim().isEmpty || m == null || m < 1 || s == null || s < 1 || selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a workout name, valid minutes/sets, and select at least one exercise.')));
      return;
    }
    setState(() => saving = true);
    try {
      await AppStore.saveWorkout(title: title.text.trim(), minutes: m, exercises: selected.toList(), totalSets: s);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Workout saved successfully.')));
      setState(() { selected.clear(); title.text = 'Strength session'; });
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not save workout: $e')));
    } finally { if (mounted) setState(() => saving = false); }
  }

  @override
  void dispose() { title.dispose(); minutes.dispose(); sets.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    Text('WORKOUT LOG', style: TextStyle(color: AppColors.orange, letterSpacing: 2, fontSize: 11, fontWeight: FontWeight.bold)),
    const SizedBox(height: 7), const Text('Record your session.', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800)),
    const SizedBox(height: 18),
    GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('SESSION DETAILS', style: TextStyle(color: AppColors.muted, letterSpacing: 1.3, fontSize: 11)),
      const SizedBox(height: 14),
      TextField(controller: title, decoration: const InputDecoration(labelText: 'Workout name')),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: TextField(controller: minutes, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Minutes'))),
        const SizedBox(width: 10),
        Expanded(child: TextField(controller: sets, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Total sets'))),
      ]),
    ])),
    const SizedBox(height: 16),
    Text('SELECT EXERCISES', style: TextStyle(color: AppColors.muted, letterSpacing: 1.3, fontSize: 11)),
    const SizedBox(height: 8),
    GlassCard(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6), child: Column(children: options.map((e) => CheckboxListTile(
      contentPadding: EdgeInsets.zero, dense: true, value: selected.contains(e), activeColor: AppColors.orange,
      title: Text(e, style: const TextStyle(fontSize: 14)), onChanged: (v) => setState(() { if (v == true) { selected.add(e); } else { selected.remove(e); } }),
    )).toList())),
    const SizedBox(height: 18),
    PrimaryButton(label: saving ? 'Saving...' : 'Save completed workout', icon: Icons.check_circle_outline, onPressed: saving ? null : save),
    const SizedBox(height: 12),
    Text('Only workouts you save appear in your history. Add the actual exercises and session details you completed.', style: TextStyle(color: AppColors.muted, fontSize: 12, height: 1.4)),
  ]);
}
