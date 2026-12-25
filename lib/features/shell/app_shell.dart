import 'package:flutter/material.dart';
import '../dashboard/dashboard_screen.dart';
import '../exercises/exercise_screen.dart';
import '../workouts/workout_tracking_screen.dart';
import '../workouts/history_screen.dart';
import '../profile/profile_screen.dart';
import '../../core/theme/app_theme.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int index = 0;
  final historyKey = GlobalKey<HistoryScreenState>();
  final dashboardKey = GlobalKey<DashboardScreenState>();
  final labels = const ['Home', 'Exercises', 'Workout', 'History', 'Profile'];
  final icons = const [Icons.home_rounded, Icons.fitness_center_rounded, Icons.play_circle_outline_rounded, Icons.bar_chart_rounded, Icons.person_outline_rounded];

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: AppThemeController.darkMode,
    builder: (context, _, __) {
      final pages = <Widget>[
        DashboardScreen(key: dashboardKey, onOpenExercises: () => setState(() => index = 1)),
        ExerciseScreen(onBack: () => setState(() => index = 0)),
        WorkoutTrackingScreen(onBack: () => setState(() => index = 0), onWorkoutSaved: () { setState(() => index = 3); historyKey.currentState?.refresh(); dashboardKey.currentState?.refresh(); }),
        HistoryScreen(key: historyKey, onBack: () => setState(() => index = 0)),
        ProfileScreen(onBack: () => setState(() => index = 0)),
      ];
      return Scaffold(
    extendBody: true,
    body: SafeArea(child: IndexedStack(index: index, children: pages)),
    bottomNavigationBar: SafeArea(top: false, child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 7), decoration: BoxDecoration(
        color: AppColors.card.withValues(alpha: .96), borderRadius: BorderRadius.circular(40),
        border: Border.all(color: AppColors.outline.withValues(alpha: .35)),
        boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 24, offset: Offset(0, 8))],
      ), child: Row(children: List.generate(labels.length, (i) {
        final selected = index == i;
        return Expanded(child: InkWell(borderRadius: BorderRadius.circular(30), onTap: () { setState(() => index = i); if (i == 3) historyKey.currentState?.refresh(); }, child: AnimatedContainer(
          duration: const Duration(milliseconds: 180), padding: const EdgeInsets.symmetric(vertical: 9), decoration: BoxDecoration(color: selected ? AppColors.orange.withValues(alpha: .16) : Colors.transparent, borderRadius: BorderRadius.circular(30)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(icons[i], size: 20, color: selected ? AppColors.orange : AppColors.muted), const SizedBox(height: 3), Text(labels[i], style: TextStyle(color: selected ? AppColors.orange : AppColors.muted, fontSize: 9, fontWeight: selected ? FontWeight.bold : FontWeight.w500))]),
        )));
      }))),
    )),
      );
    },
  );
}
