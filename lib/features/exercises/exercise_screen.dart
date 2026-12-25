import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/data/app_store.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/glass_back_button.dart';
import '../../core/widgets/exercise_image.dart';
import '../workouts/workout_tracking_screen.dart';
import 'exercise_data.dart';

class ExerciseScreen extends StatefulWidget {
  const ExerciseScreen({super.key, this.onBack});
  final VoidCallback? onBack;
  @override State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  String category = 'All';
  String difficulty = 'All';
  String query = '';
  bool showSavedOnly = false;
  Set<String> savedExerciseNames = <String>{};
  late Future<Map<String, String>> profileFuture;
  final categories = const ['All', 'Chest', 'Back', 'Shoulders', 'Arms', 'Legs', 'Core', 'Cardio'];

  @override void initState() { super.initState(); profileFuture = AppStore.profile(); _loadSavedExercises(); }

  Future<void> _loadSavedExercises() async {
    final saved = await AppStore.savedExercises();
    if (mounted) setState(() => savedExerciseNames = saved);
  }

  bool _fitsEnvironment(ExerciseItem exercise, String environment) {
    if (environment.contains('Home Garage')) {
      return !exercise.equipment.toLowerCase().contains('machine') &&
          !exercise.equipment.toLowerCase().contains('cable machine');
    }
    if (environment.contains('Hybrid')) {
      final gear = exercise.equipment.toLowerCase();
      return gear.contains('bodyweight') || gear.contains('band') ||
          gear.contains('dumbbell') || gear.contains('mat') || gear.contains('outdoor') ||
          gear.contains('treadmill') || gear.contains('bike') ||
          gear.contains('wall') || gear.contains('stable step');
    }
    return true;
  }

