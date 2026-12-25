import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/data/app_store.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_back_button.dart';
import '../onboarding/onboarding_screen.dart';
import '../shell/app_shell.dart';

/// Three-step profile setup translated from the supplied Google Stitch screen.
/// Profile values are stored locally for recommendations; backend sync can be connected later.
class FitnessProfileSetupScreen extends StatefulWidget {
  const FitnessProfileSetupScreen({super.key, this.editMode = false});
  final bool editMode;

  @override
  State<FitnessProfileSetupScreen> createState() => _FitnessProfileSetupScreenState();
}

class _FitnessProfileSetupScreenState extends State<FitnessProfileSetupScreen> {
  int _step = 1;
  String _gender = 'Male';
  String _goal = 'Lean Hypertrophy';
  String _activity = 'Active';
  String _environment = 'Full Commercial Gym';
  int _age = 28;
  int _height = 181;
  int _weight = 82;

  static const _muted = Color(0xFFA6A09C);
  static const _line = Color(0x1AFFFFFF);

  @override
  void initState() {
    super.initState();
    if (widget.editMode) _loadSavedProfile();
  }

  Future<void> _loadSavedProfile() async {
    final prefs = await SharedPreferences.getInstance();
    int readNumber(String key, int fallback) {
      final value = prefs.getString(key);
      final match = RegExp(r'\d+').firstMatch(value ?? '');
      return match == null ? fallback : int.tryParse(match.group(0)!) ?? fallback;
    }
    if (!mounted) return;
    setState(() {
      _gender = prefs.getString('profile_gender') ?? _gender;
      _goal = prefs.getString('profile_goal') ?? _goal;
      _activity = prefs.getString('profile_activity') ?? _activity;
      _environment = prefs.getString('profile_environment') ?? _environment;
      _age = readNumber('profile_age', _age).clamp(13, 100).toInt();
      _height = readNumber('profile_height', _height).clamp(100, 230).toInt();
      _weight = readNumber('profile_weight', _weight).clamp(25, 250).toInt();
    });
  }

