import 'package:flutter/material.dart';
import '../../core/data/app_store.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/exercise_image.dart';
import '../exercises/exercise_data.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, this.onOpenExercises});
  final VoidCallback? onOpenExercises;
  @override State<DashboardScreen> createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen> {
  late Future<List<WorkoutRecord>> workoutsFuture;
  late Future<Map<String, String>> profileFuture;
  @override void initState() { super.initState(); workoutsFuture = AppStore.workouts(); profileFuture = AppStore.profile(); }
  void refresh() { setState(() { workoutsFuture = AppStore.workouts(); profileFuture = AppStore.profile(); }); }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<WorkoutRecord>>(
    future: workoutsFuture,
    builder: (context, workoutSnapshot) => FutureBuilder<Map<String, String>>(
      future: profileFuture,
      builder: (context, profileSnapshot) {
        final records = workoutSnapshot.data ?? <WorkoutRecord>[];
        final profile = profileSnapshot.data ?? <String, String>{};
        final now = DateTime.now();
        final today = records.where((r) => r.date.year == now.year && r.date.month == now.month && r.date.day == now.day).toList();
        final week = records.where((r) { final age = now.difference(r.date).inDays; return age >= 0 && age < 7; }).toList();
        final todayMinutes = today.fold<int>(0, (sum, r) => sum + r.minutes);
        final todaySets = today.fold<int>(0, (sum, r) => sum + r.totalSets);
        final weekMinutes = week.fold<int>(0, (sum, r) => sum + r.minutes);
        final allSets = records.fold<int>(0, (sum, r) => sum + r.totalSets);
        final hours = weekMinutes ~/ 60;
        final remainder = weekMinutes % 60;
        final name = profile['name'] ?? 'Athlete';
        return Stack(children: [
          Positioned(top: -95, right: -80, child: Container(width: 260, height: 260, decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.orange.withValues(alpha: .10)))),
          ListView(padding: const EdgeInsets.fromLTRB(20, 18, 20, 30), children: [
            Row(children: [
              Container(width: 48, height: 48, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.orange.withValues(alpha: .65), width: 1.5), color: AppColors.card), child: Icon(Icons.person_rounded, color: AppColors.orange, size: 26)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('WELCOME BACK', style: TextStyle(color: AppColors.muted, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w600)), const SizedBox(height: 3), Text(name, style: TextStyle(color: AppColors.white, fontSize: 19, fontWeight: FontWeight.w800))])),
              Container(width: 44, height: 44, decoration: BoxDecoration(color: AppColors.card, shape: BoxShape.circle, border: Border.all(color: AppColors.outline.withValues(alpha: .3))), child: Icon(Icons.notifications_none_rounded, color: AppColors.white)),
            ]),
            const SizedBox(height: 22),
            GlassCard(padding: const EdgeInsets.all(19), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text("TODAY'S ACTIVITY", style: TextStyle(color: AppColors.orange, fontSize: 10, letterSpacing: 1.8, fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              Text('Your live training record', style: TextStyle(color: AppColors.white, fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 17),
              Row(children: [
                Expanded(child: _todayMetric('TRAINING TIME', '$todayMinutes min', Icons.timer_outlined)),
                const SizedBox(width: 9),
                Expanded(child: _todayMetric('SETS LOGGED', '$todaySets', Icons.check_circle_outline_rounded)),
                const SizedBox(width: 9),
                Expanded(child: _todayMetric('SESSIONS', '${today.length}', Icons.fitness_center_rounded)),
              ]),
              if (workoutSnapshot.connectionState != ConnectionState.done) ...[const SizedBox(height: 12), const LinearProgressIndicator(minHeight: 2)],
            ])),
            const SizedBox(height: 19),
            ClipRRect(borderRadius: BorderRadius.circular(24), child: Stack(children: [
              ExerciseImage(assetPath: ExerciseItem.all[1].image, icon: ExerciseItem.all[1].icon, width: double.infinity, height: 218),
              Container(height: 218, decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.centerRight, end: Alignment.centerLeft, colors: [Colors.black.withValues(alpha: .05), Colors.black.withValues(alpha: .83)]))),
              Container(height: 218, decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black.withValues(alpha: .08), Colors.black.withValues(alpha: .75)]))),
              Positioned.fill(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: AppColors.orange, borderRadius: BorderRadius.circular(20)), child: const Text('READY WHEN YOU ARE', style: TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: .7))), const Spacer(), const Icon(Icons.arrow_outward_rounded, color: Colors.white70, size: 18)]),
                const Spacer(),
                Text('YOUR NEXT SESSION', style: TextStyle(color: AppColors.secondaryOrange, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                const Text('Choose your\nnext exercise', style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w900, height: 1.02)),
                const SizedBox(height: 6),
                const Text('Select a movement and adjust your session plan.', style: TextStyle(color: Colors.white70, fontSize: 10)),
                const SizedBox(height: 12),
                Align(alignment: Alignment.centerLeft, child: FilledButton.icon(onPressed: widget.onOpenExercises, icon: const Icon(Icons.play_arrow_rounded, size: 18), label: const Text('BROWSE EXERCISES'), style: FilledButton.styleFrom(backgroundColor: AppColors.orange, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11), textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)))),
              ]))),
            ])),
            const SizedBox(height: 19),
            GlassCard(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('WEEKLY TRAINING TIME', style: TextStyle(color: AppColors.orange, fontSize: 10, letterSpacing: 1.7, fontWeight: FontWeight.bold)), const SizedBox(height: 5), Text(hours > 0 ? '${hours}h ${remainder}m' : '$weekMinutes min', style: TextStyle(color: AppColors.white, fontSize: 27, fontWeight: FontWeight.w800))])),
                Text('${week.length} sessions', style: TextStyle(color: AppColors.muted, fontSize: 10)),
              ]),
              const SizedBox(height: 18),
              _WeekBars(records: week),
            ])),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: _MetricCard(icon: Icons.fitness_center_rounded, label: 'TOTAL WORKOUTS', value: '${records.length}', note: 'Saved sessions')),
              const SizedBox(width: 12),
              Expanded(child: _MetricCard(icon: Icons.checklist_rounded, label: 'TOTAL SETS', value: '$allSets', note: 'Completed & saved')),
            ]),
            const SizedBox(height: 16),
            Text('TRACK WHAT YOU ACTUALLY COMPLETE', style: TextStyle(color: AppColors.muted, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('Session time and completed sets are recorded from your workout actions. Heart rate and step counts need a compatible device and are not simulated here.', style: TextStyle(color: AppColors.muted, fontSize: 11, height: 1.45)),
          ]),
        ]);
      },
    ),
  );

  Widget _todayMetric(String label, String value, IconData icon) => Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: AppColors.surface.withValues(alpha: .65), borderRadius: BorderRadius.circular(15), border: Border.all(color: AppColors.outline.withValues(alpha: .25))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: AppColors.orange, size: 17), const SizedBox(height: 9), Text(value, style: TextStyle(color: AppColors.white, fontSize: 17, fontWeight: FontWeight.w900)), const SizedBox(height: 3), Text(label, style: TextStyle(color: AppColors.muted, fontSize: 7, letterSpacing: .45, fontWeight: FontWeight.w800))]));
}

