import 'package:flutter/material.dart';
import '../models/question.dart';
import '../widgets/image_drop_zone.dart';
import '../widgets/option_editor.dart';
import 'package:uuid/uuid.dart';

class QuestionEditorScreen extends StatefulWidget {
  final Question? question;
  final String category;

  const QuestionEditorScreen({
    super.key,
    this.question,
    required this.category,
  });

  @override
  State<QuestionEditorScreen> createState() => _QuestionEditorScreenState();
}

class _QuestionEditorScreenState extends State<QuestionEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _questionController;
  late TextEditingController _explanationController;
  late List<MapEntry<String, String?>> _options; // text, imagePath
  
  int _correctAnswerIndex = 0;
  Set<int> _correctAnswerIndices = {};
  bool _isMultipleChoice = false;
  String _selectedDifficulty = 'Débutant';
  String? _imagePath;

  @override
  void initState() {
    super.initState();
    
    if (widget.question != null) {
      _questionController = TextEditingController(text: widget.question!.questionText);
      _explanationController = TextEditingController(text: widget.question!.explanation ?? '');
      _correctAnswerIndex = widget.question!.correctAnswerIndex;
      _correctAnswerIndices = widget.question!.correctAnswerIndices.toSet();
      _isMultipleChoice = widget.question!.correctAnswerIndices.length > 1;
      _selectedDifficulty = widget.question!.difficulty;
      _imagePath = widget.question!.imagePath;
      print('🖼️ Question imagePath loaded: $_imagePath');
      
      // Charger les options avec leurs images
      _options = [];
      for (int i = 0; i < widget.question!.options.length; i++) {
        final optionImage = widget.question!.optionImages != null && i < widget.question!.optionImages!.length
            ? widget.question!.optionImages![i]
            : null;
        _options.add(MapEntry(widget.question!.options[i], optionImage));
      }
    } else {
      _questionController = TextEditingController();
      _explanationController = TextEditingController();
      _options = List.generate(4, (_) => MapEntry('', null));
      _correctAnswerIndices = {0};
      _isMultipleChoice = false;
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    _explanationController.dispose();
    super.dispose();
  }

  void _addOption() {
    if (_options.length < 5) {
      setState(() {
        _options.add(MapEntry('', null));
      });
    }
  }

  void _removeOption(int index) {
    if (_options.length > 2) {
      setState(() {
        _options.removeAt(index);
        if (_correctAnswerIndex >= _options.length) {
          _correctAnswerIndex = _options.length - 1;
        }
        _correctAnswerIndices.remove(index);
        final newIndices = <int>{};
        for (var i in _correctAnswerIndices) {
          if (i > index) {
            newIndices.add(i - 1);
          } else {
            newIndices.add(i);
          }
        }
        _correctAnswerIndices = newIndices;
      });
    }
  }

  void _saveQuestion() {
    if (!_formKey.currentState!.validate()) return;

    final options = _options
        .map((entry) => entry.key.trim())
        .where((text) => text.isNotEmpty)
        .toList();

    if (options.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Au moins 2 options sont requises')),
      );
      return;
    }

    final optionImages = _options
        .map((entry) => entry.value)
        .toList();

    final correctIndices = _isMultipleChoice 
        ? (_correctAnswerIndices.toList()..sort())
        : [_correctAnswerIndex];

    final question = Question(
      id: widget.question?.id ?? const Uuid().v4(),
      questionText: _questionController.text.trim(),
      options: options,
      correctAnswerIndices: correctIndices,
      explanation: _explanationController.text.trim().isEmpty 
          ? null 
          : _explanationController.text.trim(),
      category: widget.category,
      difficulty: _selectedDifficulty,
      imagePath: _imagePath,
      optionImages: optionImages,
    );

    Navigator.pop(context, question);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.question == null ? 'Nouvelle Question' : 'Modifier Question'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _saveQuestion,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _questionController,
              decoration: const InputDecoration(
                labelText: 'Question',
                hintText: 'Entrez votre question ici',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'La question est requise';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            Text(
              'Image (optionnelle)',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ImageDropZone(
              initialImagePath: _imagePath,
              onImageChanged: (path) {
                setState(() {
                  _imagePath = path;
                });
              },
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Text(
                  'Options de réponse',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                if (_options.length < 5)
                  TextButton.icon(
                    onPressed: _addOption,
                    icon: const Icon(Icons.add),
                    label: const Text('Ajouter'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              title: const Text('Choix multiples'),
              subtitle: const Text('Permettre plusieurs réponses correctes'),
              value: _isMultipleChoice,
              onChanged: (value) {
                setState(() {
                  _isMultipleChoice = value;
                  if (!value) {
                    _correctAnswerIndices = {_correctAnswerIndex};
                  }
                });
              },
            ),
            const SizedBox(height: 8),
            ..._options.asMap().entries.map((entry) {
              final index = entry.key;
              final optionData = entry.value;
              
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _isMultipleChoice
                      ? Checkbox(
                          value: _correctAnswerIndices.contains(index),
                          onChanged: (value) {
                            setState(() {
                              if (value == true) {
                                _correctAnswerIndices.add(index);
                              } else {
                                _correctAnswerIndices.remove(index);
                              }
                              if (_correctAnswerIndices.isNotEmpty) {
                                _correctAnswerIndex = _correctAnswerIndices.first;
                              }
                            });
                          },
                        )
                      : Radio<int>(
                          value: index,
                          groupValue: _correctAnswerIndex,
                          onChanged: (value) {
                            setState(() {
                              _correctAnswerIndex = value!;
                              _correctAnswerIndices = {value};
                            });
                          },
                        ),
                    Expanded(
                      child: OptionEditor(
                        initialText: optionData.key,
                        initialImagePath: optionData.value,
                        onChanged: (text, imagePath) {
                          setState(() {
                            _options[index] = MapEntry(text, imagePath);
                          });
                        },
                        onDelete: _options.length > 2
                            ? () => _removeOption(index)
                            : () {},
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.info, color: Colors.blue[700]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _isMultipleChoice
                          ? 'Cochez toutes les bonnes réponses'
                          : 'Sélectionnez la bonne réponse en cliquant sur le bouton radio',
                      style: TextStyle(color: Colors.blue[700]),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _explanationController,
              decoration: const InputDecoration(
                labelText: 'Explication (optionnel)',
                hintText: 'Expliquez pourquoi cette réponse est correcte',
                border: OutlineInputBorder(),
              ),
              maxLines: 4,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedDifficulty,
              decoration: const InputDecoration(
                labelText: 'Difficulté',
                border: OutlineInputBorder(),
              ),
              items: ['Débutant', 'Intermédiaire', 'Avancé']
                  .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                  .toList(),
              onChanged: (value) {
                setState(() => _selectedDifficulty = value!);
              },
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _saveQuestion,
                icon: const Icon(Icons.save),
                label: const Text('Sauvegarder la question'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
