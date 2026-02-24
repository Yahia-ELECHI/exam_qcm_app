import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:sqflite/sqflite.dart';
import 'dart:convert';
import '../models/exam.dart';
import '../models/question.dart';
import '../providers/exam_provider.dart';
import '../services/exam_parser_service.dart';
import '../services/database_service.dart';
import '../services/log_service.dart';
import 'question_editor_screen.dart';
import 'package:uuid/uuid.dart';

class ExamEditorScreen extends StatefulWidget {
  final Exam? exam;

  const ExamEditorScreen({super.key, this.exam});

  @override
  State<ExamEditorScreen> createState() => _ExamEditorScreenState();
}

class _ExamEditorScreenState extends State<ExamEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _categoryController;
  late TextEditingController _durationController;
  
  String _selectedDifficulty = 'Débutant';
  List<Question> _questions = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.exam?.title ?? '');
    _descriptionController = TextEditingController(text: widget.exam?.description ?? '');
    _categoryController = TextEditingController(text: widget.exam?.category ?? '');
    _durationController = TextEditingController(text: widget.exam?.duration.toString() ?? '60');
    
    if (widget.exam != null) {
      _selectedDifficulty = widget.exam!.difficulty;
      _loadExamQuestions();
    }
  }

  Future<void> _loadExamQuestions() async {
    setState(() => _isLoading = true);
    final db = await DatabaseService.instance.database;
    final result = await db.query(
      'questions',
      where: 'category = ?',
      whereArgs: [widget.exam!.category],
      limit: null, // Pas de limite pour charger toutes les questions
    );
    _questions = result.map((json) => Question.fromMap(json)).toList();
    
    print('Loaded ${_questions.length} questions for category: ${widget.exam!.category}');
    setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  Future<void> _importFromFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['txt'],
        withData: true,
      );

      if (result != null && result.files.single.bytes != null) {
        setState(() => _isLoading = true);
        
        final content = utf8.decode(result.files.single.bytes!);
        
        final parsed = await ExamParserService.parseExamFile(content);
        final questions = parsed['questions'] as List<Question>;
        
        final category = _categoryController.text.trim().isNotEmpty 
            ? _categoryController.text.trim() 
            : 'Imported';
        
        final updatedQuestions = questions.map((q) => Question(
          id: q.id,
          questionText: q.questionText,
          options: q.options,
          correctAnswerIndices: q.correctAnswerIndices,
          explanation: q.explanation,
          category: category,
          difficulty: q.difficulty,
        )).toList();
        
        setState(() {
          _questions = updatedQuestions;
          _isLoading = false;
        });
        
        await LogService.writeLog('========== IMPORT TERMINÉ ==========');
        await LogService.writeLog('Questions importées: ${updatedQuestions.length}');
        await LogService.writeLog('Questions dans _questions: ${_questions.length}');
        
        for (int i = 0; i < _questions.length && i < 5; i++) {
          final text = _questions[i].questionText;
          final preview = text.length > 40 ? text.substring(0, 40) : text;
          await LogService.writeLog('Question ${i + 1}: $preview... - Indices: ${_questions[i].correctAnswerIndices}');
        }
        
        print('Imported ${updatedQuestions.length} questions with category: $category');
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${questions.length} questions importées avec succès')),
          );
        }
      }
    } catch (e) {
      print('Import error: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de l\'import: $e')),
        );
      }
    }
  }

  Future<void> _saveExam() async {
    if (!_formKey.currentState!.validate()) return;
    if (_questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez ajouter au moins une question')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final exam = Exam(
        id: widget.exam?.id ?? const Uuid().v4(),
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _categoryController.text.trim(),
        duration: int.parse(_durationController.text),
        totalQuestions: _questions.length,
        difficulty: _selectedDifficulty,
        imageUrl: _categoryController.text.trim().toLowerCase(),
      );

      final db = await DatabaseService.instance.database;
      await db.insert('exams', exam.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
      
      final category = _categoryController.text.trim();
      int savedCount = 0;
      for (int idx = 0; idx < _questions.length; idx++) {
        try {
          final question = _questions[idx];
          final updatedQuestion = Question(
            id: question.id,
            questionText: question.questionText,
            options: question.options,
            correctAnswerIndices: question.correctAnswerIndices,
            explanation: question.explanation,
            category: category,
            difficulty: question.difficulty,
            imagePath: question.imagePath,
            optionImages: question.optionImages,
          );
          
          final questionMap = updatedQuestion.toMap();
          
          await db.insert('questions', questionMap, conflictAlgorithm: ConflictAlgorithm.replace);
          savedCount++;
        } catch (e, stackTrace) {
          await LogService.writeLog('❌ ERROR saving question ${idx + 1}: $e');
          await LogService.writeLog('Stack trace: $stackTrace');
        }
      }
      
      await LogService.writeLog('========== SAVE COMPLETE ==========');
      await LogService.writeLog('Total saved: $savedCount/${_questions.length}');
      
      print('Saved $savedCount/${_questions.length} questions with category: $category');

      if (mounted) {
        Provider.of<ExamProvider>(context, listen: false).loadExams();
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Examen sauvegardé avec succès')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.exam == null ? 'Nouvel Examen' : 'Modifier Examen'),
        actions: [
          IconButton(
            icon: const Icon(Icons.article),
            onPressed: () async {
              final logs = await LogService.readLogs();
              final logPath = await LogService.getLogsPath();
              if (context.mounted) {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Logs de débogage'),
                    content: SizedBox(
                      width: double.maxFinite,
                      height: 400,
                      child: SingleChildScrollView(
                        child: SelectableText(
                          logs,
                          style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                        ),
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Fermer'),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Logs: $logPath')),
                          );
                        },
                        child: const Text('Copier chemin'),
                      ),
                    ],
                  ),
                );
              }
            },
            tooltip: 'Voir les logs',
          ),
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _isLoading ? null : _saveExam,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Titre de l\'examen',
                        prefixIcon: Icon(Icons.title),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez entrer un titre';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        prefixIcon: Icon(Icons.description),
                      ),
                      maxLines: 3,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez entrer une description';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _categoryController,
                      decoration: const InputDecoration(
                        labelText: 'Catégorie',
                        prefixIcon: Icon(Icons.category),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez entrer une catégorie';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _durationController,
                            decoration: const InputDecoration(
                              labelText: 'Durée (minutes)',
                              prefixIcon: Icon(Icons.timer),
                            ),
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Durée requise';
                              }
                              if (int.tryParse(value) == null) {
                                return 'Nombre invalide';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedDifficulty,
                            decoration: const InputDecoration(
                              labelText: 'Difficulté',
                              prefixIcon: Icon(Icons.signal_cellular_alt),
                            ),
                            items: ['Débutant', 'Intermédiaire', 'Avancé']
                                .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                                .toList(),
                            onChanged: (value) {
                              setState(() => _selectedDifficulty = value!);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Text(
                          'Questions (${_questions.length})',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: () async {
                            final question = await Navigator.push<Question>(
                              context,
                              MaterialPageRoute(
                                builder: (_) => QuestionEditorScreen(
                                  category: _categoryController.text.trim().isEmpty 
                                      ? 'Imported' 
                                      : _categoryController.text.trim(),
                                ),
                              ),
                            );
                            if (question != null) {
                              setState(() {
                                _questions.add(question);
                              });
                            }
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Ajouter'),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          onPressed: _importFromFile,
                          icon: const Icon(Icons.upload_file),
                          label: const Text('Importer'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (_questions.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Center(
                            child: Column(
                              children: [
                                Icon(Icons.quiz, size: 64, color: Colors.grey[400]),
                                const SizedBox(height: 16),
                                Text(
                                  'Aucune question',
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                                const SizedBox(height: 8),
                                ElevatedButton.icon(
                                  onPressed: _importFromFile,
                                  icon: const Icon(Icons.upload_file),
                                  label: const Text('Importer depuis un fichier'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      ..._questions.asMap().entries.map((entry) {
                        final index = entry.key;
                        final question = entry.value;
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            leading: CircleAvatar(
                              child: Text('${index + 1}'),
                            ),
                            title: Text(
                              question.questionText,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text('${question.options.length} options'),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                setState(() {
                                  _questions.removeAt(index);
                                });
                              },
                            ),
                            onTap: () async {
                              final editedQuestion = await Navigator.push<Question>(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => QuestionEditorScreen(
                                    question: question,
                                    category: _categoryController.text.trim().isEmpty 
                                        ? 'Imported' 
                                        : _categoryController.text.trim(),
                                  ),
                                ),
                              );
                              if (editedQuestion != null) {
                                print('🔄 Début de la sauvegarde de la question éditée');
                                print('   imagePath de la question éditée: ${editedQuestion.imagePath}');
                                
                                // Sauvegarder immédiatement dans la DB
                                final db = await DatabaseService.instance.database;
                                await db.update(
                                  'questions',
                                  editedQuestion.toMap(),
                                  where: 'id = ?',
                                  whereArgs: [editedQuestion.id],
                                );
                                print('✅ Question mise à jour dans la DB avec imagePath: ${editedQuestion.imagePath}');
                                
                                // Recharger depuis la DB pour avoir toutes les données
                                final reloaded = await db.query(
                                  'questions',
                                  where: 'id = ?',
                                  whereArgs: [editedQuestion.id],
                                );
                                if (reloaded.isNotEmpty) {
                                  final questionFromDb = Question.fromMap(reloaded.first);
                                  setState(() {
                                    _questions[index] = questionFromDb;
                                  });
                                  print('✅ Question rechargée depuis la DB');
                                }
                              }
                            },
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ),
    );
  }
}
