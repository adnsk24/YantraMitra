/// EXAMPLE: How to integrate the Professional Language Switching System
/// into an existing screen (Using Diagnosis Screen as example)

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

// Import necessary files
import '../utils/app_strings.dart';
import '../widgets/localized_widgets.dart';
import '../utils/language_detection.dart';
import '../providers/language_provider.dart';

/// ============================================================================
/// EXAMPLE IMPLEMENTATION: Diagnosis Screen with Full Localization
/// ============================================================================

class LocalizedDiagnosisScreenExample extends StatefulWidget {
  final String? initialQuery;

  const LocalizedDiagnosisScreenExample({super.key, this.initialQuery});

  @override
  State<LocalizedDiagnosisScreenExample> createState() =>
      _LocalizedDiagnosisScreenExampleState();
}

class _LocalizedDiagnosisScreenExampleState
    extends State<LocalizedDiagnosisScreenExample> {
  late TextEditingController _queryController;
  bool _isAnalyzing = false;
  String? _detectedLanguage;
  LanguageAnalysis? _languageAnalysis;

  @override
  void initState() {
    super.initState();
    _queryController = TextEditingController(text: widget.initialQuery);
    _queryController.addListener(_onInputChanged);
  }

  /// Called when user types - detects language automatically
  void _onInputChanged() {
    if (_queryController.text.isNotEmpty) {
      // Analyze user input for language detection
      _languageAnalysis =
          LanguageDetection.analyzeUserInput(_queryController.text);
      _detectedLanguage = _languageAnalysis?.detectedLanguage;

      setState(() {});

      // Optional: Print analysis for debugging
      if (kDebugMode) {
        print('Language Analysis: $_languageAnalysis');
      }
    }
  }

  /// Example: Handle analysis with smart language response
  Future<void> _handleAnalysis() async {
    final input = _queryController.text.trim();

    if (input.isEmpty) {
      _showError(
        context.l('Please enter a problem', 'कृपया समस्या प्रविष्ट करा'),
      );
      return;
    }

    setState(() => _isAnalyzing = true);

    try {
      // Get the appropriate language for response
      final analysis = LanguageDetection.analyzeUserInput(input);
      final responseLanguage = analysis.isStrongMarathi ? 'mr' : 'en';

      // Example: Fetch diagnosis in detected language
      // final diagnosis = await diagnosisService.diagnose(input, responseLanguage);

      // Show result based on detected language
      if (mounted) {
        _showDiagnosisResult(
          analysis.isStrongMarathi
              ? 'मराठी निदान उदाहरण'
              : 'Example English Diagnosis',
          analysis,
        );
      }
    } catch (e) {
      if (mounted) {
        _showError(
          context.l('Analysis failed', 'विश्लेषण अपयशी'),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isAnalyzing = false);
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _showDiagnosisResult(
    String diagnosis,
    LanguageAnalysis analysis,
  ) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: LocalizedText('Diagnosis Result', 'निदान परिणाम'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(diagnosis),
            const SizedBox(height: 16),
            _buildAnalysisInfo(analysis),
          ],
        ),
        actions: [
          LocalizedButton(
            enLabel: 'Close',
            mrLabel: 'बंद करा',
            onPressed: () => Navigator.pop(context),
            isFilledButton: false,
          ),
          LocalizedButton(
            enLabel: 'Save',
            mrLabel: 'जतन करा',
            onPressed: () {
              Navigator.pop(context);
              _showSaveSuccess();
            },
          ),
        ],
      ),
    );
  }

  void _showSaveSuccess() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: LocalizedText('Solution saved!', 'उपाय जतन केला!'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LocalizedContent(
      builder: (context, language) {
        return Scaffold(
          appBar: AppBar(
            title: LocalizedText(
              'Enter Issue Details',
              'समस्या तपशील प्रविष्ट करा',
            ),
            elevation: 0,
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Detected Language Indicator
                  if (_languageAnalysis != null)
                    _buildLanguageIndicator(_languageAnalysis!),

                  const SizedBox(height: 20),

                  // Input Field with localized hint
                  _buildInputField(language),

                  const SizedBox(height: 20),

                  // Info Cards
                  _buildInfoCards(language),

                  const SizedBox(height: 20),

                  // Analyze Button
                  _buildAnalyzeButton(),

                  const SizedBox(height: 20),

                  // Example Results
                  if (_languageAnalysis != null)
                    _buildLanguageAnalysisExample(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Widget: Language Detection Indicator
  Widget _buildLanguageIndicator(LanguageAnalysis analysis) {
    final color = analysis.isStrongMarathi
        ? Colors.orange
        : analysis.isStrongEnglish
            ? Colors.blue
            : Colors.purple;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        border: Border.all(color: color.withOpacity(0.5)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.language_rounded, color: color, size: 18),
              const SizedBox(width: 8),
              Text(
                'Detected Language: ${analysis.detectedLanguage.toUpperCase()}',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Marathi: ${analysis.marathiPercentage.toStringAsFixed(1)}%',
            style: TextStyle(
              color: color.withOpacity(0.7),
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 4),
          if (analysis.isStrongMarathi)
            Text(
              '✓ Strong Marathi detected - Response will be in Marathi',
              style: TextStyle(color: color, fontSize: 11),
            )
          else if (analysis.isStrongEnglish)
            Text(
              '✓ Strong English detected - Response will be in English',
              style: TextStyle(color: color, fontSize: 11),
            )
          else if (analysis.isMixed)
            Text(
              '⚠ Mixed language detected - Using app language setting',
              style: TextStyle(color: color, fontSize: 11),
            ),
        ],
      ),
    );
  }

  /// Widget: Localized Input Field
  Widget _buildInputField(String language) {
    return TextField(
      controller: _queryController,
      maxLines: 5,
      decoration: InputDecoration(
        hintText: context.str('diagnosis', 'enter'),
        // Use AppStrings for hint text
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        contentPadding: const EdgeInsets.all(16),
        suffixIcon:
            _queryController.text.isNotEmpty ? Icon(Icons.edit) : null,
      ),
    );
  }

  /// Widget: Localized Info Cards
  Widget _buildInfoCards(String language) {
    return Column(
      children: [
        _buildInfoCard(
          icon: Icons.note_rounded,
          title: context.l('How to describe', 'कसे वर्णन करा'),
          description: context.l(
            'Be specific about the problem',
            'समस्येबद्दल विशिष्ट व्हा',
          ),
        ),
        const SizedBox(height: 12),
        _buildInfoCard(
          icon: Icons.language_rounded,
          title: context.l('Any language', 'कोणतीही भाषा'),
          description: context.l(
            'Works with English or Marathi',
            'इंग्रजी किंवा मराठीसह कार्य करते',
          ),
        ),
      ],
    );
  }

  /// Helper: Info Card
  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.green),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Widget: Localized Analyze Button
  Widget _buildAnalyzeButton() {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: _isAnalyzing ? null : _handleAnalysis,
        icon: _isAnalyzing
            ? SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(Colors.white),
                ),
              )
            : Icon(Icons.analytics_rounded),
        label: LocalizedText(
          _isAnalyzing ? 'Analyzing...' : 'Analyze Issue',
          _isAnalyzing ? 'विश्लेषण करत आहे...' : 'समस्या विश्लेषण करा',
        ),
      ),
    );
  }

  /// Widget: Language Analysis Example
  Widget _buildLanguageAnalysisExample() {
    if (_languageAnalysis == null) return SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '📊 Analysis Details',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.blue[900],
            ),
          ),
          const SizedBox(height: 12),
          _detailedAnalysisRow(
            'Detected Language',
            _languageAnalysis!.detectedLanguage.toUpperCase(),
          ),
          _detailedAnalysisRow(
            'Marathi Percentage',
            '${_languageAnalysis!.marathiPercentage.toStringAsFixed(1)}%',
          ),
          _detailedAnalysisRow(
            'Is Strong Marathi',
            _languageAnalysis!.isStrongMarathi ? 'Yes ✓' : 'No',
          ),
          _detailedAnalysisRow(
            'Is Strong English',
            _languageAnalysis!.isStrongEnglish ? 'Yes ✓' : 'No',
          ),
          _detailedAnalysisRow(
            'Is Mixed Language',
            _languageAnalysis!.isMixed ? 'Yes ⚠' : 'No',
          ),
        ],
      ),
    );
  }

  /// Helper: Analysis row
  Widget _detailedAnalysisRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12)),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }
}

