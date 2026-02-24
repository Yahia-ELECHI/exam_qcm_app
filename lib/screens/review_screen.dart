import 'package:flutter/material.dart';
import '../models/question.dart';

class ReviewScreen extends StatefulWidget {
  final List<Question> questions;
  final Map<String, int> userAnswers; // Legacy format

  const ReviewScreen({
    super.key,
    required this.questions,
    required this.userAnswers,
  });

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final question = widget.questions[_currentIndex];
    final userAnswer = widget.userAnswers[question.id];
    
    // Pour choix multiples, vérifier si toutes les réponses sont correctes
    bool isCorrect;
    if (question.isMultipleChoice) {
      // Legacy: on ne peut pas vérifier correctement les multiples avec int
      isCorrect = userAnswer != null && question.correctAnswerIndices.contains(userAnswer);
    } else {
      isCorrect = userAnswer == question.correctAnswerIndex;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Révision ${_currentIndex + 1}/${widget.questions.length}'),
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: (_currentIndex + 1) / widget.questions.length,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isCorrect ? Colors.green[50] : Colors.red[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isCorrect ? Colors.green : Colors.red,
                        width: 2,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isCorrect ? Icons.check_circle : Icons.cancel,
                          color: isCorrect ? Colors.green : Colors.red,
                          size: 32,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            isCorrect ? 'Réponse correcte !' : 'Réponse incorrecte',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: isCorrect ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    question.questionText,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ...List.generate(
                    question.options.length,
                    (index) => _buildOptionCard(
                      context,
                      question,
                      question.options[index],
                      index,
                      userAnswer == index,
                      question.correctAnswerIndices.contains(index),
                    ),
                  ),
                  if (question.explanation != null && question.explanation!.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFF6366F1).withOpacity(0.1),
                            const Color(0xFF8B5CF6).withOpacity(0.1),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF6366F1).withOpacity(0.3),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.lightbulb_outline, color: Color(0xFF6366F1), size: 22),
                              SizedBox(width: 8),
                              Text(
                                'Explication',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF6366F1),
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            question.explanation!,
                            style: const TextStyle(
                              color: Color(0xFF475569),
                              height: 1.6,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  spreadRadius: 1,
                  blurRadius: 5,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: Row(
              children: [
                if (_currentIndex > 0)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        setState(() {
                          _currentIndex--;
                        });
                      },
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Précédent'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                if (_currentIndex > 0) const SizedBox(width: 16),
                Expanded(
                  child: _currentIndex < widget.questions.length - 1
                      ? ElevatedButton.icon(
                          onPressed: () {
                            setState(() {
                              _currentIndex++;
                            });
                          },
                          icon: const Icon(Icons.arrow_forward),
                          label: const Text('Suivant'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        )
                      : ElevatedButton.icon(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.check),
                          label: const Text('Terminer'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionCard(
    BuildContext context,
    Question question,
    String option,
    int index,
    bool isUserAnswer,
    bool isCorrectAnswer,
  ) {
    Color? backgroundColor;
    Color? borderColor;
    IconData? icon;
    Color? iconColor;

    if (isCorrectAnswer) {
      backgroundColor = const Color(0xFFD1FAE5);
      borderColor = const Color(0xFF10B981);
      icon = Icons.check_circle;
      iconColor = const Color(0xFF10B981);
    } else if (isUserAnswer && !isCorrectAnswer) {
      backgroundColor = const Color(0xFFFEE2E2);
      borderColor = const Color(0xFFEF4444);
      icon = Icons.cancel;
      iconColor = const Color(0xFFEF4444);
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: isUserAnswer || isCorrectAnswer ? 4 : 1,
      color: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: borderColor ?? Colors.transparent,
          width: 2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isCorrectAnswer
                    ? const Color(0xFF10B981)
                    : isUserAnswer
                        ? const Color(0xFFEF4444)
                        : Colors.grey[200],
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  String.fromCharCode(65 + index),
                  style: TextStyle(
                    color: (isUserAnswer || isCorrectAnswer) ? Colors.white : Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                option,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            if (icon != null)
              Icon(
                icon,
                color: iconColor,
              ),
          ],
        ),
      ),
    );
  }
}
