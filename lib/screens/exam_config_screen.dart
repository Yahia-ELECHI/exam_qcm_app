import 'package:flutter/material.dart';
import '../models/exam.dart';
import '../models/exam_session_config.dart';
import '../services/exam_config_service.dart';
import 'exam_taking_screen.dart';

class ExamConfigScreen extends StatefulWidget {
  final Exam exam;
  final int totalQuestions;

  const ExamConfigScreen({
    Key? key,
    required this.exam,
    required this.totalQuestions,
  }) : super(key: key);

  @override
  State<ExamConfigScreen> createState() => _ExamConfigScreenState();
}

class _ExamConfigScreenState extends State<ExamConfigScreen> {
  bool _isUnlimitedTime = false;
  late int _durationMinutes;
  
  bool _useQuestionRange = false;
  int _questionStart = 1;
  late int _questionEnd;
  
  bool _useQuestionCount = false;
  int _questionCount = 10;
  
  bool _shuffleQuestions = false;
  bool _shuffleOptions = false;
  bool _trainingMode = false;
  int _passingScore = 70;

  @override
  void initState() {
    super.initState();
    _durationMinutes = widget.exam.duration;
    _questionEnd = widget.totalQuestions;
    _questionCount = widget.totalQuestions > 10 ? 10 : widget.totalQuestions;
    _loadSavedConfig();
  }

  Future<void> _loadSavedConfig() async {
    final savedConfig = await ExamConfigService.loadConfig(widget.exam.id);
    if (savedConfig != null) {
      setState(() {
        // Durée
        if (savedConfig.durationMinutes != null) {
          _durationMinutes = savedConfig.durationMinutes!;
          _isUnlimitedTime = false;
        } else {
          _isUnlimitedTime = true;
        }
        
        // Plage de questions
        if (savedConfig.questionStart != null && savedConfig.questionEnd != null) {
          _useQuestionRange = true;
          _questionStart = savedConfig.questionStart!;
          _questionEnd = savedConfig.questionEnd!;
        }
        
        // Nombre de questions
        if (savedConfig.questionCount != null) {
          _useQuestionCount = true;
          _questionCount = savedConfig.questionCount!;
        }
        
        // Options
        _shuffleQuestions = savedConfig.shuffleQuestions;
        _shuffleOptions = savedConfig.shuffleOptions;
        _trainingMode = savedConfig.trainingMode;
        _passingScore = savedConfig.passingScore;
      });
    }
  }

