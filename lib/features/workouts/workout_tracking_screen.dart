import 'dart:async';
import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../core/data/app_store.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/exercise_image.dart';
import '../../core/widgets/glass_back_button.dart';
import '../exercises/exercise_data.dart';
import 'workout_complete_screen.dart';

class WorkoutTrackingScreen extends StatefulWidget {
  const WorkoutTrackingScreen({super.key, this.initialExercise, this.suggestedSets, this.suggestedReps, this.sessionMinutes = 30, this.onWorkoutSaved, this.onBack});
  final ExerciseItem? initialExercise;
  final int? suggestedSets;
  final int? suggestedReps;
  final int sessionMinutes;
  final VoidCallback? onWorkoutSaved;
  final VoidCallback? onBack;
  @override State<WorkoutTrackingScreen> createState() => _WorkoutTrackingScreenState();
}

class _WorkoutTrackingScreenState extends State<WorkoutTrackingScreen> {
  late ExerciseItem? selectedExercise;
  ExerciseItem get current => selectedExercise ?? ExerciseItem.all.first;
  late int targetSets;
  late int reps;
  int weight = 0;
  int completedSets = 0;
  int elapsed = 0;
  late int plannedMinutes;
  int rest = 90;
  bool started = false;
  bool paused = false;
  bool restRunning = false;
  Timer? sessionTicker, restTicker;
  final Stopwatch sessionStopwatch = Stopwatch();
  final AudioPlayer alarmPlayer = AudioPlayer();
  final List<WorkoutSetEntry> setLogs = [];
  final Set<String> completedExercises = {};

  @override void initState() {
    super.initState();
    selectedExercise = widget.initialExercise;
    targetSets = current.category == 'Cardio' ? 1 : widget.suggestedSets ?? 2;
    reps = widget.suggestedReps ?? (current.trackingUnit == 'seconds' ? 15 : current.trackingUnit == 'minutes' ? 10 : 8);
    plannedMinutes = widget.sessionMinutes;
  }

  @override void dispose() { sessionTicker?.cancel(); restTicker?.cancel(); alarmPlayer.dispose(); super.dispose(); }
  String time(int seconds) => '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';