  int _recommendationScore(ExerciseItem exercise, Map<String, String> profile) {
    final goal = (profile['goal'] ?? '').toLowerCase();
    final activity = (profile['activity'] ?? '').toLowerCase();
    final environment = (profile['environment'] ?? '').toLowerCase();
    var score = 0;

    if (goal.contains('endurance') || goal.contains('conditioning')) {
      if (exercise.category == 'Cardio') score += 5;
      if (exercise.category == 'Core') score += 1;
    } else if (goal.contains('flexibility')) {
      if (exercise.category == 'Core' || exercise.category == 'Legs') score += 2;
    } else if (goal.contains('strength') || goal.contains('hypertrophy')) {
      if (['Chest', 'Back', 'Shoulders', 'Arms', 'Legs'].contains(exercise.category)) score += 3;
    } else {
      score += 1;
    }

    if (activity.contains('beginner') || activity.contains('new')) {
      if (exercise.difficulty == 'Beginner') score += 3;
    } else if (activity.contains('active') || activity.contains('athlete')) {
      if (exercise.difficulty == 'Intermediate') score += 2;
    }

    if (environment.contains('hybrid') && _fitsEnvironment(exercise, 'Hybrid & Bodyweight')) score += 2;
    if (environment.contains('home garage') && _fitsEnvironment(exercise, 'Home Garage Gym')) score += 2;
    return score;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, String>>(
    future: profileFuture,
    builder: (context, snapshot) {
      final profile = snapshot.data ?? const <String, String>{};
      final environment = profile['environment'] ?? 'Full Commercial Gym';
      final shown = ExerciseItem.all.where((e) => (!showSavedOnly || savedExerciseNames.contains(e.name)) &&
        (category == 'All' || e.category == category) &&
        (difficulty == 'All' || e.difficulty.toLowerCase() == difficulty.toLowerCase()) &&
        ('${e.name} ${e.category} ${e.equipment} ${e.target}'.toLowerCase().contains(query.toLowerCase())) &&
        _fitsEnvironment(e, environment)
      ).toList()
        ..sort((a, b) => _recommendationScore(b, profile).compareTo(_recommendationScore(a, profile)));
      return ListView(padding: const EdgeInsets.fromLTRB(20, 18, 20, 30), children: [
        Row(children: [
          if (widget.onBack != null) GlassBackButton(onPressed: widget.onBack),
          const Expanded(child: Text('TRAINING DATABASE', style: TextStyle(color: AppColors.orange, letterSpacing: 2, fontSize: 11, fontWeight: FontWeight.bold))),
        ]),
        const SizedBox(height: 7),
        Text('Exercise Library', style: TextStyle(color: AppColors.white, fontSize: 29, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text('Choose a movement. Learn it. Track your session.', style: TextStyle(color: AppColors.muted, height: 1.4)),
        const SizedBox(height: 15),
        ClipRRect(
          borderRadius: BorderRadius.circular(17),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: Colors.white.withValues(alpha: .16)),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: .10),
                    Colors.white.withValues(alpha: .025),
                  ],
                ),
              ),
              child: TextField(
                onChanged: (v) => setState(() => query = v),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search_rounded),
                  hintText: 'Search exercises or muscle groups',
                  filled: true,
                  fillColor: AppColors.card.withValues(alpha: .55),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(17),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(17),
                    borderSide: BorderSide(color: Colors.white.withValues(alpha: .05)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(17),
                    borderSide: BorderSide(color: AppColors.orange.withValues(alpha: .7)),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .035),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withValues(alpha: .10)),
              ),
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 7),
                children: categories.map((c) => Padding(
                  padding: const EdgeInsets.only(right: 7),
                  child: ChoiceChip(
                    label: Text(c),
                    selected: category == c,
                    onSelected: (_) => setState(() => category = c),
                    selectedColor: AppColors.orange,
                    backgroundColor: Colors.white.withValues(alpha: .055),
                    side: BorderSide(color: category == c ? AppColors.orange : Colors.white.withValues(alpha: .13)),
                    labelStyle: TextStyle(color: category == c ? Colors.black : AppColors.muted, fontWeight: FontWeight.w700),
                  ),
                )).toList(),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(children: [
          Text('DIFFICULTY', style: TextStyle(color: AppColors.muted, fontSize: 9, letterSpacing: .9, fontWeight: FontWeight.w800)),
          const SizedBox(width: 10),
          Expanded(child: Wrap(spacing: 6, children: ['All', 'Beginner', 'Intermediate'].map((level) => ChoiceChip(
            label: Text(level, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700)),
            selected: difficulty == level,
            onSelected: (_) => setState(() => difficulty = level),
            selectedColor: AppColors.orange.withValues(alpha: .22),
            backgroundColor: Colors.white.withValues(alpha: .035),
            side: BorderSide(color: difficulty == level ? AppColors.orange : Colors.white12),
            labelStyle: TextStyle(color: difficulty == level ? AppColors.orange : AppColors.muted),
            visualDensity: VisualDensity.compact,
          )).toList())),
        ]),
        const SizedBox(height: 4),
        Align(alignment: Alignment.centerLeft, child: FilterChip(
          avatar: Icon(showSavedOnly ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, size: 15, color: showSavedOnly ? Colors.black : AppColors.orange),
          label: Text('SAVED EXERCISES · ${savedExerciseNames.length}'),
          selected: showSavedOnly,
          onSelected: (value) => setState(() => showSavedOnly = value),
          selectedColor: AppColors.orange,
          backgroundColor: Colors.white.withValues(alpha: .035),
          side: BorderSide(color: showSavedOnly ? AppColors.orange : Colors.white12),
          labelStyle: TextStyle(color: showSavedOnly ? Colors.black : AppColors.muted, fontSize: 9, fontWeight: FontWeight.w800),
          visualDensity: VisualDensity.compact,
        )),
        const SizedBox(height: 8),
        Padding(padding: const EdgeInsets.only(bottom: 10), child: Row(children: [
          Icon(Icons.tune_rounded, size: 14, color: AppColors.orange),
          const SizedBox(width: 6),
          Expanded(child: Text(profile.isEmpty ? 'Browse all available movements' : 'Personalized order · $environment', style: TextStyle(color: AppColors.muted, fontSize: 10))),
          Text('${shown.length} EXERCISES', style: const TextStyle(color: AppColors.orange, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: .6)),
        ])),
        ...shown.map((e) => Padding(padding: const EdgeInsets.only(bottom: 13), child: InkWell(borderRadius: BorderRadius.circular(23), onTap: () async { await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ExerciseDetailsScreen(exercise: e))); await _loadSavedExercises(); }, child: ClipRRect(borderRadius: BorderRadius.circular(23), child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18), child: GlassCard(padding: EdgeInsets.zero, radius: 23, child: Row(children: [
          ClipRRect(borderRadius: const BorderRadius.horizontal(left: Radius.circular(23)), child: ExerciseImage(assetPath: e.image, icon: e.icon, width: 120, height: 116)),
          Expanded(child: Padding(padding: const EdgeInsets.fromLTRB(13, 12, 8, 12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(e.category.toUpperCase(), style: const TextStyle(color: AppColors.orange, fontSize: 9, letterSpacing: 1.3, fontWeight: FontWeight.bold)), const SizedBox(height: 5), Text(e.name, style: TextStyle(color: AppColors.white, fontSize: 15, fontWeight: FontWeight.bold)), const SizedBox(height: 5), Text(e.target, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: AppColors.muted, fontSize: 10)), const SizedBox(height: 8), Row(children: [Icon(Icons.fitness_center_rounded, size: 13, color: AppColors.orange), const SizedBox(width: 5), Text(e.equipment, style: TextStyle(color: AppColors.muted, fontSize: 10))])]))),
          Padding(padding: const EdgeInsets.only(right: 11), child: Icon(Icons.arrow_forward_ios_rounded, color: AppColors.muted, size: 15)),
        ]))))))),
        if (shown.isEmpty) Padding(padding: const EdgeInsets.all(30), child: Text(showSavedOnly ? 'No saved exercises yet. Open any exercise and tap the bookmark icon to save it here.' : 'No exercises match your search or selected training environment.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted))),
      ]);
    },
  );
}

