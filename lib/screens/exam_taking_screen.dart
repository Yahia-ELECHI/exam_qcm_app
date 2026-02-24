import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/exam.dart';
import '../models/question.dart';
import '../models/exam_session_config.dart';
import '../providers/exam_provider.dart';
import '../services/database_service.dart';
import '../services/tts_service.dart';
import '../services/translation_service.dart';
import 'exam_result_screen.dart';

class ExamTakingScreen extends StatefulWidget {
  final Exam exam;
  final ExamSessionConfig? config;

  const ExamTakingScreen({super.key, required this.exam, this.config});

  @override
  State<ExamTakingScreen> createState() => _ExamTakingScreenState();
}

class _ExamTakingScreenState extends State<ExamTakingScreen> {
  Timer? _timer;
  int _remainingSeconds = 0;
  bool _showAnswers = false; // État pour afficher les réponses
  bool _showReview = false; // État pour le mode entraînement (affichage après réponse)
  double _fontSize = 16.0; // Taille de police par défaut
  bool _isBold = false; // Texte en gras
  
  // États pour la traduction
  bool _isTranslated = false; // Traduction activée ou non
  bool _isTranslating = false; // En cours de traduction
  String? _translatedQuestionText; // Question traduite
  List<String>? _translatedOptions; // Options traduites
  final TtsService _ttsService = TtsService();
  bool _isSpeaking = false;

