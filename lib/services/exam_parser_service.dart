import '../models/question.dart';
import '../models/exam.dart';
import 'package:uuid/uuid.dart';
import 'log_service.dart';

class ExamParserService {
  static Future<Map<String, dynamic>> parseExamFile(String content) async {
    await LogService.clearLogs();
    await LogService.writeLog('========== DÉBUT DU PARSING ==========');
    final questions = <Question>[];
    final lines = content.split('\n');
    
    Question? currentQuestion;
    String? currentQuestionText;
    List<String> currentOptions = [];
    String? currentAnswer;
    String? currentExplanation;
    String? currentLink;
    int questionNumber = 0;
    bool isInReference = false;
    bool isInCodeBlock = false;
    
    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      
      if (line.isEmpty) continue;
      
      // Détecter les blocs de code
      if (line.contains('javascript') || line.contains('Copier le code')) {
        isInCodeBlock = true;
        continue;
      }
      if (isInCodeBlock && line.startsWith('voice ')) {
        continue;
      }
      
      // NOUVEAU FORMAT : Détecter "Question #X (Topic: ...)"
      final newFormatMatch = RegExp(r'^Question\s+#(\d+)\s+\(Topic:', multiLine: true).firstMatch(line);
      if (newFormatMatch != null) {
        final num = int.tryParse(newFormatMatch.group(1)!);
        
        if (num != null) {
          // Sauvegarder la question précédente si elle existe
          if (currentQuestion != null) {
            questions.add(currentQuestion);
          }
          
          questionNumber = num;
          isInCodeBlock = false;
          isInReference = false;
          
          // Lire les lignes suivantes pour récupérer le texte de la question
          String tempQuestionText = '';
          int j = i + 1;
          while (j < lines.length) {
            final nextLine = lines[j].trim();
            j++;
            
            // Ligne vide après le topic, continuer
            if (nextLine.isEmpty && tempQuestionText.isEmpty) {
              continue;
            }
            
            // Si on rencontre une option A-E, on arrête
            if (RegExp(r'^[A-E]\.\s+').hasMatch(nextLine)) {
              j--; // Revenir en arrière pour traiter l'option
              break;
            }
            
            // Si on rencontre "Answer:", on arrête
            if (nextLine.startsWith('Answer:')) {
              j--;
              break;
            }
            
            // Ajouter au texte de la question
            if (nextLine.isNotEmpty) {
              if (tempQuestionText.isNotEmpty) {
                tempQuestionText = '$tempQuestionText $nextLine';
              } else {
                tempQuestionText = nextLine;
              }
            } else if (tempQuestionText.isNotEmpty) {
              // Ligne vide après avoir commencé = fin de la question
              break;
            }
          }
          
          currentQuestionText = tempQuestionText;
          
          i = j - 1;
          currentOptions = [];
          currentAnswer = null;
          currentExplanation = null;
          currentLink = null;
          currentQuestion = null;
          
          await LogService.writeLog('🔢 Question #$questionNumber détectée (nouveau format Topic)');
          continue;
        }
      }
      
      // ANCIEN FORMAT : Détecter une VRAIE question de manière INTELLIGENTE
      final questionMatch = RegExp(r'^(\d+)\.\s+(.+)', multiLine: true).firstMatch(line);
      if (questionMatch != null) {
        final num = int.tryParse(questionMatch.group(1)!);
        final text = questionMatch.group(2)!;
        
        // Validation INTELLIGENTE :
        // 1. Le numéro suit la séquence (N+1 ou c'est la première question)
        // 2. Le texte commence par une majuscule (vraie question)
        // 3. Pas de caractères suspects (Step, Router, |, etc.)
        // 4. Le texte fait plus de 20 caractères (pas juste un titre)
        final isSequential = (questionNumber == 0 && num == 1) || (num == questionNumber + 1);
        final startsWithCapital = text.isNotEmpty && RegExp(r'^[A-Z]').hasMatch(text);
        final noSuspiciousContent = !line.contains('Step') && !line.contains('Router(') && 
                                     !line.contains('|') && !line.contains('Command');
        final longEnough = text.length > 20;
        
        if (num != null && isSequential && startsWithCapital && noSuspiciousContent && longEnough) {
          // C'est une vraie question !
          isInCodeBlock = false;
          
          if (currentQuestion != null) {
            questions.add(currentQuestion);
          }
          
          questionNumber = num;
          currentQuestionText = text;
          currentOptions = [];
          currentAnswer = null;
          currentExplanation = null;
          currentLink = null;
          isInReference = false;
          await LogService.writeLog('🔢 Question #$questionNumber détectée (séquence OK)');
          continue;
        } else if (num != null && !isSequential && num > questionNumber) {
          await LogService.writeLog('⚠️  Numéro #$num ignoré (séquence rompue, attendu ${questionNumber + 1})');
        }
      }
      
      // Options (A-E) avec gestion flexible des espaces
      final optionMatch = RegExp(r'^([A-E])\.\s+(.+)', multiLine: true).firstMatch(line);
      if (optionMatch != null && currentQuestionText != null && !isInReference) {
        currentOptions.add(optionMatch.group(2)!);
        continue;
      }
      
      // Détecter "Answer:" avec gestion flexible
      if (line.startsWith('Answer:') || line.toLowerCase().startsWith('answer :')) {
        currentAnswer = line.substring(line.indexOf(':') + 1).trim();
        isInCodeBlock = false;
        
        if (currentQuestion != null) {
          questions.add(currentQuestion);
          currentQuestion = null;
        }
        
        // Cas spécial : Questions "drag and drop" sans options A-E (font partie des 103)
        if (currentAnswer.isEmpty && currentQuestionText != null && currentOptions.isEmpty) {
          await LogService.writeLog('📋 Question DRAG & DROP détectée - Question #$questionNumber');
          // Lire la suite pour récupérer la référence
          currentAnswer = 'N/A'; // Marquer comme drag & drop
          currentQuestion = Question(
            id: const Uuid().v4(),
            questionText: 'DRAG & DROP - Q$questionNumber: $currentQuestionText',
            options: ['Voir référence pour les détails'],
            correctAnswerIndices: [0],
            explanation: null,
            category: 'Imported',
            difficulty: 'Intermédiaire',
          );
          await LogService.writeLog('   ✅ Question drag&drop créée (compte dans les 103)');
          // Ne pas réinitialiser tout de suite, on va chercher la référence
          continue;
        }
        
        // Réponse vide mais pas de texte de question = ignorer
        if (currentAnswer.isEmpty && currentQuestionText == null) {
          await LogService.writeLog('⚠️  Answer vide sans question - ignoré');
          continue;
        }
        
        // Question normale sans options = erreur, ignorer
        if (currentQuestionText != null && currentOptions.isEmpty && currentAnswer.isNotEmpty) {
          await LogService.writeLog('⚠️  Question #$questionNumber sans options - probablement mal parsée, ignorée');
          currentQuestionText = null;
          currentOptions = [];
          currentAnswer = null;
          continue;
        }
        
        // Question valide avec texte, options et réponse
        if (currentQuestionText != null && currentOptions.isNotEmpty && currentAnswer.isNotEmpty) {
          final correctIndices = await _parseAnswers(currentAnswer, currentOptions.length);
          
          currentQuestion = Question(
            id: const Uuid().v4(),
            questionText: currentQuestionText,
            options: currentOptions,
            correctAnswerIndices: correctIndices,
            explanation: null,
            category: 'Imported',
            difficulty: 'Intermédiaire',
          );
          
          currentQuestionText = null;
          currentOptions = [];
          currentAnswer = null;
        }
        continue;
      }
      
      // Détecter "Reference:" avec gestion flexible
      if (line.toLowerCase().startsWith('reference:') || line.toLowerCase().startsWith('reference :')) {
        isInReference = true;
        currentExplanation = line.substring(line.indexOf(':') + 1).trim();
        int j = i + 1;
        while (j < lines.length) {
          final nextLine = lines[j].trim();
          if (nextLine.isEmpty) {
            j++;
            continue;
          }
          // Arrêter si on trouve "Lien:" ou une nouvelle question
          if (nextLine.toLowerCase().startsWith('lien:') || 
              nextLine.toLowerCase().startsWith('lien :')) {
            break;
          }
          // Arrêter si on trouve une nouvelle question format "Question #X (Topic:"
          if (RegExp(r'^Question\s+#(\d+)\s+\(Topic:').hasMatch(nextLine)) {
            break;
          }
          // Arrêter si on trouve une VRAIE nouvelle question (pas un numéro dans la référence)
          final potentialQ = RegExp(r'^(\d+)\.\s+[A-Z]').firstMatch(nextLine);
          if (potentialQ != null) {
            final num = int.tryParse(potentialQ.group(1)!);
            if (num != null && num > questionNumber && num <= 150) {
              break;
            }
          }
          // Ignorer les lignes de code et tableaux
          if (!nextLine.contains('Router(') && !nextLine.contains('Step') && 
              !nextLine.startsWith('voice ') && !nextLine.contains('javascript')) {
            currentExplanation = '$currentExplanation ${nextLine}';
          }
          j++;
        }
        i = j - 1;
        isInReference = false;
        
        if (currentQuestion != null && currentExplanation != null) {
          currentQuestion = Question(
            id: currentQuestion.id,
            questionText: currentQuestion.questionText,
            options: currentQuestion.options,
            correctAnswerIndices: currentQuestion.correctAnswerIndices,
            explanation: currentExplanation,
            category: currentQuestion.category,
            difficulty: currentQuestion.difficulty,
          );
          currentExplanation = null;
        }
        continue;
      }
      
      // Détecter "Lien:" avec gestion flexible
      if (line.toLowerCase().startsWith('lien:') || line.toLowerCase().startsWith('lien :')) {
        currentLink = line.substring(line.indexOf(':') + 1).trim();
        isInReference = false;
        
        if (currentQuestion != null) {
          questions.add(currentQuestion);
          await LogService.writeLog('✅ Question finalized with explanation');
          currentQuestion = null;
        }
        continue;
      }
      
      if (currentQuestionText != null && !line.startsWith('Answer:') && 
          !line.startsWith('Reference:') && !line.startsWith('Lien:') &&
          !RegExp(r'^[A-E]\.').hasMatch(line)) {
        currentQuestionText = '$currentQuestionText $line';
      }
    }
    
