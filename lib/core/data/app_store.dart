import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../config/app_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class WorkoutSetEntry {
  const WorkoutSetEntry({required this.exercise, required this.setNumber, required this.weightKg, required this.reps});
  final String exercise;
  final int setNumber;
  final int weightKg;
  final int reps;

  Map<String, dynamic> toJson() => {'exercise': exercise, 'setNumber': setNumber, 'weightKg': weightKg, 'reps': reps};
  factory WorkoutSetEntry.fromJson(Map<String, dynamic> json) => WorkoutSetEntry(
    exercise: json['exercise'] as String? ?? 'Exercise',
    setNumber: (json['setNumber'] as num?)?.toInt() ?? 1,
    weightKg: (json['weightKg'] as num?)?.toInt() ?? 0,
    reps: (json['reps'] as num?)?.toInt() ?? 0,
  );
}

class WorkoutRecord {
  WorkoutRecord({required this.id, required this.title, required this.date, required this.minutes, required this.exercises, required this.totalSets, this.setLogs = const []});
  final String id;
  final String title;
  final DateTime date;
  final int minutes;
  final List<String> exercises;
  final int totalSets;
  final List<WorkoutSetEntry> setLogs;

  int get totalRepetitions => setLogs.fold<int>(0, (sum, entry) => sum + entry.reps);
  int get totalVolumeKg => setLogs.fold<int>(0, (sum, entry) => sum + (entry.weightKg * entry.reps));
  int get heaviestLoggedWeightKg => setLogs.fold<int>(0, (best, entry) => entry.weightKg > best ? entry.weightKg : best);

  Map<String, dynamic> toJson() => {
    'id': id, 'title': title, 'date': date.toIso8601String(),
    'minutes': minutes, 'exercises': exercises, 'totalSets': totalSets,
    'setLogs': setLogs.map((e) => e.toJson()).toList(),
  };

  factory WorkoutRecord.fromJson(Map<String, dynamic> json) => WorkoutRecord(
    id: json['id'] as String,
    title: json['title'] as String,
    date: DateTime.parse(json['date'] as String),
    minutes: (json['minutes'] as num).toInt(),
    exercises: List<String>.from(json['exercises'] as List? ?? const []),
    totalSets: (json['totalSets'] as num?)?.toInt() ?? 0,
    setLogs: (json['setLogs'] as List? ?? const []).map((e) => WorkoutSetEntry.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
  );
}

class AppStore {
  static const _uuid = Uuid();
  static const _profileFields = ['name', 'email', 'goal', 'height', 'weight', 'age', 'gender', 'activity', 'environment'];

  static SupabaseClient get _db => Supabase.instance.client;
  static bool get _online => AppConfig.supabaseEnabled && _db.auth.currentUser != null;

