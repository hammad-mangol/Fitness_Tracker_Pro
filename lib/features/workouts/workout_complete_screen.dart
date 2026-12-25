import 'package:flutter/material.dart';
import '../../core/data/app_store.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/exercise_image.dart';
import '../../core/widgets/glass_back_button.dart';
import '../exercises/exercise_data.dart';

class WorkoutCompleteScreen extends StatefulWidget {
  const WorkoutCompleteScreen({super.key, required this.title, required this.minutes, required this.exercises, required this.totalSets, this.setLogs = const []});
  final String title;
  final int minutes;
  final List<ExerciseItem> exercises;
  final int totalSets;
  final List<WorkoutSetEntry> setLogs;
  @override State<WorkoutCompleteScreen> createState() => _WorkoutCompleteScreenState();
}

class _WorkoutCompleteScreenState extends State<WorkoutCompleteScreen> {
  bool saving = false;
  bool saved = false;
  Future<void> save() async {
    if (saving || saved) return;
    setState(() => saving = true);
    try {
      await AppStore.saveWorkout(
        title: widget.title,
        minutes: widget.minutes,
        exercises: widget.exercises.map((e) => e.name).toList(),
        totalSets: widget.totalSets,
        setLogs: widget.setLogs,
      );
      if (!mounted) return;
      setState(() => saved = true);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Workout saved. Returning to your previous screen.')));
      await Future<void>.delayed(const Duration(milliseconds: 450));
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not save workout: $error')));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> remove() async {
    Navigator.of(context).pop(false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    body: SafeArea(child: ListView(padding: const EdgeInsets.fromLTRB(22, 10, 22, 30), children: [
      const Align(alignment: Alignment.centerLeft, child: GlassBackButton()),
      const SizedBox(height: 12),
      Align(alignment: Alignment.center, child: Container(width: 82, height: 82, decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.orange.withValues(alpha: .13), border: Border.all(color: AppColors.orange.withValues(alpha: .5))), child: const Icon(Icons.emoji_events_rounded, color: AppColors.orange, size: 42))),
      const SizedBox(height: 22),
      const Text('SESSION LOGGED', textAlign: TextAlign.center, style: TextStyle(color: AppColors.orange, fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.w900)),
      const SizedBox(height: 8),
      Text('Workout\nComplete', textAlign: TextAlign.center, style: TextStyle(color: AppColors.white, fontSize: 34, height: 1.03, fontWeight: FontWeight.w900, letterSpacing: -1)),
      const SizedBox(height: 10),
      Text('${widget.title} is complete. Review the sets you actually recorded.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, height: 1.5)),
      const SizedBox(height: 26),
      Row(children: [Expanded(child: _metric('DURATION', '${widget.minutes} min', Icons.timer_outlined)), const SizedBox(width: 10), Expanded(child: _metric('EXERCISES', '${widget.exercises.length}', Icons.fitness_center_rounded)), const SizedBox(width: 10), Expanded(child: _metric('SETS LOGGED', '${widget.totalSets}', Icons.check_circle_outline_rounded))]),
      const SizedBox(height: 12),
      Builder(builder: (context) {
        final volume = widget.setLogs.fold<int>(0, (sum, entry) => sum + entry.weightKg * entry.reps);
        final repetitions = widget.setLogs.fold<int>(0, (sum, entry) => sum + entry.reps);
        return GlassCard(child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('REPS / TIME LOGGED', style: TextStyle(color: AppColors.muted, fontSize: 9, letterSpacing: .8, fontWeight: FontWeight.w800)),
            const SizedBox(height: 5),
            Text('$repetitions', style: TextStyle(color: AppColors.white, fontSize: 21, fontWeight: FontWeight.w900)),
          ])),
          Container(width: 1, height: 38, color: Colors.white12),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('LOAD VOLUME', style: TextStyle(color: AppColors.muted, fontSize: 9, letterSpacing: .8, fontWeight: FontWeight.w800)),
            const SizedBox(height: 5),
            Text('$volume kg', style: TextStyle(color: AppColors.orange, fontSize: 21, fontWeight: FontWeight.w900)),
          ])),
        ]));
      }),
      const SizedBox(height: 20),
      GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('COMPLETED EXERCISES', style: TextStyle(color: AppColors.orange, fontSize: 10, letterSpacing: 1.4, fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        ...widget.exercises.map((e) => Padding(padding: const EdgeInsets.only(bottom: 12), child: Row(children: [ClipRRect(borderRadius: BorderRadius.circular(9), child: ExerciseImage(assetPath: e.image, icon: e.icon, width: 52, height: 45)), const SizedBox(width: 12), Expanded(child: Text(e.name, style: TextStyle(color: AppColors.white, fontWeight: FontWeight.w700, fontSize: 13))), Icon(Icons.check_circle, color: AppColors.orange, size: 18)]))),
      ])),
      if (widget.setLogs.isNotEmpty) ...[
        const SizedBox(height: 14),
        GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('LIVE SET LOG', style: TextStyle(color: AppColors.orange, fontSize: 10, letterSpacing: 1.4, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          ...widget.setLogs.map((entry) {
            final matches = widget.exercises.where((item) => item.name == entry.exercise).toList();
            final exercise = matches.isEmpty ? null : matches.first;
            final value = exercise?.trackingUnit == 'minutes' ? '${entry.reps} min' : exercise?.trackingUnit == 'seconds' ? '${entry.reps} sec' : '${entry.weightKg} kg × ${entry.reps}';
            return Padding(padding: const EdgeInsets.only(bottom: 9), child: Row(children: [Expanded(child: Text('${entry.exercise} · Set ${entry.setNumber}', style: TextStyle(color: AppColors.white, fontSize: 11))), Text(value, style: TextStyle(color: AppColors.muted, fontSize: 11, fontWeight: FontWeight.w700))]));
          }),
        ])),
      ],
      const SizedBox(height: 24),
      SizedBox(height: 54, child: FilledButton.icon(onPressed: saving || saved ? null : save, icon: Icon(saved ? Icons.check_circle_rounded : Icons.bookmark_add_rounded), label: Text(saved ? 'SAVED' : saving ? 'SAVING...' : 'SAVE WORKOUT'), style: FilledButton.styleFrom(backgroundColor: AppColors.orange, disabledBackgroundColor: AppColors.orange.withValues(alpha: .45), foregroundColor: Colors.black, shape: const StadiumBorder(), textStyle: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: .8)))),
      const SizedBox(height: 11),
      SizedBox(height: 52, child: OutlinedButton.icon(onPressed: saving ? null : remove, icon: const Icon(Icons.delete_outline_rounded), label: const Text('REMOVE WORKOUT'), style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFFF7868), side: const BorderSide(color: Color(0x88FF7868)), shape: const StadiumBorder(), textStyle: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: .7)))),
      const SizedBox(height: 12),
      Text('Save keeps this session in Workout History. Remove discards the unsaved session.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, fontSize: 11, height: 1.45)),
    ])),
  );

  Widget _metric(String label, String value, IconData icon) => GlassCard(padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 8), child: Column(children: [Icon(icon, color: AppColors.orange, size: 19), const SizedBox(height: 9), Text(value, style: TextStyle(color: AppColors.white, fontWeight: FontWeight.w900, fontSize: 16)), const SizedBox(height: 4), Text(label, style: TextStyle(color: AppColors.muted, fontSize: 8, letterSpacing: .6))]));
}
