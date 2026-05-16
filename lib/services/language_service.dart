import 'package:shared_preferences/shared_preferences.dart';
import '../utils/language_detection.dart';

/// Enhanced language service with smart detection and persistence
class LanguageService {
  static const String _languageKey = 'app_language';
  static const String _languageHistoryKey = 'language_history';
  static const String _lastDetectedLanguageKey = 'last_detected_language';
  
  /// Set the language and persist it
  Future<void> setLanguage(String language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, language);
    
    // Add to history
    List<String> history = prefs.getStringList(_languageHistoryKey) ?? [];
    if (!history.contains(language)) {
      history.add(language);
      await prefs.setStringList(_languageHistoryKey, history);
    }
  }

  /// Get the currently saved language
  Future<String> getLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_languageKey) ?? 'en';
  }

  /// Detect language from user input and optionally update app language
  Future<String> detectAndApplyLanguage(
    String userInput, {
    bool autoApply = false,
    String fallbackLanguage = 'en',
  }) async {
    final detected = LanguageDetection.getDetectedLanguage(userInput);
    
    if (autoApply) {
      await setLanguage(detected);
    }
    
    return detected;
  }

  /// Get language analysis for user input
  LanguageAnalysis analyzeInput(String userInput) {
    return LanguageDetection.analyzeUserInput(userInput);
  }

  /// Get smart language preference based on user input and current setting
  Future<String> getSmartLanguagePreference(String userInput) async {
    final current = await getLanguage();
    return LanguageDetection.getLanguagePreference(userInput, current);
  }

  /// Get language history
  Future<List<String>> getLanguageHistory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_languageHistoryKey) ?? ['en'];
  }

  /// Clear language history
  Future<void> clearLanguageHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_languageHistoryKey);
  }

  /// Translate a technical term
  String translateTechnicalTerm(String term) {
    return LanguageDetection.translateTechnicalTerm(term);
  }

  /// Check if app is in Marathi mode
  Future<bool> isMarathiMode() async {
    final lang = await getLanguage();
    return lang == 'mr';
  }

  /// Check if app is in English mode
  Future<bool> isEnglishMode() async {
    final lang = await getLanguage();
    return lang == 'en';
  }

  /// Get available languages
  static const List<String> availableLanguages = ['en', 'mr'];

  /// Get language display name
  static String getLanguageDisplayName(String languageCode) {
    switch (languageCode) {
      case 'mr':
        return 'मराठी';
      case 'en':
      default:
        return 'English';
    }
  }

  /// Get language flag emoji
  static String getLanguageFlag(String languageCode) {
    switch (languageCode) {
      case 'mr':
        return '🇮🇳';
      case 'en':
      default:
        return '🇬🇧';
    }
  }

  /// Get language region code
  static String getLanguageRegion(String languageCode) {
    switch (languageCode) {
      case 'mr':
        return 'mr_IN';
      case 'en':
      default:
        return 'en_US';
    }
  }
}

