import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../models/exam.dart';
import '../models/question.dart';
import '../models/exam_result.dart';
import '../models/user.dart';
import 'exam_parser_service.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;
  static const int _databaseVersion = 7;

  DatabaseService._init();

  Future<Database> get database async {
    print('🗄️ [DB] Getting database instance...');
    if (_database != null) {
      print('✅ [DB] Database already initialized');
      return _database!;
    }
    print('🔨 [DB] Initializing database...');
    try {
      _database = await _initDB('exam_qcm.db');
      print('✅ [DB] Database initialized successfully');
      return _database!;
    } catch (e, stack) {
      print('❌ [DB] Database initialization failed: $e');
      print('📍 [DB] Stack trace: $stack');
      rethrow;
    }
  }

  /// Fonction de debug pour afficher des exemples de données stockées
  Future<void> debugShowOptionImagesData() async {
    // Logs supprimés pour performance
  }

  /// Fonction de debug pour nettoyer manuellement les optionImages
  Future<void> cleanEmptyOptionImages() async {
    final db = await database;
    final questions = await db.query('questions');
    
    for (var q in questions) {
      final optionImages = q['optionImages'] as String?;
      
      if (optionImages == null) continue;
      
      if (optionImages.isEmpty) {
        await db.update(
          'questions',
          {'optionImages': null},
          where: 'id = ?',
          whereArgs: [q['id']],
        );
        continue;
      }
      
      final images = optionImages.split('|||');
      final hasAnyRealImage = images.any((img) {
        final trimmed = img.trim();
        return trimmed.isNotEmpty && trimmed.toLowerCase() != 'null';
      });
      
      if (!hasAnyRealImage) {
        await db.update(
          'questions',
          {'optionImages': null},
          where: 'id = ?',
          whereArgs: [q['id']],
        );
      }
    }
  }

  Future<Database> _initDB(String filePath) async {
    print('📂 [DB] Getting database path...');
    try {
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, filePath);
      print('📍 [DB] Database path: $path');

      print('🔓 [DB] Opening database...');
      final db = await openDatabase(
        path,
        version: _databaseVersion,
        onCreate: _createDB,
        onUpgrade: _upgradeDB,
      );
      print('✅ [DB] Database opened successfully');
      
      return db;
    } catch (e, stack) {
      print('❌ [DB] Error in _initDB: $e');
      print('📍 [DB] Stack trace: $stack');
      rethrow;
    }
  }

  Future _createDB(Database db, int version) async {
    print('🏗️ [DB] Creating database tables (version $version)...');
    const idType = 'TEXT PRIMARY KEY';
    const textType = 'TEXT NOT NULL';
    const intType = 'INTEGER NOT NULL';

    await db.execute('''
      CREATE TABLE users (
        id $idType,
        name $textType,
        email $textType,
        createdAt $textType,
        profileImagePath TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE exams (
        id $idType,
        title $textType,
        description $textType,
        category $textType,
        duration $intType,
        totalQuestions $intType,
        difficulty $textType,
        imageUrl $textType
      )
    ''');

    await db.execute('''
      CREATE TABLE questions (
        id $idType,
        questionText $textType,
        options $textType,
        correctAnswerIndex $intType,
        correctAnswerIndices TEXT,
        explanation TEXT,
        category $textType,
        difficulty $textType,
        isMultipleChoice INTEGER DEFAULT 0,
        imagePath TEXT,
        optionImages TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE exam_results (
        id $idType,
        examId $textType,
        examTitle $textType,
        completedAt $textType,
        score $intType,
        totalQuestions $intType,
        correctAnswers $intType,
        wrongAnswers $intType,
        skippedAnswers $intType,
        timeTaken $intType,
        userAnswers TEXT,
        passingScore INTEGER DEFAULT 70
      )
    ''');

    await _insertDefaultExams(db);
    // Import des questions en arrière-plan (non bloquant)
    _importDefaultQuestions();
  }

  Future _insertDefaultExams(Database db) async {
    final exams = [
      {
        'id': '9c174abb-a4ca-4860-b0e9-c12303a6d010',
        'title': 'Cisco 500-443 - Advanced Administration and Reporting of Contact Center Enterprise Exam',
        'description': 'Cisco 500-443 - Advanced Administration and Reporting of Contact Center Enterprise Exam',
        'category': 'UCCE',
        'duration': 120,
        'totalQuestions': 60,
        'difficulty': 'Avancé',
        'imageUrl': 'ucce',
      },
      {
        'id': 'fb273597-9808-417a-bebd-31b215712d27',
        'title': 'CLCOR',
        'description': 'CCNP CLCOR',
        'category': 'CCNP',
        'duration': 60,
        'totalQuestions': 103,
        'difficulty': 'Avancé',
        'imageUrl': 'ccnp',
      },
    ];

    for (var exam in exams) {
      await db.insert('exams', exam);
    }
  }

  Future _importDefaultQuestions() async {
    try {
      print('🚀 Début import questions par défaut...');
      final db = await instance.database;
      
      // Vérifier si les questions existent déjà
      final existingQuestions = await db.query('questions', limit: 1);
      if (existingQuestions.isNotEmpty) {
        print('⏭️ Questions déjà présentes, skip import');
        return; // Questions déjà importées
      }
      
      print('📥 Import CLCOR...');
      // Import CLCOR questions
      final clcorContent = await rootBundle.loadString('assets/default_questions/CLCOR.txt');
      final clcorResult = await ExamParserService.parseExamFile(clcorContent);
      final clcorQuestions = clcorResult['questions'] as List<Question>;
      print('📊 ${clcorQuestions.length} questions CLCOR trouvées');
      
      for (var question in clcorQuestions) {
        // Assigner la catégorie CCNP
        final q = Question(
          id: question.id,
          questionText: question.questionText,
          options: question.options,
          correctAnswerIndices: question.correctAnswerIndices,
          explanation: question.explanation,
          category: 'CCNP',
          difficulty: question.difficulty,
          imagePath: question.imagePath,
          optionImages: question.optionImages,
        );
        await db.insert('questions', q.toMap());
      }
      print('✅ CLCOR importé');

      print('📥 Import UCCE...');
      // Import UCCE questions
      final ucceContent = await rootBundle.loadString('assets/default_questions/UCCE.txt');
      final ucceResult = await ExamParserService.parseExamFile(ucceContent);
      final ucceQuestions = ucceResult['questions'] as List<Question>;
      print('📊 ${ucceQuestions.length} questions UCCE trouvées');
      
      for (var question in ucceQuestions) {
        // Assigner la catégorie UCCE
        final q = Question(
          id: question.id,
          questionText: question.questionText,
          options: question.options,
          correctAnswerIndices: question.correctAnswerIndices,
          explanation: question.explanation,
          category: 'UCCE',
          difficulty: question.difficulty,
          imagePath: question.imagePath,
          optionImages: question.optionImages,
        );
        await db.insert('questions', q.toMap());
      }
      print('✅ UCCE importé');
      print('🎉 Import terminé avec succès!');
    } catch (e, stackTrace) {
      print('❌ Erreur import questions: $e');
      print('Stack trace: $stackTrace');
    }
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE questions ADD COLUMN correctAnswerIndices TEXT');
      await db.execute('ALTER TABLE questions ADD COLUMN isMultipleChoice INTEGER DEFAULT 0');
      
      final questions = await db.query('questions');
      for (var q in questions) {
        await db.update(
          'questions',
          {
            'correctAnswerIndices': q['correctAnswerIndex'].toString(),
            'isMultipleChoice': 0,
          },
          where: 'id = ?',
          whereArgs: [q['id']],
        );
      }
    }
    
    if (oldVersion < 3) {
      await db.execute('ALTER TABLE questions ADD COLUMN imagePath TEXT');
    }
    
    if (oldVersion < 4) {
      await db.execute('ALTER TABLE questions ADD COLUMN optionImages TEXT');
    }
    
    if (oldVersion < 5) {
      await db.execute('ALTER TABLE exam_results ADD COLUMN passingScore INTEGER DEFAULT 70');
    }
    
    if (oldVersion < 6) {
      final questions = await db.query('questions');
      for (var q in questions) {
        final optionImages = q['optionImages'] as String?;
        if (optionImages != null && optionImages.isEmpty) {
          await db.update(
            'questions',
            {'optionImages': null},
            where: 'id = ?',
            whereArgs: [q['id']],
          );
        }
      }
    }
    
    if (oldVersion < 7) {
      await db.execute('ALTER TABLE users ADD COLUMN profileImagePath TEXT');
    }
  }

  Future<List<Exam>> getAllExams() async {
    final db = await instance.database;
    final result = await db.query('exams');
    return result.map((json) => Exam.fromMap(json)).toList();
  }

  Future<List<Question>> getQuestionsByCategory(String category) async {
    final db = await instance.database;
    final result = await db.query(
      'questions',
      where: 'category = ?',
      whereArgs: [category],
    );
    return result.map((json) => Question.fromMap(json)).toList();
  }

  Future<List<Question>> getRandomQuestions(int count) async {
    final db = await instance.database;
    final result = await db.rawQuery(
      'SELECT * FROM questions ORDER BY RANDOM() LIMIT ?',
      [count],
    );
    return result.map((json) => Question.fromMap(json)).toList();
  }

  Future<void> updateQuestion(Question question) async {
    final db = await instance.database;
    await db.update(
      'questions',
      question.toMap(),
      where: 'id = ?',
      whereArgs: [question.id],
    );
  }

  Future<void> saveExamResult(ExamResult result) async {
    final db = await instance.database;
    await db.insert('exam_results', result.toMap());
  }

  Future<List<ExamResult>> getAllExamResults() async {
    final db = await instance.database;
    final result = await db.query(
      'exam_results',
      orderBy: 'completedAt DESC',
    );
    return result.map((json) => ExamResult.fromMap(json)).toList();
  }

  Future<void> saveUser(User user) async {
    final db = await instance.database;
    await db.insert('users', user.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<User?> getUser() async {
    final db = await instance.database;
    final result = await db.query('users', limit: 1);
    if (result.isNotEmpty) {
      return User.fromMap(result.first);
    }
    return null;
  }

  Future<void> resetDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'exam_qcm.db');
    
    await deleteDatabase(path);
    _database = null;
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