  Future<void> _saveProfileValues() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_gender', _gender);
    await prefs.setString('profile_height', '$_height cm');
    await prefs.setString('profile_weight', '$_weight kg');
    await prefs.setString('profile_age', '$_age yrs');
    await prefs.setString('profile_goal', _goal);
    await prefs.setString('profile_activity', _activity);
    await prefs.setString('profile_environment', _environment);
    try {
      await AppStore.uploadProfile();
    } catch (e) {
      debugPrint('Profile sync failed: $e');
    }
  }

  void _back() {
    if (_step > 1) {
      setState(() => _step--);
    } else if (widget.editMode) {
      Navigator.of(context).pop(false);
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      );
    }
  }

  Future<void> _next() async {
    if (_step < 3) {
      setState(() => _step++);
    } else {
      await _saveProfileValues();
      if (!mounted) return;
      if (widget.editMode) {
        Navigator.of(context).pop(true);
      } else {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const AppShell()),
          (route) => false,
        );
      }
    }
  }

  Future<void> _editMetric(String label, int value, int min, int max,
      ValueChanged<int> onChanged) async {
    int selected = value;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1B1715),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 22, 24, 28),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('SET $label', style: GoogleFonts.commissioner(
                color: _muted, fontSize: 11, fontWeight: FontWeight.w700,
                letterSpacing: 1.1)),
              const SizedBox(height: 18),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                IconButton(onPressed: selected > min
                    ? () => setSheetState(() => selected--) : null,
                  icon: const Icon(Icons.remove_circle_outline_rounded),
                  color: AppColors.orange, iconSize: 30),
                const SizedBox(width: 22),
                Text('$selected', style: GoogleFonts.sourceCodePro(
                  color: Colors.white, fontSize: 34, fontWeight: FontWeight.w700)),
                const SizedBox(width: 22),
                IconButton(onPressed: selected < max
                    ? () => setSheetState(() => selected++) : null,
                  icon: const Icon(Icons.add_circle_outline_rounded),
                  color: AppColors.orange, iconSize: 30),
              ]),
              const SizedBox(height: 18),
              SizedBox(width: double.infinity, height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.orange, foregroundColor: Colors.black,
                    shape: const StadiumBorder(), elevation: 0),
                  onPressed: () { onChanged(selected); Navigator.pop(sheetContext); },
                  child: const Text('CONFIRM', style: TextStyle(
                    fontWeight: FontWeight.w800, letterSpacing: .8)),
                )),
            ]),
          ),
        ),
      ),
    );
  }

  TextStyle get _label => GoogleFonts.commissioner(
    color: _muted, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: .65);
  TextStyle get _body => GoogleFonts.commissioner(
    color: _muted, fontSize: 13, height: 1.5);
  TextStyle get _title => GoogleFonts.archivo(
    color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(children: [
        Positioned(top: -95, left: 0, right: 0, child: Center(
          child: Container(width: 260, height: 260,
            decoration: BoxDecoration(shape: BoxShape.circle,
              gradient: RadialGradient(colors: [
                AppColors.orange.withValues(alpha: .16), Colors.transparent,
              ])),
          ),
        )),
        SafeArea(child: Center(child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 448),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: Column(children: [
              _header(),
              const SizedBox(height: 16),
              _progress(),
              Expanded(child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 26),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: _stepContent(key: ValueKey(_step)),
                ),
              )),
              _footer(),
            ]),
          ),
        ))),
      ]),
    );
  }

  Widget _header() => Row(children: [
    GlassBackButton(onPressed: _back),
    const Spacer(),
    Text('STEP 0$_step / 03', style: GoogleFonts.sourceCodePro(
      color: _muted, fontSize: 11, fontWeight: FontWeight.w700)),
    const Spacer(),
    TextButton(
      onPressed: () async {
        if (widget.editMode) {
          Navigator.of(context).pop(false);
          return;
        }
        await _saveProfileValues();
        if (!mounted) return;
        Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const AppShell()), (route) => false);
      },
      style: TextButton.styleFrom(foregroundColor: _muted, padding: EdgeInsets.zero),
      child: Text(widget.editMode ? 'Cancel' : 'Skip', style: _label),
    ),
  ]);

  Widget _roundIcon(IconData icon, VoidCallback action) => Container(
    width: 42, height: 42,
    decoration: BoxDecoration(color: AppColors.card.withValues(alpha: .78),
      shape: BoxShape.circle, border: Border.all(color: _line)),
    child: IconButton(onPressed: action, icon: Icon(icon, color: Colors.white, size: 19)),
  );

  Widget _progress() => Row(children: List.generate(3, (i) => Expanded(
    child: Container(height: 6,
      margin: EdgeInsets.only(right: i == 2 ? 0 : 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: i < _step ? LinearGradient(
          colors: [AppColors.orange, AppColors.secondaryOrange]) : null,
        color: i < _step ? null : AppColors.card,
        border: i < _step ? null : Border.all(color: _line),
      ),
    ),
  )));

  Widget _stepContent({required Key key}) {
    if (_step == 1) return _stepOne(key);
    if (_step == 2) return _stepTwo(key);
    return _stepThree(key);
  }

  Widget _intro(String heading, String subtitle) => Column(
    crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(heading, style: GoogleFonts.archivo(color: Colors.white,
        fontSize: 28, height: 1.15, fontWeight: FontWeight.w800, letterSpacing: -.55)),
      const SizedBox(height: 7), Text(subtitle, style: _body),
    ]);

  Widget _stepOne(Key key) => Column(key: key, crossAxisAlignment: CrossAxisAlignment.start, children: [
    _intro('About Your Physiology', 'Calibrates calorie burn and recovery baselines.'),
    const SizedBox(height: 28),
    Text('BIOLOGICAL SEX', style: _label), const SizedBox(height: 10),
    Row(children: [
      Expanded(child: _genderCard('Male', Icons.male_rounded)),
      const SizedBox(width: 12),
      Expanded(child: _genderCard('Female', Icons.female_rounded)),
    ]),
    const SizedBox(height: 22),
    Row(children: [
      Expanded(child: _metric('Age', _age, 'yrs', () => _editMetric('AGE', _age, 13, 100, (v) => setState(() => _age = v)))),
      const SizedBox(width: 9),
      Expanded(child: _metric('Height', _height, 'cm', () => _editMetric('HEIGHT', _height, 100, 230, (v) => setState(() => _height = v)))),
      const SizedBox(width: 9),
      Expanded(child: _metric('Weight', _weight, 'kg', () => _editMetric('WEIGHT', _weight, 25, 250, (v) => setState(() => _weight = v)))),
    ]),
  ]);

  Widget _genderCard(String value, IconData icon) {
    final selected = _gender == value;
    return InkWell(onTap: () => setState(() => _gender = value), borderRadius: BorderRadius.circular(14),
      child: Container(height: 112, decoration: BoxDecoration(
        color: AppColors.card.withValues(alpha: selected ? .88 : .72),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: selected ? AppColors.orange : _line, width: selected ? 2 : 1)),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: selected ? AppColors.orange : _muted, size: 31),
          const SizedBox(height: 8), Text(value, style: _title),
        ]),
      ));
  }

  Widget _metric(String label, int value, String unit, VoidCallback onTap) => InkWell(
    onTap: onTap, borderRadius: BorderRadius.circular(13),
    child: Container(padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 5),
      decoration: BoxDecoration(color: AppColors.card.withValues(alpha: .78),
        borderRadius: BorderRadius.circular(13), border: Border.all(color: _line)),
      child: Column(children: [
        Text(label, style: _label), const SizedBox(height: 10),
        Text('$value', style: GoogleFonts.sourceCodePro(color: Colors.white,
          fontSize: 23, fontWeight: FontWeight.w700)),
        const SizedBox(height: 3), Text(unit, style: _label.copyWith(color: AppColors.orange)),
      ]),
    ));

  Widget _stepTwo(Key key) => Column(key: key, crossAxisAlignment: CrossAxisAlignment.start, children: [
    _intro('Primary Objective', 'Select your main focus and current weekly volume.'),
    const SizedBox(height: 28), Text('FITNESS GOAL', style: _label),
    const SizedBox(height: 10),
    _choiceCard('Lean Hypertrophy', 'Build dense muscle while staying conditioned', _goal, (v) => setState(() => _goal = v)),
    const SizedBox(height: 9),
    _choiceCard('Strength & Power', 'Maximize compound barbell numbers', _goal, (v) => setState(() => _goal = v)),
    const SizedBox(height: 9),
    _choiceCard('Athletic Conditioning', 'Boost VO2 max, stamina, and fat loss', _goal, (v) => setState(() => _goal = v)),
    const SizedBox(height: 24), Text('ACTIVITY LEVEL', style: _label),
    const SizedBox(height: 10), Row(children: [
      _activityCard('Moderate'), const SizedBox(width: 8),
      _activityCard('Active'), const SizedBox(width: 8),
      _activityCard('Athlete'),
    ]),
  ]);

  Widget _choiceCard(String title, String description, String selected, ValueChanged<String> onTap) {
    final active = title == selected;
    return InkWell(onTap: () => onTap(title), borderRadius: BorderRadius.circular(13),
      child: Container(width: double.infinity, padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.card.withValues(alpha: active ? .88 : .72),
          borderRadius: BorderRadius.circular(13), border: Border.all(
            color: active ? AppColors.orange : _line, width: active ? 2 : 1)),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: _title), const SizedBox(height: 4),
            Text(description, style: _body.copyWith(fontSize: 12)),
          ])),
          const SizedBox(width: 10), Icon(active ? Icons.check_circle : Icons.radio_button_unchecked,
            color: active ? AppColors.orange : _muted, size: 21),
        ]),
      ));
  }

  Widget _activityCard(String value) {
    final active = _activity == value;
    return Expanded(child: InkWell(onTap: () => setState(() => _activity = value),
      borderRadius: BorderRadius.circular(11), child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        decoration: BoxDecoration(color: AppColors.card.withValues(alpha: active ? .88 : .72),
          borderRadius: BorderRadius.circular(11), border: Border.all(
            color: active ? AppColors.orange : _line, width: active ? 2 : 1)),
        child: Center(child: Text(value, style: GoogleFonts.commissioner(
          color: active ? Colors.white : _muted, fontSize: 11, fontWeight: FontWeight.w700))),
      )));
  }

  Widget _stepThree(Key key) => Column(key: key, crossAxisAlignment: CrossAxisAlignment.start, children: [
    _intro('Training Environment', 'Tailors your exercise library and split recommendations.'),
    const SizedBox(height: 28),
    _environmentCard('Full Commercial Gym', 'Barbells, cables, machines, and free weights', Icons.fitness_center_rounded),
    const SizedBox(height: 10),
    _environmentCard('Home Garage Gym', 'Dumbbells, bench, and pull-up rig', Icons.home_outlined),
    const SizedBox(height: 10),
    _environmentCard('Hybrid & Bodyweight', 'Calisthenics, sprints, and minimal gear', Icons.directions_run_rounded),
  ]);

  Widget _environmentCard(String title, String description, IconData icon) {
    final active = _environment == title;
    return InkWell(onTap: () => setState(() => _environment = title),
      borderRadius: BorderRadius.circular(13), child: Container(
        width: double.infinity, padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.card.withValues(alpha: active ? .88 : .72),
          borderRadius: BorderRadius.circular(13), border: Border.all(
            color: active ? AppColors.orange : _line, width: active ? 2 : 1)),
        child: Row(children: [
          Icon(icon, color: active ? AppColors.orange : _muted, size: 24),
          const SizedBox(width: 15), Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: _title), const SizedBox(height: 4),
              Text(description, style: _body.copyWith(fontSize: 12)),
            ])),
          Icon(active ? Icons.check_circle : Icons.radio_button_unchecked,
            color: active ? AppColors.orange : _muted, size: 21),
        ]),
      ));
  }

  Widget _footer() => SizedBox(width: double.infinity, height: 54,
    child: DecoratedBox(decoration: BoxDecoration(
      gradient: LinearGradient(colors: [AppColors.orange, AppColors.secondaryOrange]),
      borderRadius: BorderRadius.circular(30)),
      child: ElevatedButton(
        onPressed: _next,
        style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent,
          foregroundColor: Colors.black, shadowColor: Colors.transparent,
          shape: const StadiumBorder()),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(_step == 3 ? (widget.editMode ? 'SAVE PROFILE' : 'LAUNCH DASHBOARD') : 'CONTINUE', style: const TextStyle(
            fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: .75)),
          const SizedBox(width: 9), const Icon(Icons.arrow_forward_rounded, size: 19),
        ]),
      ),
    ));
}