class ExerciseDetailsScreen extends StatefulWidget {
  const ExerciseDetailsScreen({super.key, required this.exercise});
  final ExerciseItem exercise;
  @override State<ExerciseDetailsScreen> createState() => _ExerciseDetailsScreenState();
}

class _ExerciseDetailsScreenState extends State<ExerciseDetailsScreen> {
  late Future<Map<String, String>> profileFuture;
  bool isSaved = false;
  @override void initState() { super.initState(); profileFuture = AppStore.profile(); _loadSavedState(); }
  Future<void> _loadSavedState() async { final saved = await AppStore.savedExercises(); if (mounted) setState(() => isSaved = saved.contains(widget.exercise.name)); }
  Future<void> _toggleSaved() async { final result = await AppStore.toggleSavedExercise(widget.exercise.name); if (!mounted) return; setState(() => isSaved = result); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result ? 'Added to saved exercises.' : 'Removed from saved exercises.'))); }
  int sessionMinutes = 30;

  int _suggestedSets(Map<String, String> profile) {
    if (widget.exercise.category == 'Cardio') return 1;
    final activity = (profile['activity'] ?? '').toLowerCase();
    if (sessionMinutes <= 20 || activity.contains('beginner') || activity == 'not set') return 2;
    if (sessionMinutes >= 40 && (activity.contains('active') || activity.contains('athlete'))) return 3;
    return 2;
  }

  int _suggestedReps(Map<String, String> profile) {
    final activity = (profile['activity'] ?? '').toLowerCase();
    final goal = (profile['goal'] ?? '').toLowerCase();
    if (widget.exercise.trackingUnit == 'seconds') return activity.contains('beginner') ? 15 : 20;
    if (widget.exercise.trackingUnit == 'minutes') {
      final available = (sessionMinutes - 5).clamp(5, 20);
      return available;
    }
    if (goal.contains('endurance') || goal.contains('conditioning')) return 12;
    if (goal.contains('strength')) return 8;
    if (goal.contains('hypertrophy')) return 10;
    return activity.contains('beginner') || activity == 'not set' ? 8 : 10;
  }
  String _difficulty(Map<String, String> profile) => widget.exercise.difficulty.toUpperCase();
  String _goalLabel(Map<String, String> profile) {
    final goal = (profile['goal'] ?? '').toLowerCase();
    if (goal.contains('strength')) return 'STRENGTH';
    if (goal.contains('conditioning')) return 'CONDITIONING';
    if (goal.contains('hypertrophy')) return 'HYPERTROPHY';
    return 'FOUNDATION';
  }
  String _volumeLabel(Map<String, String> profile) {
    if (widget.exercise.trackingUnit == 'seconds') return '${_suggestedSets(profile)} × ${_suggestedReps(profile)} sec';
    if (widget.exercise.trackingUnit == 'minutes') return '${_suggestedReps(profile)} min';
    return '${_suggestedSets(profile)} × ${_suggestedReps(profile)}';
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    return FutureBuilder<Map<String, String>>(future: profileFuture, builder: (context, snapshot) {
      final profile = snapshot.data ?? const <String, String>{};
      final sets = _suggestedSets(profile);
      final reps = _suggestedReps(profile);
      return Scaffold(backgroundColor: AppColors.background, body: Stack(children: [
        CustomScrollView(slivers: [
          SliverAppBar(pinned: true, backgroundColor: AppColors.background.withValues(alpha: .88), expandedHeight: 330, leading: GlassBackButton(onPressed: () => Navigator.pop(context)), actions: [Padding(padding: const EdgeInsets.only(right: 14), child: _roundAction(isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, _toggleSaved))], flexibleSpace: FlexibleSpaceBar(background: Stack(fit: StackFit.expand, children: [ExerciseImage(assetPath: e.image, icon: e.icon, width: double.infinity, height: double.infinity), DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black.withValues(alpha: .08), Colors.black.withValues(alpha: .15), const Color(0xFF090909)]))), Positioned(left: 22, right: 22, bottom: 24, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [_tag(_difficulty(profile)), const SizedBox(width: 7), _tag(_goalLabel(profile))]), const SizedBox(height: 9), Text(e.name, style: const TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w900, letterSpacing: -.6))]))]))),
          SliverPadding(padding: const EdgeInsets.fromLTRB(20, 18, 20, 115), sliver: SliverList(delegate: SliverChildListDelegate([
            Row(children: [Expanded(child: _infoCard('TARGET', e.target, Icons.track_changes_rounded)), const SizedBox(width: 8), Expanded(child: _infoCard('EQUIPMENT', e.equipment, Icons.fitness_center_rounded)), const SizedBox(width: 8), Expanded(child: _infoCard('VOLUME', _volumeLabel(profile), Icons.repeat_rounded, highlight: true))]),
            const SizedBox(height: 18),
            GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Execution Cues', style: TextStyle(color: AppColors.white, fontSize: 15, fontWeight: FontWeight.w800)), const SizedBox(height: 14), ...e.cues.asMap().entries.map((entry) => Padding(padding: const EdgeInsets.only(bottom: 11), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Container(width: 22, height: 22, alignment: Alignment.center, decoration: BoxDecoration(color: AppColors.orange.withValues(alpha: .14), shape: BoxShape.circle, border: Border.all(color: AppColors.orange.withValues(alpha: .45))), child: Text('${entry.key + 1}', style: const TextStyle(color: AppColors.orange, fontSize: 10, fontWeight: FontWeight.w800))), const SizedBox(width: 10), Expanded(child: Text(entry.value, style: TextStyle(color: AppColors.muted, height: 1.45, fontSize: 11)))])))])),
            const SizedBox(height: 14),
            Text(e.description, style: TextStyle(color: AppColors.muted, height: 1.5, fontSize: 12)),
            const SizedBox(height: 14),
            GlassCard(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12), child: Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('SESSION TIME', style: TextStyle(color: AppColors.orange, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1)), const SizedBox(height: 4), Text('Available training time', style: TextStyle(color: AppColors.muted, fontSize: 10))])), IconButton(onPressed: sessionMinutes > 10 ? () => setState(() => sessionMinutes -= 5) : null, icon: const Icon(Icons.remove_circle_outline_rounded), color: AppColors.orange), Text('$sessionMinutes min', style: TextStyle(color: AppColors.white, fontWeight: FontWeight.w900, fontSize: 15)), IconButton(onPressed: sessionMinutes < 60 ? () => setState(() => sessionMinutes += 5) : null, icon: const Icon(Icons.add_circle_outline_rounded), color: AppColors.orange)])),
            const SizedBox(height: 12),
            Text('Suggested volume is based on your selected goal, activity level and available session time. Equipment availability filters the library. Adjust the plan to a comfortable level; the app never guesses a working weight from height or body weight.', style: TextStyle(color: AppColors.muted, fontSize: 10, height: 1.45)),
          ]))),
        ]),
        Positioned(left: 20, right: 20, bottom: 18, child: SafeArea(top: false, child: SizedBox(height: 54, child: DecoratedBox(decoration: BoxDecoration(gradient: const LinearGradient(colors: [AppColors.orange, AppColors.secondaryOrange]), borderRadius: BorderRadius.circular(30), boxShadow: [BoxShadow(color: AppColors.orange.withValues(alpha: .22), blurRadius: 22, offset: const Offset(0, 8))]), child: ElevatedButton.icon(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => WorkoutTrackingScreen(initialExercise: e, suggestedSets: sets, suggestedReps: reps, sessionMinutes: sessionMinutes))), style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, foregroundColor: Colors.black, shape: const StadiumBorder()), icon: const Icon(Icons.play_arrow_rounded), label: const Text('START WORKOUT', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: .6))))))),
      ]));
    });
  }

  Widget _roundAction(IconData icon, VoidCallback onTap) => Container(width: 38, height: 38, decoration: BoxDecoration(color: Colors.black.withValues(alpha: .48), shape: BoxShape.circle, border: Border.all(color: Colors.white24)), child: IconButton(onPressed: onTap, padding: EdgeInsets.zero, icon: Icon(icon, color: Colors.white, size: 18)));
  Widget _tag(String text) => Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: Colors.black.withValues(alpha: .55), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white24)), child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 8, letterSpacing: .7, fontWeight: FontWeight.w800)));
  Widget _infoCard(String label, String value, IconData icon, {bool highlight = false}) => Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: AppColors.card.withValues(alpha: .75), borderRadius: BorderRadius.circular(16), border: Border.all(color: highlight ? AppColors.orange.withValues(alpha: .4) : AppColors.outline.withValues(alpha: .3))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: AppColors.orange, size: 15), const SizedBox(height: 8), Text(label, style: TextStyle(color: AppColors.muted, fontSize: 8, fontWeight: FontWeight.w800, letterSpacing: .7)), const SizedBox(height: 4), Text(value, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: highlight ? AppColors.orange : AppColors.white, fontSize: 10, height: 1.2, fontWeight: FontWeight.w800))]));
}
