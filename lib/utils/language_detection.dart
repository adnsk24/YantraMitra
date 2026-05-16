/// Smart language detection system for YantraMitra AI
/// Detects if text is in Marathi or English and handles language preference
class LanguageDetection {
  /// Marathi character ranges
  static const marathiCodePoints = {
    'start': 0x0900, // Devanagari base
    'end': 0x097F,   // Devanagari end
  };

  /// Common Marathi words with Devanagari characters
  static const marathiIndicators = {
    'आ', 'ई', 'उ', 'ए', 'ओ', // Marathi vowels
    'क', 'ख', 'ग', 'घ', 'ङ', // Marathi consonants
    'च', 'छ', 'ज', 'झ', 'ञ',
    'ट', 'ठ', 'ड', 'ढ', 'ण',
    'त', 'थ', 'द', 'ध', 'न',
    'प', 'फ', 'ब', 'भ', 'म',
    'य', 'र', 'ल', 'व', 'श',
    'ष', 'स', 'ह', 'ळ', 'क्ष',
  };

  /// Detect if text is primarily in Marathi
  static bool isMarathiText(String text) {
    if (text.isEmpty) return false;

    int marathi_count = 0;
    int total_chars = 0;

    for (var char in text.characters) {
      final codePoint = char.codeUnitAt(0);
      total_chars++;

      // Check if character is in Devanagari range
      if (codePoint >= marathiCodePoints['start']! &&
          codePoint <= marathiCodePoints['end']!) {
        marathi_count++;
      }
    }

    // If more than 30% of characters are Devanagari, consider it Marathi
    final marathi_percentage = (marathi_count / total_chars) * 100;
    return marathi_percentage > 30;
  }

  /// Get the detected language code
  static String getDetectedLanguage(String text) {
    return isMarathiText(text) ? 'mr' : 'en';
  }

  /// Smart language handling: returns content in appropriate language
  static String getSmartResponse(
    String userInput,
    String englishResponse,
    String marathiResponse,
  ) {
    if (isMarathiText(userInput)) {
      return marathiResponse;
    }
    return englishResponse;
  }

  /// Translate technical terms while keeping them natural
  static Map<String, String> getTechnicalTermTranslations() {
    return {
      'Battery': 'बॅटरी',
      'Engine': 'इंजिन',
      'Mechanic': 'मेकॅनिक',
      'Transmission': 'ट्रान्समिशन',
      'Oil': 'तेल',
      'Filter': 'फिल्टर',
      'Spark': 'स्पार्क',
      'Radiator': 'रेडिएटर',
      'Tire': 'टायर',
      'Brake': 'ब्रेक',
      'Clutch': 'क्लच',
      'Alternator': 'ऑल्टरनेटर',
      'Starter': 'स्टार्टर',
      'Pump': 'पंप',
      'Hydraulic': 'हायड्रॉलिक',
      'Problem': 'समस्या',
      'Solution': 'उपाय',
      'Diagnosis': 'निदान',
      'Emergency': 'आपत्काल',
      'Maintenance': 'दोन ठेव',
    };
  }

  /// Translate a technical term if needed
  static String translateTechnicalTerm(String term) {
    final translations = getTechnicalTermTranslations();
    return translations[term] ?? term;
  }

  /// Analyze user input and return language preferences
  static LanguageAnalysis analyzeUserInput(String input) {
    final detectedLanguage = getDetectedLanguage(input);
    final marathiPercentage = _calculateMarathiPercentage(input);

    return LanguageAnalysis(
      detectedLanguage: detectedLanguage,
      marathiPercentage: marathiPercentage,
      isStrongMarathi: marathiPercentage > 60,
      isStrongEnglish: marathiPercentage < 20,
      isMixed: marathiPercentage >= 20 && marathiPercentage <= 60,
    );
  }

  /// Calculate Marathi character percentage
  static double _calculateMarathiPercentage(String text) {
    if (text.isEmpty) return 0;

    int marathi_count = 0;
    int total_chars = 0;

    for (var char in text.characters) {
      final codePoint = char.codeUnitAt(0);
      total_chars++;

      if (codePoint >= marathiCodePoints['start']! &&
          codePoint <= marathiCodePoints['end']!) {
        marathi_count++;
      }
    }

    return (marathi_count / total_chars) * 100;
  }

  /// Get language preference with fallback
  static String getLanguagePreference(
    String userInput,
    String currentLanguageSetting,
  ) {
    final analysis = analyzeUserInput(userInput);

    // If text is strongly in one language, use that
    if (analysis.isStrongMarathi) return 'mr';
    if (analysis.isStrongEnglish) return 'en';

    // If mixed or weak signal, use current setting
    return currentLanguageSetting;
  }
}

/// Result of language analysis
class LanguageAnalysis {
  final String detectedLanguage;
  final double marathiPercentage;
  final bool isStrongMarathi;
  final bool isStrongEnglish;
  final bool isMixed;

  LanguageAnalysis({
    required this.detectedLanguage,
    required this.marathiPercentage,
    required this.isStrongMarathi,
    required this.isStrongEnglish,
    required this.isMixed,
  });

  @override
  String toString() => 'LanguageAnalysis('
      'detected: $detectedLanguage, '
      'marathi%: ${marathiPercentage.toStringAsFixed(1)}, '
      'strong_mr: $isStrongMarathi, '
      'strong_en: $isStrongEnglish, '
      'mixed: $isMixed)';
}

extension StringCharacters on String {
  Iterable<String> get characters sync* {
    for (int i = 0; i < length; i++) {
      yield String.fromCharCode(codeUnitAt(i));
    }
  }
}
