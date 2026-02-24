import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/exam.dart';
import '../models/question.dart';
import '../models/exam_result.dart';
import '../models/exam_session_config.dart';
import '../services/database_service.dart';
import 'package:uuid/uuid.dart';

class ExamProvider with ChangeNotifier {
  List<Exam> _exams = [];
  List<Question> _currentQuestions = [];
  final Map<String, Set<int>> _userAnswers = {}; // Changé pour Set<int>
  int _currentQuestionIndex = 0;
  DateTime? _examStartTime;
  bool _isLoading = false;
  ExamSessionConfig? _currentConfig; // Configuration de la session en cours

  List<Exam> get exams => _exams;
  List<Question> get currentQuestions => _currentQuestions;
  Map<String, Set<int>> get userAnswers => _userAnswers;
  int get currentQuestionIndex => _currentQuestionIndex;
  bool get isLoading => _isLoading;
  ExamSessionConfig? get currentConfig => _currentConfig; // Accès à la config courante
  Question? get currentQuestion => _currentQuestions.isNotEmpty && _currentQuestionIndex < _currentQuestions.length
      ? _currentQuestions[_currentQuestionIndex]
      : null;

  Future<void> loadExams() async {
    _isLoading = true;
    notifyListeners();

    _exams = await DatabaseService.instance.getAllExams();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> startExam(Exam exam, {ExamSessionConfig? config, List<Question>? specificQuestions}) async {
    _isLoading = true;
    _currentConfig = config; // Sauvegarder la configuration
    notifyListeners();

    // Charger toutes les questions de l'examen (ou utiliser les questions spécifiques)
    List<Question> allQuestions = specificQuestions ?? await DatabaseService.instance.getQuestionsByCategory(exam.category);
    
    // Assigner les numéros absolus si pas déjà assignés (questions venant de la BDD)
    if (specificQuestions == null) {
      allQuestions = allQuestions.asMap().entries.map((entry) {
        return Question(
          id: entry.value.id,
          questionText: entry.value.questionText,
          options: entry.value.options,
          correctAnswerIndices: entry.value.correctAnswerIndices,
          explanation: entry.value.explanation,
          category: entry.value.category,
          difficulty: entry.value.difficulty,
          imagePath: entry.value.imagePath,
          optionImages: entry.value.optionImages,
          absoluteNumber: entry.key + 1, // Numéro absolu (1-based)
        );
      }).toList();
    }
    
    // Si des questions spécifiques sont fournies, on ignore les filtres de config
    if (specificQuestions == null) {
      // Appliquer la plage si spécifiée
      if (config?.questionStart != null && config?.questionEnd != null) {
        final start = config!.questionStart! - 1; // Convertir en index 0-based
        final end = config.questionEnd!;
        if (start >= 0 && end <= allQuestions.length && start < end) {
          allQuestions = allQuestions.sublist(start, end);
        }
      }
      
      // Appliquer le nombre de questions si spécifié
      if (config?.questionCount != null && config!.questionCount! < allQuestions.length) {
        allQuestions.shuffle(Random());
        allQuestions = allQuestions.take(config.questionCount!).toList();
      }
    }
    
    // Mélanger les questions si demandé
    if (config?.shuffleQuestions ?? false) {
      allQuestions.shuffle(Random());
    }
    
    // Mélanger les options si demandé
    if (config?.shuffleOptions ?? false) {
      allQuestions = allQuestions.map((q) {
        final shuffledOptions = List<String>.from(q.options);
        final originalToShuffled = <int, int>{};
        
        // Créer un mapping des indices originaux vers les nouveaux
        for (int i = 0; i < q.options.length; i++) {
          originalToShuffled[i] = i;
        }
        
        // Mélanger en maintenant le mapping
        final indices = List.generate(shuffledOptions.length, (i) => i);
        indices.shuffle(Random());
        
        final newOptions = indices.map((i) => q.options[i]).toList();
        final newCorrectIndices = q.correctAnswerIndices.map((oldIndex) {
          return indices.indexOf(oldIndex);
        }).toList();
        
        List<String?>? newOptionImages;
        if (q.optionImages != null) {
          newOptionImages = indices.map((i) => q.optionImages![i]).toList();
        }
        
        return Question(
          id: q.id,
          questionText: q.questionText,
          options: newOptions,
          correctAnswerIndices: newCorrectIndices,
          explanation: q.explanation,
          category: q.category,
          difficulty: q.difficulty,
          imagePath: q.imagePath,
          optionImages: newOptionImages,
          absoluteNumber: q.absoluteNumber, // Préserver le numéro absolu
        );
      }).toList();
    }
    
    _currentQuestions = allQuestions;
    _userAnswers.clear();
    _currentQuestionIndex = 0;
    _examStartTime = DateTime.now();

    _isLoading = false;
    notifyListeners();
  }

  void answerQuestion(String questionId, int answerIndex, {bool isMultipleChoice = false}) {
    if (isMultipleChoice) {
      // Toggle pour choix multiples
      if (_userAnswers[questionId] == null) {
        _userAnswers[questionId] = {answerIndex};
      } else {
        if (_userAnswers[questionId]!.contains(answerIndex)) {
          _userAnswers[questionId]!.remove(answerIndex);
          if (_userAnswers[questionId]!.isEmpty) {
            _userAnswers.remove(questionId);
          }
        } else {
          _userAnswers[questionId]!.add(answerIndex);
        }
      }
    } else {
      // Remplacement pour choix unique
      _userAnswers[questionId] = {answerIndex};
    }
    notifyListeners();
  }

  void nextQuestion() {
    if (_currentQuestionIndex < _currentQuestions.length - 1) {
      _currentQuestionIndex++;
      notifyListeners();
    }
  }

  void previousQuestion() {
    if (_currentQuestionIndex > 0) {
      _currentQuestionIndex--;
      notifyListeners();
    }
  }

  void goToQuestion(int index) {
    if (index >= 0 && index < _currentQuestions.length) {
      _currentQuestionIndex = index;
      notifyListeners();
    }
  }

  Future<ExamResult> submitExam(Exam exam) async {
    final timeTaken = DateTime.now().difference(_examStartTime!).inMinutes;
    
    int correctAnswers = 0;
    int wrongAnswers = 0;
    int skippedAnswers = 0;

    for (var question in _currentQuestions) {
      if (_userAnswers.containsKey(question.id)) {
        final userAnswerSet = _userAnswers[question.id]!;
        final correctAnswerSet = question.correctAnswerIndices.toSet();
        
        // Vérifier si les réponses correspondent exactement
        if (userAnswerSet.length == correctAnswerSet.length &&
            userAnswerSet.every((e) => correctAnswerSet.contains(e))) {
          correctAnswers++;
        } else {
          wrongAnswers++;
        }
      } else {
        skippedAnswers++;
      }
    }

    // Convertir Map<String, Set<int>> en Map<String, int> pour compatibilité
    final userAnswersCompat = _userAnswers.map(
      (key, value) => MapEntry(key, value.first),
    );

    final result = ExamResult(
      id: const Uuid().v4(),
      examId: exam.id,
      examTitle: exam.title,
      completedAt: DateTime.now(),
      score: correctAnswers,
      totalQuestions: _currentQuestions.length,
      correctAnswers: correctAnswers,
      wrongAnswers: wrongAnswers,
      skippedAnswers: skippedAnswers,
      timeTaken: timeTaken,
      userAnswers: userAnswersCompat,
      passingScore: _currentConfig?.passingScore ?? 70,
    );

    await DatabaseService.instance.saveExamResult(result);
    return result;
  }

  void resetExam() {
    _currentQuestions.clear();
    _userAnswers.clear();
    _currentQuestionIndex = 0;
    _examStartTime = null;
    notifyListeners();
  }
}
