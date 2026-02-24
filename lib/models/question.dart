class Question {
  final String id;
  final String questionText;
  final List<String> options;
  final int correctAnswerIndex;
  final List<int> correctAnswerIndices;
  final String? explanation;
  final String category;
  final String difficulty;
  final bool isMultipleChoice;
  final String? imagePath; // Chemin de l'image de la question
  final List<String?>? optionImages; // Chemins des images pour chaque option (null si pas d'image)
  final int? absoluteNumber; // Numéro absolu de la question dans la catégorie (non stocké en BDD)

  Question({
    required this.id,
    required this.questionText,
    required this.options,
    int? correctAnswerIndex,
    List<int>? correctAnswerIndices,
    this.explanation,
    required this.category,
    required this.difficulty,
    this.imagePath,
    this.optionImages,
    this.absoluteNumber,
  }) : correctAnswerIndices = correctAnswerIndices ?? (correctAnswerIndex != null ? [correctAnswerIndex] : [0]),
       correctAnswerIndex = correctAnswerIndex ?? (correctAnswerIndices?.isNotEmpty == true ? correctAnswerIndices!.first : 0),
       isMultipleChoice = (correctAnswerIndices ?? (correctAnswerIndex != null ? [correctAnswerIndex] : [0])).length > 1;

  Map<String, dynamic> toMap() {
    // Ne sauvegarder optionImages que si au moins une image existe
    String? optionImagesStr;
    if (optionImages != null) {
      final hasAnyImage = optionImages!.any((img) => img != null && img.isNotEmpty);
      if (hasAnyImage) {
        optionImagesStr = optionImages!.map((img) => img ?? '').join('|||');
      }
    }
    
    return {
      'id': id,
      'questionText': questionText,
      'options': options.join('|||'),
      'correctAnswerIndex': correctAnswerIndex,
      'correctAnswerIndices': correctAnswerIndices.join(','),
      'explanation': explanation,
      'category': category,
      'difficulty': difficulty,
      'isMultipleChoice': isMultipleChoice ? 1 : 0,
      'imagePath': imagePath,
      'optionImages': optionImagesStr,
    };
  }

  factory Question.fromMap(Map<String, dynamic> map) {
    final indicesStr = map['correctAnswerIndices'] as String?;
    
    final indices = indicesStr != null && indicesStr.isNotEmpty
        ? indicesStr.split(',').map((e) => int.parse(e.trim())).toList()
        : [map['correctAnswerIndex'] as int];
    
    final optionImagesStr = map['optionImages'] as String?;
    List<String?>? optionImages;
    if (optionImagesStr != null && optionImagesStr.isNotEmpty) {
      final images = optionImagesStr.split('|||').map((e) {
        final trimmed = e.trim();
        // Considérer comme null si vide OU si c'est le mot "null"
        if (trimmed.isEmpty || trimmed.toLowerCase() == 'null') {
          return null;
        }
        return trimmed;
      }).toList();
      
      // Ne garder la liste que si au moins une image existe
      final hasAnyImage = images.any((img) => img != null && img.isNotEmpty);
      optionImages = hasAnyImage ? images : null;
    }
    
    return Question(
      id: map['id'],
      questionText: map['questionText'],
      options: (map['options'] as String).split('|||'),
      correctAnswerIndices: indices,
      explanation: map['explanation'],
      category: map['category'],
      difficulty: map['difficulty'],
      imagePath: map['imagePath'] as String?,
      optionImages: optionImages,
    );
  }
}