  static Future<List<WorkoutRecord>> workouts() async {
    if (_online) {
      final rows = await _db.from('workouts').select('*, workout_sets(*)').order('date', ascending: false);
      return rows.map((row) {
        final sets = List<Map<String, dynamic>>.from(row['workout_sets'] as List);
        sets.sort((a, b) => (a['id'] as int).compareTo(b['id'] as int));
        return WorkoutRecord.fromJson({
          'id': row['id'],
          'title': row['title'],
          'date': DateTime.parse(row['date'] as String).toLocal().toIso8601String(),
          'minutes': row['minutes'],
          'exercises': row['exercises'],
          'totalSets': row['total_sets'],
          'setLogs': sets.map((e) => {'exercise': e['exercise'], 'setNumber': e['set_number'], 'weightKg': e['weight_kg'], 'reps': e['reps']}).toList(),
        });
      }).toList();
    }
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('workouts') ?? '[]';
    return (jsonDecode(raw) as List).map((e) => WorkoutRecord.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  static Future<String> saveWorkout({required String title, required int minutes, required List<String> exercises, required int totalSets, List<WorkoutSetEntry> setLogs = const []}) async {
    final record = WorkoutRecord(id: _uuid.v4(), title: title, date: DateTime.now(), minutes: minutes, exercises: exercises, totalSets: totalSets, setLogs: setLogs);
    if (_online) {
      await _db.from('workouts').insert({
        'id': record.id,
        'title': title,
        'date': record.date.toUtc().toIso8601String(),
        'minutes': minutes,
        'exercises': exercises,
        'total_sets': totalSets,
      });
      if (setLogs.isNotEmpty) {
        try {
          await _db.from('workout_sets').insert(setLogs.map((e) => {
            'workout_id': record.id,
            'exercise': e.exercise,
            'set_number': e.setNumber,
            'weight_kg': e.weightKg,
            'reps': e.reps,
          }).toList());
        } catch (_) {
          // Do not leave a half-saved workout behind.
          await _db.from('workouts').delete().eq('id', record.id);
          rethrow;
        }
      }
      return record.id;
    }
    final prefs = await SharedPreferences.getInstance();
    final all = await workouts();
    all.insert(0, record);
    await prefs.setString('workouts', jsonEncode(all.map((e) => e.toJson()).toList()));
    return record.id;
  }

  static Future<void> removeWorkout(String id) async {
    if (_online) {
      await _db.from('workouts').delete().eq('id', id);
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final all = await workouts();
    all.removeWhere((record) => record.id == id);
    await prefs.setString('workouts', jsonEncode(all.map((e) => e.toJson()).toList()));
  }

  static Future<Set<String>> savedExercises() async {
    if (_online) {
      final rows = await _db.from('saved_exercises').select('exercise_name');
      return rows.map((row) => row['exercise_name'] as String).toSet();
    }
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList('saved_exercises') ?? const <String>[]).toSet();
  }

  /// Toggles a saved exercise and returns its new saved state.
  static Future<bool> toggleSavedExercise(String exerciseName) async {
    final saved = await savedExercises();
    final isNowSaved = !saved.remove(exerciseName);
    if (isNowSaved) saved.add(exerciseName);
    if (_online) {
      if (isNowSaved) {
        await _db.from('saved_exercises').upsert({'user_id': _db.auth.currentUser!.id, 'exercise_name': exerciseName});
      } else {
        await _db.from('saved_exercises').delete().eq('exercise_name', exerciseName);
      }
      return isNowSaved;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('saved_exercises', saved.toList()..sort());
    return isNowSaved;
  }

  static Future<Map<String, String>> profile() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'name': prefs.getString('profile_name') ?? 'Athlete',
      'email': prefs.getString('profile_email') ?? 'you@example.com',
      'goal': prefs.getString('profile_goal') ?? 'Build consistency',
      'height': prefs.getString('profile_height') ?? 'Not set',
      'weight': prefs.getString('profile_weight') ?? 'Not set',
      'age': prefs.getString('profile_age') ?? 'Not set',
      'gender': prefs.getString('profile_gender') ?? 'Not set',
      'activity': prefs.getString('profile_activity') ?? 'Not set',
      'environment': prefs.getString('profile_environment') ?? 'Not set',
    };
  }

  static Future<void> saveProfile(String name, String email, String goal) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_name', name);
    await prefs.setString('profile_email', email);
    await prefs.setString('profile_goal', goal);
    await uploadProfile();
  }

  /// Copies the profile stored on this device to Supabase.
  static Future<void> uploadProfile() async {
    if (!_online) return;
    final prefs = await SharedPreferences.getInstance();
    await _db.from('profiles').upsert({
      'id': _db.auth.currentUser!.id,
      for (final field in _profileFields)
        if (prefs.getString('profile_$field') != null) field: prefs.getString('profile_$field'),
    });
  }

  /// Copies the signed-in user's profile from Supabase to this device.
  static Future<void> downloadProfile() async {
    if (!_online) return;
    final user = _db.auth.currentUser!;
    final row = await _db.from('profiles').select().eq('id', user.id).maybeSingle();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_email', user.email ?? '');
    final name = user.userMetadata?['name'] as String?;
    if (name != null) await prefs.setString('profile_name', name);
    for (final field in _profileFields) {
      final value = row?[field] as String?;
      if (value != null) await prefs.setString('profile_$field', value);
    }
  }

  /// Removes one user's details from the device when they log out.
  static Future<void> clearLocalProfile() async {
    final prefs = await SharedPreferences.getInstance();
    for (final field in _profileFields) {
      await prefs.remove('profile_$field');
    }
  }
}