    if (currentQuestion != null) {
      questions.add(currentQuestion);
    }
    
    // Déduplication : garder uniquement les questions uniques basées sur le texte
    final seenTexts = <String>{};
    final uniqueQuestions = <Question>[];
    
    for (var q in questions) {
      final cleanText = q.questionText.trim().toLowerCase();
      if (!seenTexts.contains(cleanText)) {
        seenTexts.add(cleanText);
        uniqueQuestions.add(q);
      } else {
        await LogService.writeLog('🗑️  Question dupliquée ignorée: ${q.questionText.substring(0, q.questionText.length > 50 ? 50 : q.questionText.length)}...');
      }
    }
    
    await LogService.writeLog('========== FIN DU PARSING ==========');
    await LogService.writeLog('Questions brutes parsées: ${questions.length}');
    await LogService.writeLog('Questions après déduplication: ${uniqueQuestions.length}');
    
    final multipleChoiceCount = uniqueQuestions.where((q) => q.isMultipleChoice).length;
    await LogService.writeLog('Questions à choix multiples: $multipleChoiceCount');
    await LogService.writeLog('Questions à choix unique: ${uniqueQuestions.length - multipleChoiceCount}');
    
    final logPath = await LogService.getLogsPath();
    print('📄 Logs complets sauvegardés dans: $logPath');
    
