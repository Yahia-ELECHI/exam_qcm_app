class ExamResult {
  final String id;
  final String examId;
  final String examTitle;
  final DateTime completedAt;
  final int score;
  final int totalQuestions;
  final int correctAnswers;
  final int wrongAnswers;
  final int skippedAnswers;
  final int timeTaken;
  final Map<String, int> userAnswers;
  final int passingScore; // Score de passage en pourcentage

  ExamResult({
    required this.id,
    required this.examId,
    required this.examTitle,
    required this.completedAt,
    required this.score,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.wrongAnswers,
    required this.skippedAnswers,
    required this.timeTaken,
    required this.userAnswers,
    this.passingScore = 70, // Par défaut 70%
  });

  double get percentage => (score / totalQuestions) * 100;

  bool get isPassed => percentage >= passingScore;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'examId': examId,
      'examTitle': examTitle,
      'completedAt': completedAt.toIso8601String(),
      'score': score,
      'totalQuestions': totalQuestions,
      'correctAnswers': correctAnswers,
      'wrongAnswers': wrongAnswers,
      'skippedAnswers': skippedAnswers,
      'timeTaken': timeTaken,
      'userAnswers': userAnswers.entries.map((e) => '${e.key}:${e.value}').join('|||'),
      'passingScore': passingScore,
    };
  }

  factory ExamResult.fromMap(Map<String, dynamic> map) {
    Map<String, int> answers = {};
    if (map['userAnswers'] != null && map['userAnswers'].isNotEmpty) {
      final parts = (map['userAnswers'] as String).split('|||');
      for (var part in parts) {
        final kv = part.split(':');
        if (kv.length == 2) {
          answers[kv[0]] = int.parse(kv[1]);
        }
      }
    }

    return ExamResult(
      id: map['id'],
      examId: map['examId'],
      examTitle: map['examTitle'],
      completedAt: DateTime.parse(map['completedAt']),
      score: map['score'],
      totalQuestions: map['totalQuestions'],
      correctAnswers: map['correctAnswers'],
      wrongAnswers: map['wrongAnswers'],
      skippedAnswers: map['skippedAnswers'],
      timeTaken: map['timeTaken'],
      userAnswers: answers,
      passingScore: map['passingScore'] as int? ?? 70,
    );
  }
}