  @override
  void initState() {
    super.initState();
    
    final durationMinutes = widget.config?.durationMinutes ?? widget.exam.duration;
    _remainingSeconds = durationMinutes * 60;
    
    // Initialiser le service TTS
    _ttsService.initialize();
    
    // Démarrer l'examen après la construction du widget pour éviter setState() during build
    // MAIS seulement si l'examen n'a pas déjà été démarré (ex: via "Recommencer avec les erreurs")
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final examProvider = Provider.of<ExamProvider>(context, listen: false);
      
      // Ne démarrer l'examen que si aucune question n'est chargée
      if (examProvider.currentQuestions.isEmpty) {
        examProvider.startExam(widget.exam, config: widget.config);
      }
    });
    
    if (durationMinutes > 0) {
      _startTimer();
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        _timer?.cancel();
        _submitExam();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ttsService.stop();
    super.dispose();
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  Future<void> _submitExam() async {
    final examProvider = Provider.of<ExamProvider>(context, listen: false);
    final result = await examProvider.submitExam(widget.exam);
    
    // Sauvegarder les questions et réponses de la session avant la navigation
    final sessionQuestions = List<Question>.from(examProvider.currentQuestions);
    final fullAnswers = Map<String, Set<int>>.from(examProvider.userAnswers);
    
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ExamResultScreen(
            result: result,
            questions: sessionQuestions,
            fullUserAnswers: fullAnswers,
          ),
        ),
      );
    }
  }

  void _handleNext(ExamProvider examProvider) {
    // Arrêter la lecture en cours quand on change de question
    _ttsService.stop();
    setState(() {
      _isSpeaking = false;
      // Réinitialiser la traduction lors du changement de question
      _isTranslated = false;
      _translatedQuestionText = null;
      _translatedOptions = null;
    });
    
    if (widget.config?.trainingMode ?? false) {
      if (!_showReview) {
        // Première étape : afficher la correction
        setState(() {
          _showReview = true;
        });
      } else {
        // Deuxième étape : passer à la question suivante
        setState(() {
          _showReview = false;
        });
        examProvider.nextQuestion();
      }
    } else {
      // Mode normal : passer directement à la question suivante
      examProvider.nextQuestion();
    }
  }
  
  /// Toggle la traduction EN → FR de la question et des options
  Future<void> _toggleTranslation(Question question) async {
    if (_isTranslated) {
      // Revenir au texte original
      setState(() {
        _isTranslated = false;
      });
      return;
    }
    
    // Afficher le loader
    setState(() {
      _isTranslating = true;
    });
    
    try {
      // Traduire la question
      final translatedQuestion = await TranslationService.instance.translateToFrench(question.questionText);
      
      // Traduire les options
      final translatedOpts = await TranslationService.instance.translateList(question.options);
      
      if (mounted) {
        setState(() {
          _translatedQuestionText = translatedQuestion;
          _translatedOptions = translatedOpts;
          _isTranslated = true;
          _isTranslating = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isTranslating = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erreur: Connexion internet requise pour la traduction'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  void _showSubmitDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Soumettre l\'examen'),
        content: const Text('Êtes-vous sûr de vouloir soumettre votre examen ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _submitExam();
            },
            child: const Text('Soumettre'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final examProvider = Provider.of<ExamProvider>(context);
    final question = examProvider.currentQuestion;

    if (question == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final userAnswers = examProvider.userAnswers[question.id] ?? {};

    return WillPopScope(
      onWillPop: () async {
        final shouldPop = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Quitter l\'examen'),
            content: const Text('Voulez-vous vraiment quitter ? Votre progression sera perdue.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Annuler'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Quitter'),
              ),
            ],
          ),
        );
        return shouldPop ?? false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Question ${examProvider.currentQuestionIndex + 1}/${examProvider.currentQuestions.length}'),
          actions: [
            // Bouton diminuer police
            IconButton(
              icon: const Icon(Icons.text_decrease),
              tooltip: 'Diminuer la police',
              onPressed: () {
                setState(() {
                  if (_fontSize > 12.0) _fontSize -= 2.0;
                });
              },
            ),
            // Bouton augmenter police
            IconButton(
              icon: const Icon(Icons.text_increase),
              tooltip: 'Augmenter la police',
              onPressed: () {
                setState(() {
                  if (_fontSize < 24.0) _fontSize += 2.0;
                });
              },
            ),
            // Bouton gras
            IconButton(
              icon: Icon(_isBold ? Icons.format_bold : Icons.format_bold_outlined),
              tooltip: _isBold ? 'Désactiver le gras' : 'Activer le gras',
              onPressed: () {
                setState(() {
                  _isBold = !_isBold;
                });
              },
            ),
            if ((widget.config?.durationMinutes ?? widget.exam.duration) > 0)
              Container(
                margin: const EdgeInsets.all(8),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: _remainingSeconds < 300
                        ? [const Color(0xFFEF4444), const Color(0xFFDC2626)]
                        : [const Color(0xFF10B981), const Color(0xFF059669)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: (_remainingSeconds < 300 ? const Color(0xFFEF4444) : const Color(0xFF10B981)).withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.timer_outlined, color: Colors.white, size: 20),
                    const SizedBox(width: 6),
                    Text(
                      _formatTime(_remainingSeconds),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        body: Column(
          children: [
            Container(
              height: 6,
              decoration: BoxDecoration(
                color: Colors.grey[200],
              ),
              child: LinearProgressIndicator(
                value: (examProvider.currentQuestionIndex + 1) / examProvider.currentQuestions.length,
                backgroundColor: Colors.transparent,
                valueColor: AlwaysStoppedAnimation<Color>(
                  Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              style: TextStyle(
                                fontSize: _fontSize + 4, // Un peu plus grand pour la question
                                fontWeight: _isBold ? FontWeight.bold : FontWeight.w500,
                                height: 1.5,
                                color: Theme.of(context).textTheme.bodyLarge?.color,
                              ),
                              children: [
                                TextSpan(
                                  text: question.absoluteNumber != null 
                                      ? 'Q${question.absoluteNumber}. '
                                      : 'Q${examProvider.currentQuestionIndex + 1}. ',
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                TextSpan(
                                  text: _isTranslated && _translatedQuestionText != null
                                      ? _translatedQuestionText
                                      : question.questionText,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Bouton de traduction
                        IconButton(
                          icon: _isTranslating
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : Icon(
                                  Icons.translate,
                                  size: 20,
                                  color: _isTranslated 
                                      ? Theme.of(context).colorScheme.primary
                                      : Colors.grey[600],
                                ),
                          tooltip: _isTranslated ? 'Afficher en anglais' : 'Traduire en français',
                          onPressed: _isTranslating ? null : () => _toggleTranslation(question),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    if (question.imagePath != null && question.imagePath!.isNotEmpty)
                      Container(
                        margin: const EdgeInsets.only(bottom: 24),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            File(question.imagePath!),
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [
                                    Icon(Icons.broken_image, color: Colors.grey[400]),
                                    const SizedBox(width: 8),
                                    Text('Image non disponible', style: TextStyle(color: Colors.grey[600])),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    if (question.isMultipleChoice)
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.blue[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.blue[200]!),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline, color: Colors.blue[700], size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Choix multiples : Sélectionnez toutes les réponses correctes',
                                style: TextStyle(
                                  color: Colors.blue[900],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ...List.generate(
                      question.options.length,
                      (index) {
                        // Récupérer l'image seulement si elle existe et n'est pas vide
                        String? optionImage;
                        if (question.optionImages != null && 
                            index < question.optionImages!.length) {
                          final imagePath = question.optionImages![index];
                          if (imagePath != null && imagePath.isNotEmpty) {
                            optionImage = imagePath;
                          }
                        }
                        // Utiliser l'option traduite si disponible
                        final displayOption = _isTranslated && _translatedOptions != null && index < _translatedOptions!.length
                            ? _translatedOptions![index]
                            : question.options[index];
                        
                        return _buildOptionCard(
                          context,
                          question,
                          displayOption,
                          optionImage,
                          index,
                          userAnswers,
                          () {
                            examProvider.answerQuestion(
                              question.id,
                              index,
                              isMultipleChoice: question.isMultipleChoice,
                            );
                          },
                        );
                      },
                    ),
                    
                    // Afficher l'explication si les réponses sont montrées (bouton ou mode entraînement)
                    if ((_showAnswers || _showReview) && question.explanation != null && question.explanation!.isNotEmpty)
                      Container(
                        margin: const EdgeInsets.only(top: 16),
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
                              children: [
                                const Icon(Icons.lightbulb_outline, color: Color(0xFF6366F1), size: 22),
                                const SizedBox(width: 8),
                                const Text(
                                  'Explication',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF6366F1),
                                    fontSize: 16,
                                  ),
                                ),
                                const Spacer(),
                                // Bouton de lecture audio
                                IconButton(
                                  icon: Icon(
                                    _isSpeaking ? Icons.stop_circle : Icons.volume_up,
                                    color: const Color(0xFF6366F1),
                                  ),
                                  onPressed: () async {
                                    if (_isSpeaking) {
                                      await _ttsService.stop();
                                      if (mounted) {
                                        setState(() {
                                          _isSpeaking = false;
                                        });
                                      }
                                    } else {
                                      setState(() {
                                        _isSpeaking = true;
                                      });
                                      // Lancer la lecture et attendre qu'elle se termine
                                      await _ttsService.speak(question.explanation!);
                                      // Une fois terminée, réinitialiser l'état
                                      if (mounted) {
                                        setState(() {
                                          _isSpeaking = false;
                                        });
                                      }
                                    }
                                  },
                                  tooltip: _isSpeaking ? 'Arrêter la lecture' : 'Lire l\'explication',
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              question.explanation!,
                              style: TextStyle(
                                color: Theme.of(context).brightness == Brightness.dark
                                    ? const Color(0xFFCBD5E1)
                                    : const Color(0xFF475569),
                                height: 1.6,
                                fontSize: _fontSize - 1,
                                fontWeight: _isBold ? FontWeight.w600 : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Boutons d'aide
                  Row(
                    children: [
                      // Bouton "Voir/Masquer la réponse" (désactivé en mode entraînement)
                      if (!(widget.config?.trainingMode ?? false))
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              setState(() {
                                _showAnswers = !_showAnswers;
                              });
                            },
                            icon: Icon(_showAnswers ? Icons.visibility_off : Icons.lightbulb_outline),
                            label: Text(_showAnswers ? 'Masquer' : 'Réponse'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: _showAnswers ? Colors.green[700] : Colors.orange[700],
                              side: BorderSide(color: _showAnswers ? Colors.green[700]! : Colors.orange[700]!),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      if (!(widget.config?.trainingMode ?? false))
                      const SizedBox(width: 8),
                      // Bouton "Ajouter/Modifier référence"
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _showAddReferenceDialog(context, question),
                          icon: Icon(
                            question.explanation != null && question.explanation!.isNotEmpty
                                ? Icons.edit_note
                                : Icons.note_add,
                          ),
                          label: Text(
                            question.explanation != null && question.explanation!.isNotEmpty
                                ? 'Modifier'
                                : 'Référence',
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.blue[700],
                            side: BorderSide(color: Colors.blue[700]!),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Boutons de navigation
                  Row(
                    children: [
                      if (examProvider.currentQuestionIndex > 0)
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              // Arrêter la lecture en cours quand on change de question
                              _ttsService.stop();
                              setState(() {
                                _showReview = false;
                                _isSpeaking = false;
                                // Réinitialiser la traduction lors du changement de question
                                _isTranslated = false;
                                _translatedQuestionText = null;
                                _translatedOptions = null;
                              });
                              examProvider.previousQuestion();
                            },
                            icon: const Icon(Icons.arrow_back),
                            label: const Text('Précédent'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                          ),
                        ),
                      if (examProvider.currentQuestionIndex > 0)
                        const SizedBox(width: 16),
                      Expanded(
                        child: examProvider.currentQuestionIndex < examProvider.currentQuestions.length - 1
                            ? ElevatedButton.icon(
                                onPressed: () => _handleNext(examProvider),
                                icon: const Icon(Icons.arrow_forward),
                                label: Text(_showReview ? 'Continuer' : 'Suivant'),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                ),
                              )
                            : ElevatedButton.icon(
                                onPressed: _showSubmitDialog,
                                icon: const Icon(Icons.check),
                                label: const Text('Terminer'),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                ),
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _showQuestionGrid(context, examProvider),
          child: const Icon(Icons.grid_view),
        ),
      ),
    );
  }

  Widget _buildOptionCard(
    BuildContext context,
    Question question,
    String option,
    String? optionImage,
    int index,
    Set<int> userAnswers,
    VoidCallback onTap,
  ) {
    final isSelected = userAnswers.contains(index);
    final isCorrectAnswer = question.correctAnswerIndices.contains(index);
    final showResults = _showAnswers || _showReview;
    final showAsCorrect = showResults && isCorrectAnswer;
    final showAsWrong = showResults && isSelected && !isCorrectAnswer;
    
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: (showAsCorrect || showAsWrong) ? 6 : (isSelected ? 4 : 1),
      color: showAsCorrect 
          ? (isDarkMode ? const Color(0xFF064E3B) : const Color(0xFFD1FAE5))
          : showAsWrong 
              ? (isDarkMode ? const Color(0xFF7F1D1D) : const Color(0xFFFEE2E2))
              : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: showAsCorrect 
              ? const Color(0xFF10B981)
              : showAsWrong
                  ? const Color(0xFFEF4444)
                  : (isSelected ? Theme.of(context).colorScheme.primary : Colors.transparent),
          width: (showAsCorrect || showAsWrong) ? 3 : 2,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              if (question.isMultipleChoice)
                // Checkbox pour choix multiples
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: showAsCorrect
                        ? const Color(0xFF10B981)
                        : showAsWrong
                            ? const Color(0xFFEF4444)
                            : (isSelected
                                ? Theme.of(context).colorScheme.primary
                                : Colors.grey[200]),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: showAsCorrect
                          ? const Color(0xFF10B981)
                          : showAsWrong
                              ? const Color(0xFFEF4444)
                              : (isSelected
                                  ? Theme.of(context).colorScheme.primary
                                  : Colors.grey[400]!),
                      width: 2,
                    ),
                  ),
                  child: showAsCorrect
                      ? const Icon(Icons.check, color: Colors.white, size: 24)
                      : showAsWrong
                          ? const Icon(Icons.close, color: Colors.white, size: 24)
                          : (isSelected
                              ? const Icon(Icons.check, color: Colors.white, size: 24)
                              : null),
                )
              else
                // Cercle pour choix unique
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: showAsCorrect
                        ? const Color(0xFF10B981)
                        : showAsWrong
                            ? const Color(0xFFEF4444)
                            : (isSelected
                                ? Theme.of(context).colorScheme.primary
                                : Colors.grey[200]),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: showAsCorrect
                        ? const Icon(Icons.check, color: Colors.white, size: 24)
                        : showAsWrong
                            ? const Icon(Icons.close, color: Colors.white, size: 24)
                            : Text(
                                String.fromCharCode(65 + index),
                                style: TextStyle(
                                  color: isSelected ? Colors.white : Colors.black,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                  ),
                ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (option.isNotEmpty)
                      Text(
                        option,
                        style: TextStyle(
                          fontSize: _fontSize,
                          fontWeight: _isBold ? FontWeight.bold : FontWeight.normal,
                          height: 1.5,
                          color: (showAsCorrect || showAsWrong) && isDarkMode
                              ? Colors.white
                              : null,
                        ),
                      ),
                    if (optionImage != null && optionImage.isNotEmpty) ...[
                      if (option.isNotEmpty) const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          File(optionImage),
                          height: 120,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              height: 60,
                              padding: const EdgeInsets.all(8),
                              child: Row(
                                children: [
                                  Icon(Icons.broken_image, size: 20, color: Colors.grey[400]),
                                  const SizedBox(width: 4),
                                  Text('Image non disponible', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showQuestionGrid(BuildContext context, ExamProvider examProvider) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Navigation rapide',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(
                examProvider.currentQuestions.length,
                (index) {
                  final question = examProvider.currentQuestions[index];
                  final isAnswered = examProvider.userAnswers.containsKey(question.id);
                  final isCurrent = index == examProvider.currentQuestionIndex;

                  return InkWell(
                    onTap: () {
                      setState(() {
                        _showReview = false;
                        // Réinitialiser la traduction lors du changement de question
                        _isTranslated = false;
                        _translatedQuestionText = null;
                        _translatedOptions = null;
                      });
                      examProvider.goToQuestion(index);
                      Navigator.pop(context);
                    },
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: isCurrent
                            ? Theme.of(context).colorScheme.primary
                            : isAnswered
                                ? Colors.green[100]
                                : Colors.grey[200],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            color: isCurrent ? Colors.white : Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildLegendItem(context, Colors.green[100]!, 'Répondu'),
                const SizedBox(width: 16),
                _buildLegendItem(context, Colors.grey[200]!, 'Non répondu'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(BuildContext context, Color color, String label) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(label),
      ],
    );
  }

  void _showAddReferenceDialog(BuildContext context, Question question) {
    final TextEditingController controller = TextEditingController(
      text: question.explanation ?? '',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.note_add, color: Colors.blue[700]),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                question.explanation != null && question.explanation!.isNotEmpty
                    ? 'Modifier la référence'
                    : 'Ajouter une référence',
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Question :',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                question.questionText.length > 100
                    ? '${question.questionText.substring(0, 100)}...'
                    : question.questionText,
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                maxLines: 5,
                decoration: InputDecoration(
                  labelText: 'Explication / Référence',
                  hintText: 'Ajoutez une explication ou référence pour cette question...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignLabelWithHint: true,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              controller.dispose();
              Navigator.pop(context);
            },
            child: const Text('Annuler'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              final newExplanation = controller.text.trim();
              
              // Mettre à jour la question dans la base de données
              final updatedQuestion = Question(
                id: question.id,
                questionText: question.questionText,
                options: question.options,
                correctAnswerIndices: question.correctAnswerIndices,
                explanation: newExplanation.isEmpty ? null : newExplanation,
                category: question.category,
                difficulty: question.difficulty,
                imagePath: question.imagePath,
                optionImages: question.optionImages,
              );

              await DatabaseService.instance.updateQuestion(updatedQuestion);

              // Recharger la question dans le provider
              final examProvider = Provider.of<ExamProvider>(context, listen: false);
              final currentIndex = examProvider.currentQuestionIndex;
              examProvider.currentQuestions[currentIndex] = updatedQuestion;

              controller.dispose();
              
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      newExplanation.isEmpty
                          ? 'Référence supprimée'
                          : 'Référence ${question.explanation != null && question.explanation!.isNotEmpty ? "modifiée" : "ajoutée"}',
                    ),
                    backgroundColor: Colors.green,
                  ),
                );
                
                // Rafraîchir l'affichage
                setState(() {});
              }
            },
            icon: const Icon(Icons.save),
            label: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }
}
