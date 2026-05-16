import 'package:flutter/foundation.dart';
import '../database/database_helper.dart';
import '../models/problem.dart';

class SavedSolutionsProvider with ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<Map<String, dynamic>> _saved = [];
  bool _isLoading = false;

  List<Map<String, dynamic>> get savedSolutions => _saved;
  bool get isLoading => _isLoading;

  Future<void> loadSaved() async {
    _isLoading = true;
    notifyListeners();
    try {
      _saved = await _db.getSavedSolutions();
    } catch (_) {
      _saved = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> saveSolution(int problemId) async {
    await _db.saveSolution(problemId);
    await loadSaved();
  }

  Future<void> removeSolution(int problemId) async {
    await _db.removeSavedSolution(problemId);
    await loadSaved();
  }

  bool isSaved(int problemId) {
    return _saved.any((s) => s['problemId'] == problemId);
  }

  Future<Problem?> getProblem(int problemId) async {
    return await _db.getProblemById(problemId);
  }
}
