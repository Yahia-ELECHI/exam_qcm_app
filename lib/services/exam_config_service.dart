import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/exam_session_config.dart';

class ExamConfigService {
  static const String _keyPrefix = 'exam_config_';

  /// Sauvegarder la configuration pour un examen spécifique
  static Future<void> saveConfig(String examId, ExamSessionConfig config) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_keyPrefix$examId';
    
    final configMap = {
      'durationMinutes': config.durationMinutes,
      'questionStart': config.questionStart,
      'questionEnd': config.questionEnd,
      'questionCount': config.questionCount,
      'shuffleQuestions': config.shuffleQuestions,
      'shuffleOptions': config.shuffleOptions,
      'trainingMode': config.trainingMode,
      'passingScore': config.passingScore,
    };
    
    await prefs.setString(key, json.encode(configMap));
  }

  /// Charger la configuration pour un examen spécifique
  static Future<ExamSessionConfig?> loadConfig(String examId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_keyPrefix$examId';
    
    final configString = prefs.getString(key);
    if (configString == null) return null;
    
    try {
      final configMap = json.decode(configString) as Map<String, dynamic>;
      
      return ExamSessionConfig(
        durationMinutes: configMap['durationMinutes'] as int?,
        questionStart: configMap['questionStart'] as int?,
        questionEnd: configMap['questionEnd'] as int?,
        questionCount: configMap['questionCount'] as int?,
        shuffleQuestions: configMap['shuffleQuestions'] as bool? ?? false,
        shuffleOptions: configMap['shuffleOptions'] as bool? ?? false,
        trainingMode: configMap['trainingMode'] as bool? ?? false,
        passingScore: configMap['passingScore'] as int? ?? 70,
      );
    } catch (e) {
      // En cas d'erreur, retourner null
      return null;
    }
  }

  /// Supprimer la configuration pour un examen spécifique
  static Future<void> deleteConfig(String examId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_keyPrefix$examId';
    await prefs.remove(key);
  }

  /// Supprimer toutes les configurations
  static Future<void> clearAllConfigs() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((key) => key.startsWith(_keyPrefix));
    for (var key in keys) {
      await prefs.remove(key);
    }
  }
}