  Future<void> _startExam() async {
    // Validation
    if (_useQuestionRange) {
      if (_questionStart < 1 || _questionStart > widget.totalQuestions) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Question de départ invalide (1-${widget.totalQuestions})')),
        );
        return;
      }
      if (_questionEnd < _questionStart || _questionEnd > widget.totalQuestions) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Question de fin invalide ($_questionStart-${widget.totalQuestions})')),
        );
        return;
      }
    }
    
    if (_useQuestionCount && (_questionCount < 1 || _questionCount > widget.totalQuestions)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Nombre de questions invalide (1-${widget.totalQuestions})')),
      );
      return;
    }

    final config = ExamSessionConfig(
      durationMinutes: _isUnlimitedTime ? null : _durationMinutes,
      questionStart: _useQuestionRange ? _questionStart : null,
      questionEnd: _useQuestionRange ? _questionEnd : null,
      questionCount: _useQuestionCount ? _questionCount : null,
      shuffleQuestions: _shuffleQuestions,
      shuffleOptions: _shuffleOptions,
      trainingMode: _trainingMode,
      passingScore: _passingScore,
    );

    // Sauvegarder la configuration pour cet examen
    await ExamConfigService.saveConfig(widget.exam.id, config);

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ExamTakingScreen(
            exam: widget.exam,
            config: config,
          ),
        ),
      );
    }
  }

  Future<void> _resetToDefaults() async {
    setState(() {
      _isUnlimitedTime = false;
      _durationMinutes = widget.exam.duration;
      _useQuestionRange = false;
      _questionStart = 1;
      _questionEnd = widget.totalQuestions;
      _useQuestionCount = false;
      _questionCount = widget.totalQuestions > 10 ? 10 : widget.totalQuestions;
      _shuffleQuestions = false;
      _shuffleOptions = false;
      _trainingMode = false;
      _passingScore = 70;
    });
    
    // Supprimer la configuration sauvegardée
    await ExamConfigService.deleteConfig(widget.exam.id);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Réglages réinitialisés par défaut'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuration de la session'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Réinitialiser les réglages',
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Réinitialiser'),
                  content: const Text('Voulez-vous réinitialiser tous les réglages par défaut ?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Annuler'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _resetToDefaults();
                      },
                      child: const Text('Réinitialiser'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // En-tête
          Text(
            widget.exam.title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${widget.totalQuestions} questions disponibles',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 32),

          // Durée
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.timer_outlined, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        'Durée',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: const Text('Temps illimité'),
                    value: _isUnlimitedTime,
                    onChanged: (value) {
                      setState(() {
                        _isUnlimitedTime = value;
                      });
                    },
                  ),
                  if (!_isUnlimitedTime) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Slider(
                            value: _durationMinutes.toDouble(),
                            min: 5,
                            max: 180,
                            divisions: 35,
                            label: '$_durationMinutes min',
                            onChanged: (value) {
                              setState(() {
                                _durationMinutes = value.toInt();
                              });
                            },
                          ),
                        ),
                        SizedBox(
                          width: 80,
                          child: Text(
                            '$_durationMinutes min',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Sélection des questions
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.format_list_numbered, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        'Sélection des questions',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Plage de questions
                  SwitchListTile(
                    title: const Text('Utiliser une plage'),
                    subtitle: _useQuestionRange
                        ? Text('Questions $_questionStart à $_questionEnd')
                        : null,
                    value: _useQuestionRange,
                    onChanged: (value) {
                      setState(() {
                        _useQuestionRange = value;
                        if (value == true) {
                          _useQuestionCount = false;
                        }
                      });
                    },
                  ),
                  if (_useQuestionRange) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              decoration: const InputDecoration(
                                labelText: 'De',
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.number,
                              controller: TextEditingController(text: _questionStart.toString()),
                              onChanged: (value) {
                                final val = int.tryParse(value);
                                if (val != null) {
                                  setState(() {
                                    _questionStart = val;
                                  });
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextField(
                              decoration: const InputDecoration(
                                labelText: 'À',
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.number,
                              controller: TextEditingController(text: _questionEnd.toString()),
                              onChanged: (value) {
                                final val = int.tryParse(value);
                                if (val != null) {
                                  setState(() {
                                    _questionEnd = val;
                                  });
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  
                  // Nombre de questions
                  SwitchListTile(
                    title: const Text('Limiter le nombre'),
                    subtitle: _useQuestionCount
                        ? Text('$_questionCount questions aléatoires')
                        : null,
                    value: _useQuestionCount,
                    onChanged: (value) {
                      setState(() {
                        _useQuestionCount = value;
                        if (value == true) {
                          _useQuestionRange = false;
                        }
                      });
                    },
                  ),
                  if (_useQuestionCount) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Slider(
                              value: _questionCount.toDouble(),
                              min: 1,
                              max: widget.totalQuestions.toDouble(),
                              divisions: widget.totalQuestions > 1 ? widget.totalQuestions - 1 : 1,
                              label: '$_questionCount',
                              onChanged: (value) {
                                setState(() {
                                  _questionCount = value.toInt();
                                });
                              },
                            ),
                          ),
                          SizedBox(
                            width: 60,
                            child: Text(
                              '$_questionCount',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.right,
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
          const SizedBox(height: 16),

          // Ordre
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.shuffle, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        'Ordre',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    title: const Text('Mélanger les questions'),
                    subtitle: const Text('Ordre aléatoire des questions'),
                    value: _shuffleQuestions,
                    onChanged: (value) {
                      setState(() {
                        _shuffleQuestions = value;
                      });
                    },
                  ),
                  SwitchListTile(
                    title: const Text('Mélanger les choix'),
                    subtitle: const Text('Ordre aléatoire des options de réponse'),
                    value: _shuffleOptions,
                    onChanged: (value) {
                      setState(() {
                        _shuffleOptions = value;
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Mode entraînement
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.school_outlined, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        'Mode d\'apprentissage',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    title: const Text('Mode entraînement'),
                    subtitle: const Text('Affiche les réponses correctes après chaque question'),
                    value: _trainingMode,
                    onChanged: (value) {
                      setState(() {
                        _trainingMode = value;
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Score de passage
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.grade_outlined, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        'Score de passage',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Slider(
                          value: _passingScore.toDouble(),
                          min: 50,
                          max: 100,
                          divisions: 10,
                          label: '$_passingScore%',
                          onChanged: (value) {
                            setState(() {
                              _passingScore = value.toInt();
                            });
                          },
                        ),
                      ),
                      SizedBox(
                        width: 80,
                        child: Text(
                          '$_passingScore%',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Score minimum requis pour réussir l\'examen',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),

          // Bouton Commencer
          ElevatedButton(
            onPressed: _startExam,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text(
              'Commencer l\'examen',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