class _WeekBars extends StatelessWidget {
  const _WeekBars({required this.records});
  final List<WorkoutRecord> records;
  @override Widget build(BuildContext context) {
    final now = DateTime.now();
    final values = List<int>.filled(7, 0);
    for (final record in records) {
      values[record.date.weekday - 1] += record.minutes;
    }
    final maxValue = values.fold<int>(1, (a, b) => a > b ? a : b);
    const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return SizedBox(height: 92, child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: List.generate(7, (i) => Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 5), child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [Expanded(child: Align(alignment: Alignment.bottomCenter, child: FractionallySizedBox(heightFactor: values[i] == 0 ? .06 : (values[i] / maxValue).clamp(.12, 1).toDouble(), child: Container(decoration: BoxDecoration(color: values[i] == 0 ? Colors.white12 : AppColors.orange, borderRadius: const BorderRadius.vertical(top: Radius.circular(8))))))), const SizedBox(height: 7), Text(labels[i], style: TextStyle(color: AppColors.muted, fontSize: 9))]))))));
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.icon, required this.label, required this.value, required this.note});
  final IconData icon; final String label, value, note;
  @override Widget build(BuildContext context) => GlassCard(padding: const EdgeInsets.all(15), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: AppColors.orange, size: 19), const SizedBox(height: 12), Text(label, style: TextStyle(color: AppColors.muted, fontSize: 9, letterSpacing: 1.1)), const SizedBox(height: 4), FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(value, style: TextStyle(color: AppColors.white, fontSize: 22, fontWeight: FontWeight.w900))), const SizedBox(height: 4), Text(note, style: TextStyle(color: AppColors.muted, fontSize: 9))]));
}
