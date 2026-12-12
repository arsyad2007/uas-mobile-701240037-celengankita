import '../models/saving_entry.dart';
import 'package:flutter/foundation.dart';

import '../models/goal.dart';
import '../services/database_helper.dart';

enum LoadState { loading, loaded, error }

class GoalProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<Goal> _goals = [];
  LoadState _state = LoadState.loading;
  String? _error;

  List<Goal> get goals => List.unmodifiable(_goals);
  LoadState get state => _state;
  String? get error => _error;
  int get totalSaved => _goals.fold(0, (sum, g) => sum + g.savedAmount);

  List<SavingEntry> _entries = [];
  List<SavingEntry> get entries => List.unmodifiable(_entries);

  Future<void> loadEntries(int goalId) async {
    _entries = await _db.getEntries(goalId);
    notifyListeners();
  }

  Future<void> addEntry(SavingEntry entry) async {
    await _db.insertEntry(entry);
    _entries = await _db.getEntries(entry.goalId);
    await _fetch(); // hitung ulang total tabungan tiap target
  }

  Future<void> deleteEntry(SavingEntry entry) async {
    await _db.deleteEntry(entry.id!);
    _entries = await _db.getEntries(entry.goalId);
    await _fetch();
  }

  /// Dipanggil saat pertama kali buka aplikasi atau tombol "Coba lagi".
  Future<void> loadGoals() async {
    _state = LoadState.loading;
    notifyListeners();
    await _fetch();
  }

  Future<void> addGoal(Goal goal) async {
    await _db.insertGoal(goal);
    await _fetch();
  }

  Future<void> updateGoal(Goal goal) async {
    await _db.updateGoal(goal);
    await _fetch();
  }

  Future<void> deleteGoal(int id) async {
    await _db.deleteGoal(id);
    await _fetch();
  }

  Future<void> _fetch() async {
    try {
      _goals = await _db.getGoals();
      _state = LoadState.loaded;
      _error = null;
    } catch (e) {
      _error = e.toString();
      _state = LoadState.error;
    }
    notifyListeners();
  }
}