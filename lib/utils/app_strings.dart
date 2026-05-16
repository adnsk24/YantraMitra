import 'package:provider/provider.dart';
import 'package:flutter/material.dart';
import '../providers/language_provider.dart';

/// Comprehensive localization system for YantraMitra AI
/// Supports English and Marathi with semantic organization
class AppStrings {
  /// NAVIGATION & UI
  static const Map<String, Map<String, String>> navigation = {
    'home': {'en': 'Home', 'mr': 'होम'},
    'diagnosis': {'en': 'Diagnosis', 'mr': 'निदान'},
    'history': {'en': 'History', 'mr': 'इतिहास'},
    'mechanics': {'en': 'Nearby Mechanics', 'mr': 'जवळच्या मेकॅनिक'},
    'tips': {'en': 'Maintenance Tips', 'mr': 'दोन ठेव सूचना'},
    'emergency': {'en': 'Emergency', 'mr': 'आपत्काल'},
    'saved': {'en': 'Saved Solutions', 'mr': 'जतन केलेले उपाय'},
    'settings': {'en': 'Settings', 'mr': 'सेटिंग्ज'},
  };

  /// LANGUAGE SWITCHING
  static const Map<String, Map<String, String>> language = {
    'selectLanguage': {'en': 'Select Language', 'mr': 'भाषा निवडा'},
    'english': {'en': 'English', 'mr': 'इंग्रजी'},
    'marathi': {'en': 'Marathi', 'mr': 'मराठी'},
    'changeLanguage': {'en': 'Change Language', 'mr': 'भाषा बदला'},
    'currentLanguage': {'en': 'Current Language', 'mr': 'सध्याची भाषा'},
    'languageChanged': {'en': 'Language changed successfully', 'mr': 'भाषा यशस्वीरित्या बदलली'},
    'selected': {'en': 'Selected', 'mr': 'निवडलेले'},
  };

  /// HOME SCREEN
  static const Map<String, Map<String, String>> home = {
    'welcome': {'en': 'Welcome to YantraMitra', 'mr': 'यंत्रमित्रामध्ये आपले स्वागत आहे'},
    'subtitle': {'en': 'AI-Powered Farming Machine Diagnosis', 'mr': 'कृत्रिम बुद्धिमत्ता आधारित शेतीयंत्र निदान'},
    'searchHint': {'en': 'Describe your issue...', 'mr': 'आपली समस्या वर्णन करा...'},
    'voiceInput': {'en': 'Use voice', 'mr': 'आवाज वापरा'},
    'textInput': {'en': 'Type issue', 'mr': 'समस्या टाइप करा'},
    'quickFeatures': {'en': 'Quick Features', 'mr': 'द्रुत वैशिष्ट्य'},
    'recentSearches': {'en': 'Recent Searches', 'mr': 'अलीकडील शोध'},
    'noRecentSearches': {'en': 'No recent searches', 'mr': 'कोणते अलीकडील शोध नाहीत'},
    'smartSuggestions': {'en': 'Smart Suggestions', 'mr': 'स्मार्ट सूचना'},
    'seasonalTips': {'en': 'Seasonal Tips', 'mr': 'ऋतु सूचना'},
    'emergency': {'en': 'Emergency Support', 'mr': 'आपत्काल समर्थन'},
  };

  /// DIAGNOSIS
  static const Map<String, Map<String, String>> diagnosis = {
    'enterIssue': {'en': 'Enter Issue Details', 'mr': 'समस्या तपशील प्रविष्ट करा'},
    'analyzeIssue': {'en': 'Analyze Issue', 'mr': 'समस्या विश्लेषण करा'},
    'analyzing': {'en': 'Analyzing...', 'mr': 'विश्लेषण करत आहे...'},
    'diagnosis': {'en': 'Diagnosis', 'mr': 'निदान'},
    'solution': {'en': 'Solution', 'mr': 'उपाय'},
    'severity': {'en': 'Severity', 'mr': 'गंभीरता'},
    'estimatedTime': {'en': 'Estimated Time', 'mr': 'अनुमानित वेळ'},
    'diyFixable': {'en': 'DIY Fixable', 'mr': 'DIY दुरुस्त करण्यायोग्य'},
    'contactMechanic': {'en': 'Contact Mechanic', 'mr': 'मेकॅनिकला संपर्क करा'},
    'critical': {'en': 'Critical', 'mr': 'गंभीर'},
    'warning': {'en': 'Warning', 'mr': 'सावधानी'},
    'info': {'en': 'Information', 'mr': 'माहिती'},
  };

  /// MACHINERY PARTS & TECHNICAL TERMS
  static const Map<String, Map<String, String>> machinery = {
    'engine': {'en': 'Engine', 'mr': 'इंजिन'},
    'battery': {'en': 'Battery', 'mr': 'बॅटरी'},
    'tires': {'en': 'Tires', 'mr': 'टायर'},
    'filter': {'en': 'Filter', 'mr': 'फिल्टर'},
    'oil': {'en': 'Oil', 'mr': 'तेल'},
    'spark': {'en': 'Spark Plug', 'mr': 'स्पार्क प्लग'},
    'radiator': {'en': 'Radiator', 'mr': 'रेडिएटर'},
    'alternator': {'en': 'Alternator', 'mr': 'ऑल्टरनेटर'},
    'starter': {'en': 'Starter', 'mr': 'स्टार्टर'},
    'transmission': {'en': 'Transmission', 'mr': 'ट्रान्समिशन'},
    'hydraulic': {'en': 'Hydraulic System', 'mr': 'हायड्रॉलिक सिस्टम'},
    'brake': {'en': 'Brake System', 'mr': 'ब्रेक सिस्टम'},
    'suspension': {'en': 'Suspension', 'mr': 'निलंबन'},
    'clutch': {'en': 'Clutch', 'mr': 'क्लच'},
    'pump': {'en': 'Pump', 'mr': 'पंप'},
  };

