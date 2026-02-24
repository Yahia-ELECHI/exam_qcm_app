import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/exam_result.dart';
import '../models/question.dart';
import '../providers/exam_provider.dart';
import '../providers/results_provider.dart';
import 'home_screen.dart';
import 'review_screen.dart';
import 'exam_taking_screen.dart';

class ExamResultScreen extends StatefulWidget {
  final ExamResult result;
  final List<Question> questions; // Questions de la session
  final Map<String, Set<int>>? fullUserAnswers; // Réponses complètes (incluant choix multiples)

  const ExamResultScreen({
    super.key, 
    required this.result,
    required this.questions,
    this.fullUserAnswers,
  });

  @override
  State<ExamResultScreen> createState() => _ExamResultScreenState();
}

class _ExamResultScreenState extends State<ExamResultScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _scaleAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    );
    _animationController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ResultsProvider>(context, listen: false).loadResults();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isPassed = widget.result.isPassed;

    return WillPopScope(
      onWillPop: () async {
        _navigateToHome();
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Résultats'),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: _navigateToHome,
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              ScaleTransition(
                scale: _scaleAnimation,
                child: Container(
                  padding: const EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: isPassed
                          ? [const Color(0xFF10B981), const Color(0xFF059669)]
                          : [const Color(0xFFEF4444), const Color(0xFFDC2626)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (isPassed ? const Color(0xFF10B981) : const Color(0xFFEF4444)).withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Icon(
                    isPassed ? Icons.check_circle : Icons.error,
                    size: 80,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                isPassed ? 'Félicitations !' : 'Pas encore réussi',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: isPassed ? Colors.green : Colors.red,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                isPassed
                    ? 'Vous avez réussi l\'examen'
                    : 'Continuez à vous entraîner',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 32),
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Text(
                        '${widget.result.percentage.toStringAsFixed(1)}%',
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Score final',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatItem(
                            context,
                            Icons.check_circle,
                            widget.result.correctAnswers.toString(),
                            'Correctes',
                            Colors.green,
                          ),
                          _buildStatItem(
                            context,
                            Icons.cancel,
                            widget.result.wrongAnswers.toString(),
                            'Incorrectes',
                            Colors.red,
                          ),
                          _buildStatItem(
                            context,
                            Icons.remove_circle,
                            widget.result.skippedAnswers.toString(),
                            'Sautées',
                            Colors.orange,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildInfoRow(
                        context,
                        Icons.quiz,
                        'Questions totales',
                        widget.result.totalQuestions.toString(),
                      ),
                      const Divider(),
                      _buildInfoRow(
                        context,
                        Icons.timer,
                        'Temps écoulé',
                        '${widget.result.timeTaken} min',
                      ),
                      const Divider(),
                      _buildInfoRow(
                        context,
                        Icons.calendar_today,
                        'Date',
                        _formatDate(widget.result.completedAt),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),
              // Boutons circulaires modernes en grille
              Wrap(
                spacing: 20,
                runSpacing: 20,
                alignment: WrapAlignment.center,
                children: [
                  _buildCircularButton(
                    context: context,
                    icon: Icons.visibility,
                    label: 'Revoir tout',
                    gradient: const LinearGradient(
                      colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ReviewScreen(
                            questions: widget.questions,
                            userAnswers: widget.result.userAnswers,
                          ),
                        ),
                      );
                    },
                  ),
                  _buildCircularButton(
                    context: context,
                    icon: Icons.refresh,
                    label: 'Recommencer',
                    gradient: const LinearGradient(
                      colors: [Color(0xFF10B981), Color(0xFF059669)],
                    ),
                    onPressed: () async {
                      final examProvider = Provider.of<ExamProvider>(context, listen: false);
                      await examProvider.loadExams();
                      final exam = examProvider.exams.firstWhere(
                        (e) => e.id == widget.result.examId,
                        orElse: () => examProvider.exams.first,
                      );
                      final originalConfig = examProvider.currentConfig;
                      await examProvider.startExam(exam, config: originalConfig);
                      if (mounted) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ExamTakingScreen(
                              exam: exam,
                              config: originalConfig,
                            ),
                          ),
                        );
                      }
                    },
                  ),
                  if (widget.result.wrongAnswers > 0)
                    _buildCircularButton(
                      context: context,
                      icon: Icons.error_outline,
                      label: 'Voir erreurs\n(${widget.result.wrongAnswers})',
                      gradient: const LinearGradient(
                        colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
                      ),
                      onPressed: () {
                        final wrongQuestions = widget.questions.where((question) {
                          if (widget.fullUserAnswers != null) {
                            final userAnswerSet = widget.fullUserAnswers![question.id];
                            if (userAnswerSet == null) return false;
                            final correctAnswerSet = question.correctAnswerIndices.toSet();
                            return !(userAnswerSet.length == correctAnswerSet.length &&
                                userAnswerSet.every((e) => correctAnswerSet.contains(e)));
                          } else {
                            final userAnswer = widget.result.userAnswers[question.id];
                            if (userAnswer == null) return false;
                            return !question.correctAnswerIndices.contains(userAnswer);
                          }
                        }).toList();
                        
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ReviewScreen(
                              questions: wrongQuestions,
                              userAnswers: widget.result.userAnswers,
                            ),
                          ),
                        );
                      },
                    ),
                  if (widget.result.wrongAnswers > 0)
                    _buildCircularButton(
                      context: context,
                      icon: Icons.replay,
                      label: 'Refaire\nerreurs',
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF6B35), Color(0xFFF59E0B)],
                      ),
                      onPressed: () async {
                        final examProvider = Provider.of<ExamProvider>(context, listen: false);
                        final wrongQuestions = widget.questions.where((question) {
                          if (widget.fullUserAnswers != null) {
                            final userAnswerSet = widget.fullUserAnswers![question.id];
                            if (userAnswerSet == null) return false;
                            final correctAnswerSet = question.correctAnswerIndices.toSet();
                            return !(userAnswerSet.length == correctAnswerSet.length &&
                                userAnswerSet.every((e) => correctAnswerSet.contains(e)));
                          } else {
                            final userAnswer = widget.result.userAnswers[question.id];
                            if (userAnswer == null) return false;
                            return !question.correctAnswerIndices.contains(userAnswer);
                          }
                        }).toList();
                        
                        if (wrongQuestions.isEmpty) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Aucune question incorrecte à refaire')),
                            );
                          }
                          return;
                        }
                        
                        await examProvider.loadExams();
                        final exam = examProvider.exams.firstWhere(
                          (e) => e.id == widget.result.examId,
                          orElse: () => examProvider.exams.first,
                        );
                        await examProvider.startExam(exam, specificQuestions: wrongQuestions);
                        
                        if (mounted) {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ExamTakingScreen(
                                exam: exam,
                                config: null,
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  _buildCircularButton(
                    context: context,
                    icon: Icons.home,
                    label: 'Accueil',
                    gradient: const LinearGradient(
                      colors: [Color(0xFF64748B), Color(0xFF475569)],
                    ),
                    onPressed: _navigateToHome,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToHome() {
    final examProvider = Provider.of<ExamProvider>(context, listen: false);
    examProvider.resetExam();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (route) => false,
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    IconData icon,
    String value,
    String label,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(BuildContext context, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Widget _buildCircularButton({
    required BuildContext context,
    required IconData icon,
    required String label,
    required Gradient gradient,
    required VoidCallback onPressed,
  }) {
    return Column(
      children: [
        Material(
          elevation: 8,
          shape: const CircleBorder(),
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: gradient,
              boxShadow: [
                BoxShadow(
                  color: gradient.colors.first.withOpacity(0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onPressed,
                customBorder: const CircleBorder(),
                child: Center(
                  child: Icon(
                    icon,
                    size: 40,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: 100,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }
}
