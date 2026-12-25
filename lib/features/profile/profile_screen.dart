import 'package:flutter/material.dart';

import '../../core/data/app_store.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_back_button.dart';
import '../../core/widgets/glass_card.dart';
import '../settings/settings_screen.dart';
import 'fitness_profile_setup_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.onBack});
  final VoidCallback? onBack;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<Map<String, String>> profile;
  late Future<List<WorkoutRecord>> records;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  void _refreshData() {
    profile = AppStore.profile();
    records = AppStore.workouts();
  }

  Future<void> _openProfileEditor() async {
    await Navigator.of(context).push<bool>(MaterialPageRoute(
      builder: (_) => const FitnessProfileSetupScreen(editMode: true),
    ));
    if (mounted) setState(_refreshData);
  }



  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, String>>(
      future: profile,
      builder: (context, snapshot) {
        final p = snapshot.data ?? <String, String>{};
        final name = (p['name'] ?? '').trim();
        final displayName = name.isEmpty || name == 'Athlete' ? 'Your Profile' : name;
        final email = (p['email'] ?? '').trim();

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 34),
          children: [
            Row(children: [
              if (widget.onBack != null) GlassBackButton(onPressed: widget.onBack),
              const Expanded(child: Text('ATHLETE PROFILE', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, letterSpacing: -.5))),
              _roundAction(Icons.settings_rounded, () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              )),
            ]),
            const SizedBox(height: 18),
            GlassCard(padding: const EdgeInsets.all(20), child: Column(children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [AppColors.orange, AppColors.red]),
                  border: Border.all(color: AppColors.orange, width: 2),
                ),
                padding: const EdgeInsets.all(3),
                child: CircleAvatar(
                  backgroundColor: AppColors.card,
                  child: Text(
                    displayName == 'Your Profile' ? 'A' : displayName.substring(0, 1).toUpperCase(),
                    style: TextStyle(color: AppColors.orange, fontSize: 34, fontWeight: FontWeight.w900),
                  ),
                ),
              ),
              const SizedBox(height: 13),
              Text(displayName, textAlign: TextAlign.center, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
              const SizedBox(height: 5),
              Text(email.isEmpty || email == 'you@example.com' ? 'Add your account email' : email,
                textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, fontSize: 11)),
              const SizedBox(height: 16),
              SizedBox(
                width: 220,
                child: OutlinedButton.icon(
                  onPressed: _openProfileEditor,
                  icon: const Icon(Icons.tune_rounded, size: 16),
                  label: const Text('EDIT FITNESS PROFILE'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white24),
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                  ),
                ),
              ),
            ])),
            const SizedBox(height: 18),
            _sectionTitle('PERSONAL INFORMATION'),
            const SizedBox(height: 9),
            Row(children: [
              Expanded(child: _personalMetric('AGE', p['age'] ?? 'Not set')),
              const SizedBox(width: 8),
              Expanded(child: _personalMetric('HEIGHT', p['height'] ?? 'Not set')),
              const SizedBox(width: 8),
              Expanded(child: _personalMetric('WEIGHT', p['weight'] ?? 'Not set')),
            ]),
            const SizedBox(height: 9),
            GlassCard(padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14), child: _detail(Icons.wc_rounded, 'Gender', p['gender'] ?? 'Not set')),
            const SizedBox(height: 18),
            _sectionTitle('TRAINING PREFERENCES'),
            const SizedBox(height: 9),
            GlassCard(child: Column(children: [
              _detail(Icons.flag_rounded, 'Primary goal', p['goal'] ?? 'Not set'),
              const Divider(color: Colors.white10, height: 22),
              _detail(Icons.bolt_rounded, 'Activity level', p['activity'] ?? 'Not set'),
              const Divider(color: Colors.white10, height: 22),
              _detail(Icons.location_on_outlined, 'Training environment', p['environment'] ?? 'Not set'),
            ])),
            const SizedBox(height: 18),
            _sectionTitle('WORKOUT ACHIEVEMENTS'),
            const SizedBox(height: 9),
            FutureBuilder<List<WorkoutRecord>>(
              future: records,
              builder: (context, result) {
                final list = result.data ?? <WorkoutRecord>[];
                final totalMinutes = list.fold<int>(0, (sum, item) => sum + item.minutes);
                return Row(children: [
                  Expanded(child: _bigStat('TOTAL WORKOUTS', '${list.length}', Icons.fitness_center_rounded)),
                  const SizedBox(width: 8),
                  Expanded(child: _bigStat('TOTAL TIME', '${totalMinutes}m', Icons.timer_outlined)),
                  const SizedBox(width: 8),
                  Expanded(child: _bigStat('BEST STREAK', '${_bestStreak(list)}d', Icons.local_fire_department_rounded)),
                ]);
              },
            ),
          ],
        );
      },
    );
  }

  Widget _roundAction(IconData icon, VoidCallback onTap) => Container(
    decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white12)),
    child: IconButton(onPressed: onTap, icon: Icon(icon, color: AppColors.orange, size: 21)),
  );

  Widget _sectionTitle(String value) => Text(value, style: TextStyle(color: AppColors.orange, fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.w900));

  Widget _personalMetric(String label, String value) => GlassCard(
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 5),
    child: Column(children: [
      Text(label, style: TextStyle(color: AppColors.muted, fontSize: 9, letterSpacing: .6, fontWeight: FontWeight.w800)),
      const SizedBox(height: 7),
      FittedBox(child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800))),
    ]),
  );

  Widget _bigStat(String label, String value, IconData icon) => GlassCard(
    padding: const EdgeInsets.all(12),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: AppColors.orange, size: 17),
      const SizedBox(height: 9),
      Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
      const SizedBox(height: 3),
      Text(label, style: TextStyle(color: AppColors.muted, fontSize: 8, letterSpacing: .5, fontWeight: FontWeight.w800)),
    ]),
  );

  Widget _detail(IconData icon, String label, String value) => Row(children: [
    Icon(icon, color: AppColors.orange, size: 18),
    const SizedBox(width: 11),
    Expanded(child: Text(label, style: TextStyle(color: AppColors.muted, fontSize: 11))),
    const SizedBox(width: 8),
    Flexible(child: Text(value, textAlign: TextAlign.right, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700))),
  ]);

  int _bestStreak(List<WorkoutRecord> items) {
    if (items.isEmpty) return 0;
    final days = items.map((r) => DateTime(r.date.year, r.date.month, r.date.day)).toSet().toList()..sort();
    var best = 1;
    var current = 1;
    for (var i = 1; i < days.length; i++) {
      if (days[i].difference(days[i - 1]).inDays == 1) {
        current++;
      } else {
        current = 1;
      }
      if (current > best) best = current;
    }
    return best;
  }
}
