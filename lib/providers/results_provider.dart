import 'package:flutter/foundation.dart';
import '../models/exam_result.dart';
import '../services/database_service.dart';

class ResultsProvider with ChangeNotifier {
  List<ExamResult> _results = [];
  bool _isLoading = false;

  List<ExamResult> get results => _results;
  bool get isLoading => _isLoading;

  int get totalExamsTaken => _results.length;
  
  double get averageScore {
    if (_results.isEmpty) return 0;
    final total = _results.fold<double>(0, (sum, result) => sum + result.percentage);
    return total / _results.length;
  }

  int get totalCorrectAnswers => _results.fold(0, (sum, result) => sum + result.correctAnswers);

  Future<void> loadResults() async {
    _isLoading = true;
    notifyListeners();

    _results = await DatabaseService.instance.getAllExamResults();

    _isLoading = false;
    notifyListeners();
  }

  List<ExamResult> getResultsByExamId(String examId) {
    return _results.where((result) => result.examId == examId).toList();
  }
}
