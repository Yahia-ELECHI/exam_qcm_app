import 'package:translator/translator.dart';

class TranslationService {
  static final TranslationService instance = TranslationService._init();
  
  TranslationService._init();
  
  final GoogleTranslator _translator = GoogleTranslator();
  final Map<String, String> _cache = {};
  
  /// Traduit un texte de l'anglais vers le français
  /// Utilise un cache pour éviter les traductions répétées
  Future<String> translateToFrench(String text) async {
    if (text.isEmpty) return text;
    
    // Vérifier le cache
    if (_cache.containsKey(text)) {
      return _cache[text]!;
    }
    
    try {
      final translation = await _translator.translate(
        text,
        from: 'en',
        to: 'fr',
      );
      
      final translatedText = translation.text;
      
      // Sauvegarder dans le cache
      _cache[text] = translatedText;
      
      return translatedText;
    } catch (e) {
      print('❌ Erreur de traduction: $e');
      // En cas d'erreur, retourner le texte original
      return text;
    }
  }
  
  /// Traduit une liste de textes
  Future<List<String>> translateList(List<String> texts) async {
    final List<String> translations = [];
    
    for (final text in texts) {
      final translated = await translateToFrench(text);
      translations.add(translated);
    }
    
    return translations;
  }
  
  /// Vide le cache de traduction
  void clearCache() {
    _cache.clear();
  }
  
  /// Récupère la taille du cache
  int getCacheSize() {
    return _cache.length;
  }
}