  void _startSession() {
    if (started) return;
    if (selectedExercise == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Select an exercise before starting your workout.')));
      return;
    }
    sessionStopwatch.reset();
    sessionStopwatch.start();
    setState(() { started = true; paused = false; elapsed = 0; });
    sessionTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && started && !paused) setState(() => elapsed = sessionStopwatch.elapsed.inSeconds);
    });
  }

  void _togglePause() {
    if (!started) return;
    if (!paused) {
      sessionTicker?.cancel();
      sessionStopwatch.stop();
      setState(() => paused = true);
    } else {
      sessionStopwatch.start();
      setState(() => paused = false);
      sessionTicker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted && started && !paused) setState(() => elapsed = sessionStopwatch.elapsed.inSeconds);
      });
    }
  }

  void _selectExercise(ExerciseItem exercise) {
    setState(() {
      selectedExercise = exercise;
      completedSets = 0;
      targetSets = exercise.category == 'Cardio' ? 1 : 2;
      reps = exercise.trackingUnit == 'seconds' ? 15 : exercise.trackingUnit == 'minutes' ? 10 : 8;
      weight = 0;
    });
  }

  Future<void> _playWorkoutAlarm() async {
    try {
      await alarmPlayer.stop();
      await alarmPlayer.setReleaseMode(ReleaseMode.stop);
      await alarmPlayer.setVolume(1);
      await alarmPlayer.play(AssetSource('audio/workout_alarm.wav'));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not play the workout alarm. Check device volume.')));
    }
  }

  void _stopRest() {
    restTicker?.cancel();
    alarmPlayer.stop();
    if (mounted) setState(() => restRunning = false);
  }

  Future<void> _handleBack() async {
    if (!started) {
      if (widget.onBack != null) {
        widget.onBack!();
      } else if (mounted) {
        Navigator.of(context).maybePop();
      }
      return;
    }
    final leave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('Leave workout?'),
        content: Text('Your current unsaved session will be discarded.', style: TextStyle(color: AppColors.muted)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text('STAY', style: TextStyle(color: AppColors.muted))),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), style: FilledButton.styleFrom(backgroundColor: AppColors.orange, foregroundColor: Colors.black), child: const Text('LEAVE')),
        ],
      ),
    );
    if (leave == true && mounted) {
      sessionTicker?.cancel();
      restTicker?.cancel();
      sessionStopwatch.stop();
      sessionStopwatch.reset();
      alarmPlayer.stop();
      setState(() {
        started = false;
        paused = false;
        elapsed = 0;
        completedSets = 0;
        rest = 90;
        restRunning = false;
        setLogs.clear();
        completedExercises.clear();
      });
      if (widget.onBack != null) {
        widget.onBack!();
      } else {
        Navigator.of(context).pop();
      }
    }

  }

  void _startRest() {
    restTicker?.cancel();
    alarmPlayer.stop();
    setState(() { rest = 90; restRunning = true; });
    restTicker = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (rest <= 1) {
        timer.cancel();
        setState(() { rest = 0; restRunning = false; });
        _playWorkoutAlarm();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Rest period complete.')));
      } else {
        setState(() => rest--);
      }
    });
  }

  Future<void> _chooseNextExercise() async {
    final selected = await showModalBottomSheet<ExerciseItem>(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (sheetContext) => SafeArea(child: ListView(padding: const EdgeInsets.all(16), shrinkWrap: true, children: [
        const Padding(padding: EdgeInsets.all(8), child: Text('CHOOSE NEXT EXERCISE', style: TextStyle(color: AppColors.orange, fontWeight: FontWeight.w900, letterSpacing: 1))),
        ...ExerciseItem.all.where((e) => e.name != current.name).map((e) => ListTile(leading: ClipRRect(borderRadius: BorderRadius.circular(8), child: ExerciseImage(assetPath: e.image, icon: e.icon, width: 48, height: 44)), title: Text(e.name), subtitle: Text(e.target, style: TextStyle(color: AppColors.muted, fontSize: 10)), onTap: () => Navigator.pop(sheetContext, e))),
      ])),
    );
    if (selected != null && mounted) _selectExercise(selected);
  }

  void _completeSet() {
    if (!started) return;
    setState(() {
      completedSets++;
      setLogs.add(WorkoutSetEntry(exercise: current.name, setNumber: completedSets, weightKg: weight, reps: reps));
      if (completedSets >= targetSets) completedExercises.add(current.name);
    });
    if (completedSets >= targetSets) {
      restTicker?.cancel();
      setState(() => restRunning = false);
      _playWorkoutAlarm();
    } else {
      _startRest();
    }
  }

  Future<void> _finish() async {
    if (!started || setLogs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Complete at least one set before finishing your workout.')));
      return;
    }
    elapsed = sessionStopwatch.elapsed.inSeconds;
    sessionTicker?.cancel();
    sessionStopwatch.stop();
    restTicker?.cancel();
    final names = setLogs.map((e) => e.exercise).toSet().toList();
    final result = await Navigator.of(context).push<bool>(MaterialPageRoute<bool>(builder: (_) => WorkoutCompleteScreen(
      title: names.length == 1 ? names.first : 'Training Session',
      minutes: (elapsed / 60).ceil().clamp(1, 999).toInt(),
      exercises: ExerciseItem.all.where((e) => names.contains(e.name)).toList(),
      totalSets: setLogs.length,
      setLogs: List.unmodifiable(setLogs),
    )));
    if (!mounted) return;
    if (result == null) {
      sessionStopwatch.start();
      setState(() => paused = false);
      sessionTicker = Timer.periodic(const Duration(seconds: 1), (_) { if (mounted && started && !paused) setState(() => elapsed = sessionStopwatch.elapsed.inSeconds); });
      return;
    }
    if (result == true) widget.onWorkoutSaved?.call();
    sessionStopwatch.reset();
    setState(() { started = false; paused = false; elapsed = 0; completedSets = 0; rest = 90; restRunning = false; setLogs.clear(); completedExercises.clear(); });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    body: SafeArea(child: ListView(padding: const EdgeInsets.fromLTRB(20, 10, 20, 32), children: [
      Row(children: [
        if (widget.onBack != null || Navigator.of(context).canPop()) GlassBackButton(onPressed: _handleBack),
        Expanded(child: Text(started ? '●  LIVE SESSION' : 'WORKOUT TRACKER', style: TextStyle(color: started ? AppColors.orange : AppColors.muted, fontSize: 10, letterSpacing: 1.3, fontWeight: FontWeight.w900))),
        if (started) Container(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7), decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.orange.withValues(alpha: .35))), child: Text(paused ? 'PAUSED  ${time(elapsed)}' : time(elapsed), style: const TextStyle(color: AppColors.orange, fontSize: 14, fontWeight: FontWeight.w900, fontFeatures: [FontFeature.tabularFigures()]))),
        if (started) IconButton(tooltip: paused ? 'Resume session' : 'Pause session', onPressed: _togglePause, icon: Icon(paused ? Icons.play_arrow_rounded : Icons.pause_rounded, color: AppColors.orange)),
        if (started) TextButton(onPressed: _finish, child: const Text('Finish', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800))),
      ]),
      const SizedBox(height: 12),
      if (!started) ...[
        Text('Build your session', style: TextStyle(color: AppColors.white, fontSize: 27, fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        Text('Choose an exercise, review the plan, then start the live timer when you are ready.', style: TextStyle(color: AppColors.muted, height: 1.45, fontSize: 12)),
        const SizedBox(height: 18),
        GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('SELECT EXERCISE', style: TextStyle(color: AppColors.orange, fontSize: 10, letterSpacing: 1.4, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          ...ExerciseItem.all.map((e) => Padding(padding: const EdgeInsets.only(bottom: 8), child: InkWell(onTap: () => _selectExercise(e), borderRadius: BorderRadius.circular(13), child: Container(padding: const EdgeInsets.all(9), decoration: BoxDecoration(color: selectedExercise?.name == e.name ? AppColors.orange.withValues(alpha: .12) : Colors.white.withValues(alpha: .025), borderRadius: BorderRadius.circular(13), border: Border.all(color: selectedExercise?.name == e.name ? AppColors.orange.withValues(alpha: .6) : Colors.white10)), child: Row(children: [ClipRRect(borderRadius: BorderRadius.circular(9), child: ExerciseImage(assetPath: e.image, icon: e.icon, width: 54, height: 48)), const SizedBox(width: 11), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(e.name, style: TextStyle(color: AppColors.white, fontWeight: FontWeight.w800, fontSize: 13)), const SizedBox(height: 3), Text('${e.target} · ${e.equipment}', style: TextStyle(color: AppColors.muted, fontSize: 9), maxLines: 1, overflow: TextOverflow.ellipsis)])), Icon(selectedExercise?.name == e.name ? Icons.radio_button_checked : Icons.radio_button_off, color: selectedExercise?.name == e.name ? AppColors.orange : AppColors.muted, size: 19)]))))),
        ])),
        const SizedBox(height: 14),
        if (selectedExercise != null) _planControls() else Padding(padding: const EdgeInsets.all(14), child: Text('No exercise selected yet. Choose one above to see its editable plan.', style: TextStyle(color: AppColors.muted, fontSize: 11))),
        const SizedBox(height: 18),
        SizedBox(height: 54, child: FilledButton.icon(onPressed: selectedExercise == null ? null : _startSession, icon: const Icon(Icons.play_arrow_rounded), label: const Text('START WORKOUT'), style: FilledButton.styleFrom(backgroundColor: AppColors.orange, foregroundColor: Colors.black, shape: const StadiumBorder(), textStyle: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: .7)))),
      ] else ...[
        ClipRRect(borderRadius: BorderRadius.circular(23), child: Stack(alignment: Alignment.bottomLeft, children: [ExerciseImage(assetPath: current.image, icon: current.icon, height: 218, width: double.infinity), Container(height: 218, decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Color(0xEE090909)]))), Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('EXERCISE ${(ExerciseItem.all.indexOf(current) + 1).toString().padLeft(2, '0')} / ${ExerciseItem.all.length}', style: const TextStyle(color: AppColors.orange, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w900)), const SizedBox(height: 6), Text(current.name, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900))]))])),
        const SizedBox(height: 18),
        GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Expanded(child: Text('Set Tracking', style: TextStyle(color: AppColors.white, fontSize: 18, fontWeight: FontWeight.w900))), Text(completedSets >= targetSets ? 'ALL SETS DONE' : 'SET ${completedSets + 1} OF $targetSets', style: const TextStyle(color: AppColors.orange, fontSize: 10, letterSpacing: 1, fontWeight: FontWeight.w900))]),
          const SizedBox(height: 12),
          Row(children: List.generate(targetSets, (i) => Expanded(child: Container(height: 5, margin: EdgeInsets.only(right: i == targetSets - 1 ? 0 : 5), decoration: BoxDecoration(color: i < completedSets ? AppColors.orange : Colors.white12, borderRadius: BorderRadius.circular(8)))))),
          const SizedBox(height: 17),
          if (current.category != 'Core' && current.category != 'Cardio') ...[
            _control('Weight (kg)', weight, () => setState(() => weight = (weight - 1).clamp(0, 250).toInt()), () => setState(() => weight = (weight + 1).clamp(0, 250).toInt())),
            const SizedBox(height: 12),
          ],
          _control(current.trackingUnit == 'seconds' ? 'Hold (seconds)' : current.trackingUnit == 'minutes' ? 'Duration (minutes)' : 'Reps', reps, () => setState(() => reps = (reps - 1).clamp(1, 100).toInt()), () => setState(() => reps = (reps + 1).clamp(1, 100).toInt())),
          if (current.category != 'Cardio') ...[
            const SizedBox(height: 12),
            _control('Planned sets', targetSets, () { if (targetSets > completedSets + 1) setState(() => targetSets--); }, () { if (targetSets < 8) setState(() => targetSets++); }),
          ],
          const SizedBox(height: 14),
          SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: !paused && completedSets < targetSets ? _completeSet : null, icon: const Icon(Icons.check_circle_outline_rounded), label: Text(completedSets < targetSets ? (current.category == 'Cardio' ? 'LOG CARDIO SESSION' : 'COMPLETE SET ${completedSets + 1}') : 'ALL SETS COMPLETED'), style: FilledButton.styleFrom(backgroundColor: AppColors.orange, disabledBackgroundColor: AppColors.orange.withValues(alpha: .35), foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 14)))),
        ])),
        const SizedBox(height: 13),
        GlassCard(child: Row(children: [Container(width: 44, height: 44, decoration: BoxDecoration(color: AppColors.orange.withValues(alpha: .13), borderRadius: BorderRadius.circular(13)), child: const Icon(Icons.hourglass_bottom_rounded, color: AppColors.orange)), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Rest Timer', style: TextStyle(color: AppColors.white, fontWeight: FontWeight.w800)), Text(restRunning ? 'Rest in progress' : 'Start after completing a set', style: TextStyle(color: AppColors.muted, fontSize: 10))])), Text(time(rest), style: TextStyle(color: AppColors.white, fontSize: 21, fontWeight: FontWeight.w900, fontFeatures: const [FontFeature.tabularFigures()])), IconButton(tooltip: restRunning ? 'Stop rest timer' : 'Start rest timer', onPressed: restRunning ? _stopRest : _startRest, icon: Icon(restRunning ? Icons.stop_circle_outlined : Icons.play_circle_outline_rounded, color: AppColors.orange, size: 25))])),
        if (completedSets >= targetSets) ...[
          const SizedBox(height: 12),
          SizedBox(height: 48, child: OutlinedButton.icon(onPressed: _chooseNextExercise, icon: const Icon(Icons.add_rounded), label: const Text('ADD NEXT EXERCISE'), style: OutlinedButton.styleFrom(foregroundColor: AppColors.orange, side: const BorderSide(color: AppColors.orange), shape: const StadiumBorder()))),
        ],
        const SizedBox(height: 12),
        Text('${setLogs.length} sets recorded · ${completedExercises.length} exercises completed', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, fontSize: 11)),
        const SizedBox(height: 12),
        SizedBox(height: 52, child: OutlinedButton.icon(onPressed: _finish, icon: const Icon(Icons.flag_rounded), label: const Text('FINISH SESSION'), style: OutlinedButton.styleFrom(foregroundColor: AppColors.orange, side: const BorderSide(color: AppColors.orange), shape: const StadiumBorder()))),
      ],
    ])),
  );

  Widget _planControls() => GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text('SESSION PLAN', style: TextStyle(color: AppColors.orange, fontSize: 10, letterSpacing: 1.4, fontWeight: FontWeight.w900)),
    const SizedBox(height: 12),
    if (current.category != 'Cardio') ...[
      _control('Sets', targetSets, () => setState(() => targetSets = (targetSets - 1).clamp(1, 8).toInt()), () => setState(() => targetSets = (targetSets + 1).clamp(1, 8).toInt())),
      const SizedBox(height: 10),
    ],
    _control(current.trackingUnit == 'seconds' ? 'Hold (seconds)' : current.trackingUnit == 'minutes' ? 'Duration (minutes)' : 'Reps', reps, () => setState(() => reps = (reps - 1).clamp(1, 100).toInt()), () => setState(() => reps = (reps + 1).clamp(1, 100).toInt())),
    const SizedBox(height: 8),
    Text('Planned session: $plannedMinutes minutes. Enter a comfortable working weight during the session where weights are used.', style: TextStyle(color: AppColors.muted, fontSize: 10, height: 1.4)),
  ]));

  Widget _control(String label, int value, VoidCallback minus, VoidCallback plus) => Row(children: [Expanded(child: Text(label, style: TextStyle(color: AppColors.muted, fontSize: 12, fontWeight: FontWeight.w600))), IconButton.filledTonal(onPressed: minus, icon: const Icon(Icons.remove_rounded), style: IconButton.styleFrom(backgroundColor: AppColors.surface, foregroundColor: AppColors.orange)), Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: Text('$value', style: TextStyle(color: AppColors.white, fontSize: 22, fontWeight: FontWeight.w900, fontFeatures: const [FontFeature.tabularFigures()]))), IconButton.filledTonal(onPressed: plus, icon: const Icon(Icons.add_rounded), style: IconButton.styleFrom(backgroundColor: AppColors.surface, foregroundColor: AppColors.orange))]);
}