    return {
      'questions': uniqueQuestions,
      'totalQuestions': uniqueQuestions.length,
    };
  }
  
  static Future<List<int>> _parseAnswers(String answer, int optionsCount) async {
    final cleanAnswer = answer.replaceAll(' ', '').replaceAll(',', '').toUpperCase();
    
    final indices = <int>[];
    for (var i = 0; i < cleanAnswer.length; i++) {
      final code = cleanAnswer.codeUnitAt(i);
      final index = code - 'A'.codeUnitAt(0);
      if (index >= 0 && index < optionsCount) {
        indices.add(index);
      }
    }
    
    return indices.isEmpty ? [0] : indices;
  }
  
  static String exportToText(Exam exam, List<Question> questions) {
    final buffer = StringBuffer();
    
    for (int i = 0; i < questions.length; i++) {
      final question = questions[i];
      final questionNumber = i + 1;
      
      // Utiliser le nouveau format avec Topic
      buffer.writeln('Question #$questionNumber (Topic: ${question.category})');
      buffer.writeln();
      buffer.writeln(question.questionText);
      buffer.writeln();
      
      for (int j = 0; j < question.options.length; j++) {
        final letter = String.fromCharCode('A'.codeUnitAt(0) + j);
        buffer.writeln('$letter. ${question.options[j]}');
      }
      buffer.writeln();
      
      final answerLetters = question.correctAnswerIndices
          .map((i) => String.fromCharCode('A'.codeUnitAt(0) + i))
          .join(',');
      buffer.writeln('Answer: $answerLetters');
      
      if (question.explanation != null && question.explanation!.isNotEmpty) {
        buffer.writeln();
        buffer.writeln('Reference: ${question.explanation}');
      }
      
      buffer.writeln();
    }
    
    return buffer.toString();
  }
}
