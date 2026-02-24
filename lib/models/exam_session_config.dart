class ExamSessionConfig {
  final int? durationMinutes; // null = illimité
  final int? questionStart; // null = depuis le début
  final int? questionEnd; // null = jusqu'à la fin
  final int? questionCount; // null = toutes les questions
  final bool shuffleQuestions;
  final bool shuffleOptions;
  final bool trainingMode; // Mode entraînement : affiche les réponses après chaque question
  final int passingScore; // Score de passage en pourcentage (par défaut 70%)

  ExamSessionConfig({
    this.durationMinutes,
    this.questionStart,
    this.questionEnd,
    this.questionCount,
    this.shuffleQuestions = false,
    this.shuffleOptions = false,
    this.trainingMode = false,
    this.passingScore = 70,
  });

  ExamSessionConfig copyWith({
    int? durationMinutes,
    int? questionStart,
    int? questionEnd,
    int? questionCount,
    bool? shuffleQuestions,
    bool? shuffleOptions,
    bool? trainingMode,
    int? passingScore,
  }) {
    return ExamSessionConfig(
      durationMinutes: durationMinutes ?? this.durationMinutes,
      questionStart: questionStart ?? this.questionStart,
      questionEnd: questionEnd ?? this.questionEnd,
      questionCount: questionCount ?? this.questionCount,
      shuffleQuestions: shuffleQuestions ?? this.shuffleQuestions,
      shuffleOptions: shuffleOptions ?? this.shuffleOptions,
      trainingMode: trainingMode ?? this.trainingMode,
      passingScore: passingScore ?? this.passingScore,
    );
  }
}
