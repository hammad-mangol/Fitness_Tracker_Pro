import 'package:flutter/material.dart';
import '../../core/data/app_store.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/glass_back_button.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, this.onBack});
  final VoidCallback? onBack;
  @override
  State<HistoryScreen> createState() => HistoryScreenState();
}

class HistoryScreenState extends State<HistoryScreen> {
  late Future<List<WorkoutRecord>> future;
  int period = 1;

  @override
  void initState() {
    super.initState();
    future = AppStore.workouts();
  }

  void refresh() {
    if (mounted) setState(() => future = AppStore.workouts());
  }

  Future<void> _refresh() async {
    final next = AppStore.workouts();
    setState(() => future = next);
    await next;
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    color: AppColors.orange,
    onRefresh: _refresh,
    child: FutureBuilder<List<WorkoutRecord>>(
      future: future,
      builder: (context, snapshot) {
        final records = snapshot.data ?? <WorkoutRecord>[];
        final now = DateTime.now();
        final filtered = records.where((record) {
          if (period == 0) {
            return record.date.year == now.year && record.date.month == now.month && record.date.day == now.day;
          }
          if (period == 1) {
            final age = now.difference(record.date).inDays;
            return age >= 0 && age < 42;
          }
          return record.date.year == now.year && record.date.month == now.month;
        }).toList();
        final totalMinutes = filtered.fold<int>(0, (sum, record) => sum + record.minutes);
        final totalSets = filtered.fold<int>(0, (sum, record) => sum + record.totalSets);
        final totalReps = filtered.fold<int>(0, (sum, record) => sum + record.totalRepetitions);
        final totalVolume = filtered.fold<int>(0, (sum, record) => sum + record.totalVolumeKg);
        final bestLoads = <String, int>{};
        for (final record in filtered) {
          for (final entry in record.setLogs) {
            if (entry.weightKg > (bestLoads[entry.exercise] ?? 0)) {
              bestLoads[entry.exercise] = entry.weightKg;
            }
          }
        }
        final hours = totalMinutes ~/ 60;
        final minutes = totalMinutes % 60;
        final children = <Widget>[
          Row(children: [
            if (widget.onBack != null) GlassBackButton(onPressed: widget.onBack),
            Expanded(child: Text('Workout History', style: TextStyle(color: AppColors.white, fontSize: 27, fontWeight: FontWeight.w900, letterSpacing: -.7))),
            Text('${records.length} SESSIONS', style: TextStyle(color: AppColors.orange, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
          ]),
          const SizedBox(height: 16),
          _periodSelector(),
          const SizedBox(height: 15),
          GlassCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 13),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text('Training Time', style: TextStyle(color: AppColors.muted, fontSize: 11))),
                Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), decoration: BoxDecoration(color: AppColors.orange.withValues(alpha: .12), borderRadius: BorderRadius.circular(20)), child: Text('SAVED SESSION DATA', style: TextStyle(color: AppColors.orange, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: .5))),
              ]),
              const SizedBox(height: 4),
              Text(hours > 0 ? '${hours}h ${minutes}m' : '$totalMinutes min', style: TextStyle(color: AppColors.white, fontSize: 27, fontWeight: FontWeight.w900, letterSpacing: .5)),
              const SizedBox(height: 18),
              SizedBox(height: 112, child: _ActivityBars(records: filtered, period: period)),
            ]),
          ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: _summaryMetric('SETS', '$totalSets')),
            const SizedBox(width: 8),
            Expanded(child: _summaryMetric('REPS', '$totalReps')),
            const SizedBox(width: 8),
            Expanded(child: _summaryMetric('LOAD VOLUME', '${totalVolume} kg')),
          ]),
          if (bestLoads.isNotEmpty) ...[
            const SizedBox(height: 14),
            _personalRecords(bestLoads),
          ],
          const SizedBox(height: 20),
          Text('Recent Sessions', style: TextStyle(color: AppColors.white, fontSize: 17, fontWeight: FontWeight.w900)),
          const SizedBox(height: 11),
        ];

        if (snapshot.connectionState != ConnectionState.done) {
          children.add(Padding(padding: const EdgeInsets.all(30), child: Center(child: CircularProgressIndicator(color: AppColors.orange))));
        } else if (snapshot.hasError) {
          children.add(GlassCard(child: Text('Unable to load history: ${snapshot.error}', style: TextStyle(color: AppColors.muted))));
        } else if (filtered.isEmpty) {
          children.add(GlassCard(child: Column(children: [
            Icon(Icons.auto_graph_rounded, size: 40, color: AppColors.orange),
            const SizedBox(height: 10),
            Text('Your history starts here', style: TextStyle(color: AppColors.white, fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('Save a completed workout and it will appear here.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, height: 1.4, fontSize: 12)),
          ])));
        } else {
          for (final record in filtered) {
            children.add(_sessionCard(record));
          }
        }

        return ListView(padding: const EdgeInsets.fromLTRB(20, 16, 20, 30), children: children);
      },
    ),
  );

  Widget _periodSelector() => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.outline.withValues(alpha: .35))),
    child: Row(children: List.generate(3, (index) {
      const labels = ['Daily', 'Weekly', 'Monthly'];
      final selected = period == index;
      return Expanded(child: GestureDetector(
        onTap: () => setState(() => period = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(color: selected ? AppColors.orange : Colors.transparent, borderRadius: BorderRadius.circular(20)),
          child: Text(labels[index], textAlign: TextAlign.center, style: TextStyle(color: selected ? Colors.black : AppColors.muted, fontSize: 11, fontWeight: FontWeight.w800)),
        ),
      ));
    })),
  );

  Widget _personalRecords(Map<String, int> values) {
    final sorted = values.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('HIGHEST LOGGED LOADS', style: TextStyle(color: AppColors.orange, fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.w900)),
      const SizedBox(height: 10),
      ...sorted.take(3).map((entry) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(children: [
          Expanded(child: Text(entry.key, style: TextStyle(color: AppColors.white, fontSize: 11, fontWeight: FontWeight.w700))),
          Text('${entry.value} kg', style: const TextStyle(color: AppColors.orange, fontSize: 12, fontWeight: FontWeight.w900)),
        ]),
      )),
      Text('Based only on weights recorded in the selected period.', style: TextStyle(color: AppColors.muted, fontSize: 9)),
    ]));
  }

  Widget _sessionCard(WorkoutRecord record) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: GlassCard(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13), child: Row(children: [
      Container(width: 40, height: 40, decoration: BoxDecoration(color: AppColors.orange.withValues(alpha: .12), shape: BoxShape.circle), child: Icon(Icons.fitness_center_rounded, color: AppColors.orange, size: 19)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(record.title, style: TextStyle(color: AppColors.white, fontSize: 13, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text('${record.date.day}/${record.date.month} · ${record.exercises.length} exercises · ${record.totalSets} sets · ${record.totalRepetitions} reps/time', style: TextStyle(color: AppColors.muted, fontSize: 10)),
      ])),
      Text('${record.minutes}m', style: TextStyle(color: AppColors.orange, fontWeight: FontWeight.w900, fontSize: 13)),
    ])),
  );
}

