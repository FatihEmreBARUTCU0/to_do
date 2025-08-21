import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/habit.dart';

class HabitRepository {
  final SharedPreferences _prefs;
  static const String _key = 'habits';

  HabitRepository(this._prefs);

  Future<List<Habit>> loadHabits() async {
    final jsonString = _prefs.getString(_key);
    if (jsonString == null) {
      return _createSampleHabits();
    }

    try {
      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList.map((json) => Habit.fromJson(json)).toList();
    } catch (e) {
      return _createSampleHabits();
    }
  }

  Future<void> saveHabits(List<Habit> habits) async {
    final jsonString = json.encode(habits.map((h) => h.toJson()).toList());
    await _prefs.setString(_key, jsonString);
  }

  Future<void> addHabit(Habit habit) async {
    final habits = await loadHabits();
    habits.add(habit);
    await saveHabits(habits);
  }

  Future<void> updateHabit(Habit updatedHabit) async {
    final habits = await loadHabits();
    final index = habits.indexWhere((h) => h.id == updatedHabit.id);
    if (index != -1) {
      habits[index] = updatedHabit;
      await saveHabits(habits);
    }
  }

  Future<void> deleteHabit(String habitId) async {
    final habits = await loadHabits();
    habits.removeWhere((h) => h.id == habitId);
    await saveHabits(habits);
  }

  String exportToJson(List<Habit> habits) {
    return json.encode(habits.map((h) => h.toJson()).toList());
  }

  List<Habit> importFromJson(String jsonString) {
    final List<dynamic> jsonList = json.decode(jsonString);
    return jsonList.map((json) => Habit.fromJson(json)).toList();
  }

  List<Habit> _createSampleHabits() {
    return [
      Habit(
        id: DateTime.now().microsecondsSinceEpoch.toRadixString(36),
        name: 'Drink Water',
      ),
      Habit(
        id: (DateTime.now().microsecondsSinceEpoch + 1).toRadixString(36),
        name: 'Read a Book',
      ),
      Habit(
        id: (DateTime.now().microsecondsSinceEpoch + 2).toRadixString(36),
        name: 'Exercise',
      ),
    ];
  }
}