  /// COMMON ACTIONS
  static const Map<String, Map<String, String>> actions = {
    'save': {'en': 'Save', 'mr': 'जतन करा'},
    'delete': {'en': 'Delete', 'mr': 'हटवा'},
    'edit': {'en': 'Edit', 'mr': 'संपादन करा'},
    'share': {'en': 'Share', 'mr': 'शेअर करा'},
    'call': {'en': 'Call', 'mr': 'कॉल करा'},
    'cancel': {'en': 'Cancel', 'mr': 'रद्द करा'},
    'ok': {'en': 'OK', 'mr': 'ठीक आहे'},
    'retry': {'en': 'Retry', 'mr': 'पुन्हा प्रयत्न करा'},
    'close': {'en': 'Close', 'mr': 'बंद करा'},
    'next': {'en': 'Next', 'mr': 'पुढे'},
    'back': {'en': 'Back', 'mr': 'परत'},
    'done': {'en': 'Done', 'mr': 'पूर्ण'},
    'continue': {'en': 'Continue', 'mr': 'सुरू ठेवा'},
  };

  /// ERROR MESSAGES
  static const Map<String, Map<String, String>> errors = {
    'noConnection': {'en': 'No internet connection', 'mr': 'इंटरनेट कनेक्शन नाही'},
    'tryAgain': {'en': 'Please try again', 'mr': 'कृपया पुन्हा प्रयत्न करा'},
    'error': {'en': 'Error', 'mr': 'त्रुटी'},
    'loadingError': {'en': 'Failed to load', 'mr': 'लोड करण्यात अपयश'},
    'emptyField': {'en': 'Please fill all fields', 'mr': 'कृपया सर्व क्षेत्र भरा'},
  };

  /// HISTORY & SAVED
  static const Map<String, Map<String, String>> history = {
    'clearHistory': {'en': 'Clear History', 'mr': 'इतिहास साफ करा'},
    'confirmClear': {'en': 'Clear all history?', 'mr': 'सर्व इतिहास साफ करा?'},
    'empty': {'en': 'No history yet', 'mr': 'अजून कोणता इतिहास नाही'},
    'saveSolution': {'en': 'Save Solution', 'mr': 'उपाय जतन करा'},
    'solutionSaved': {'en': 'Solution saved', 'mr': 'उपाय जतन केला'},
  };

  /// MECHANICS
  static const Map<String, Map<String, String>> mechanics = {
    'nearbyMechanics': {'en': 'Nearby Mechanics', 'mr': 'जवळच्या मेकॅनिक'},
    'distance': {'en': 'Distance', 'mr': 'अंतर'},
    'rating': {'en': 'Rating', 'mr': 'रेटिंग'},
    'experience': {'en': 'Experience', 'mr': 'अनुभव'},
    'years': {'en': 'years', 'mr': 'वर्ष'},
    'noMechanicsFound': {'en': 'No mechanics found nearby', 'mr': 'जवळ कोणते मेकॅनिक मिळाले नाहीत'},
  };

  /// TIPS & MAINTENANCE
  static const Map<String, Map<String, String>> tips = {
    'maintenanceTips': {'en': 'Maintenance Tips', 'mr': 'दोन ठेव सूचना'},
    'weeklyTips': {'en': 'Weekly Checks', 'mr': 'साप्ताहिक तपासणी'},
    'monthlyTips': {'en': 'Monthly Checks', 'mr': 'मासिक तपासणी'},
    'seasonalTips': {'en': 'Seasonal Maintenance', 'mr': 'ऋतु दोन ठेव'},
    'preventiveCare': {'en': 'Preventive Care', 'mr': 'प्रतिरोधक देखभाल'},
  };

  /// Get string by key and language
  static String getString(
    String category,
    String key,
    String language,
  ) {
    try {
      final categoryMap = _getCategoryMap(category);
      final translations = categoryMap[key];
      if (translations != null) {
        return translations[language] ?? translations['en'] ?? key;
      }
      return key;
    } catch (e) {
      return key;
    }
  }

  /// Get string from context
  static String of(BuildContext context, String category, String key) {
    final language = context.read<LanguageProvider>().currentLanguage;
    return getString(category, key, language);
  }

  /// Get all strings for a category in current language
  static Map<String, String> getCategory(
    String category,
    String language,
  ) {
    final categoryMap = _getCategoryMap(category);
    return categoryMap
        .map((key, value) => MapEntry(key, value[language] ?? value['en'] ?? key));
  }

  /// Helper to get category map
  static Map<String, Map<String, String>> _getCategoryMap(String category) {
    switch (category.toLowerCase()) {
      case 'navigation':
        return navigation;
      case 'language':
        return language;
      case 'home':
        return home;
      case 'diagnosis':
        return diagnosis;
      case 'machinery':
        return machinery;
      case 'actions':
        return actions;
      case 'errors':
        return errors;
      case 'history':
        return history;
      case 'mechanics':
        return mechanics;
      case 'tips':
        return tips;
      default:
        return {};
    }
  }
}

/// Extension for easy access
extension AppStringsExt on BuildContext {
  String str(String category, String key) =>
      AppStrings.of(this, category, key);

  bool get isMarathi =>
      read<LanguageProvider>().currentLanguage == 'mr';
}