Widget _summaryMetric(String label, String value) => GlassCard(
  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label, style: TextStyle(color: AppColors.muted, fontSize: 8, letterSpacing: .7, fontWeight: FontWeight.w800)),
    const SizedBox(height: 6),
    FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(value, style: TextStyle(color: AppColors.white, fontSize: 15, fontWeight: FontWeight.w900))),
  ]),
);

class _ActivityBars extends StatelessWidget {
  const _ActivityBars({required this.records, required this.period});
  final List<WorkoutRecord> records;
  final int period;

  @override
  Widget build(BuildContext context) {
    final values = List<int>.filled(6, 0);
    for (final record in records) {
      final age = DateTime.now().difference(record.date).inDays;
      final index = (period == 0
          ? (record.date.hour ~/ 4).clamp(0, 5)
          : period == 1
              ? (5 - (age ~/ 7).clamp(0, 5))
              : ((record.date.day - 1) ~/ 5).clamp(0, 5)).toInt();
      values[index] += record.minutes;
    }
    final maxValue = values.fold<int>(1, (a, b) => a > b ? a : b);
    final labels = period == 0
        ? ['12a', '4a', '8a', '12p', '4p', '8p']
        : period == 1
            ? ['W1', 'W2', 'W3', 'W4', 'W5', 'W6']
            : ['1-5', '6-10', '11-15', '16-20', '21-25', '26-31'];
    return Row(crossAxisAlignment: CrossAxisAlignment.end, children: List.generate(6, (index) => Expanded(child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
        Expanded(child: Align(alignment: Alignment.bottomCenter, child: FractionallySizedBox(
          heightFactor: values[index] == 0 ? .08 : (values[index] / maxValue).clamp(.12, 1).toDouble(),
          child: Container(decoration: BoxDecoration(color: values[index] == 0 ? Colors.white12 : AppColors.orange, borderRadius: const BorderRadius.vertical(top: Radius.circular(8)))),
        ))),
        const SizedBox(height: 7),
        Text(labels[index], style: TextStyle(color: AppColors.muted, fontSize: 8)),
      ]),
    ))));
  }
}