// ============================================================================
// INTEGRATION CHECKLIST for Other Screens
// ============================================================================

/// 1. ADD IMPORTS at the top:
/// ```dart
/// import '../utils/app_strings.dart';
/// import '../widgets/localized_widgets.dart';
/// import '../utils/language_detection.dart';
/// ```

/// 2. REPLACE HARDCODED STRINGS:
/// ```dart
/// // Before
/// Text('Home')
/// 
/// // After (Option A)
/// Text(context.str('navigation', 'home'))
/// 
/// // After (Option B)
/// LocalizedText('Home', 'होम')
/// ```

/// 3. USE EXTENSIONS:
/// ```dart
/// if (context.isMarathi) { /* Marathi UI */ }
/// else { /* English UI */ }
/// ```

/// 4. WRAP COMPLEX SCREENS:
/// ```dart
/// LocalizedContent(
///   builder: (context, language) => MyComplexUI(),
/// )
/// ```

/// 5. HANDLE DYNAMIC CONTENT:
/// ```dart
/// final analysis = LanguageDetection.analyzeUserInput(userInput);
/// if (analysis.isStrongMarathi) {
///   // Handle Marathi
/// }
/// ```

/// 6. USE LOCALIZED WIDGETS:
/// ```dart
/// LocalizedButton(enLabel: 'Save', mrLabel: 'जतन करा', ...)
/// LocalizedText('English', 'मराठी')
/// LanguageBuilder(englishBuilder: ..., marathiBuilder: ...)
/// ```

/// That's it! Your screen is now fully localized with smart language detection!
