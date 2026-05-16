import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/language_provider.dart';
import '../providers/diagnosis_provider.dart';
import '../services/groq_vision_service.dart';
import '../services/diagnostic_decision_tree_engine.dart';
import '../utils/app_colors.dart';
import '../utils/app_styles.dart';
import '../utils/app_animations.dart';
import '../widgets/voice_input_sheet.dart';
import '../widgets/shimmer_loading.dart';
import 'solution_screen.dart';

class DiagnosisScreen extends StatefulWidget {
  final String? initialQuery;
  const DiagnosisScreen({super.key, this.initialQuery});

  @override
  State<DiagnosisScreen> createState() => _DiagnosisScreenState();
}

class _DiagnosisScreenState extends State<DiagnosisScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  bool _hasSearched = false;
  bool _isAnalyzing = false;
  String _photoSuggestion = '';

  @override
  void initState() {
    super.initState();
    if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
      _searchCtrl.text = widget.initialQuery!;
      WidgetsBinding.instance.addPostFrameCallback((_) => _doSearch());
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _doSearch() {
    final q = _searchCtrl.text.trim();
    if (q.isEmpty) return;
    FocusScope.of(context).unfocus();
    final lang = context.read<LanguageProvider>();
    context.read<DiagnosisProvider>().diagnose(q, lang.isMarathi() ? 'mr' : 'en');
    setState(() => _hasSearched = true);
  }

  void _openVoice(String lang) async {
    final result = await VoiceInputSheet.show(
      context,
      language: lang,
    );
    if (result != null && result.isNotEmpty) {
      _searchCtrl.text = result;
      _doSearch();
    }
  }

  Future<void> _pickImage(String lang) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.camera, maxWidth: 1280);
    if (image == null || !mounted) return;

    setState(() { _isAnalyzing = true; _photoSuggestion = ''; });
    try {
      final bytes = await File(image.path).readAsBytes();
      final suggestion = await GroqVisionService.instance.analyzeTractorPhoto(
        imageBytes: bytes,
        farmerTextHint: _searchCtrl.text.trim(),
        useMarathi: lang == 'mr',
      );
      if (!mounted) return;
      setState(() { _photoSuggestion = suggestion; });
      // Also search with first sentence of suggestion
      final searchQuery = suggestion.split('.').first.trim();
      if (searchQuery.isNotEmpty) {
        _searchCtrl.text = searchQuery;
        final dp = context.read<DiagnosisProvider>();
        dp.diagnose(searchQuery, lang);
        setState(() => _hasSearched = true);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(lang == 'mr' ? 'फोटो विश्लेषण अयशस्वी' : 'Photo analysis failed')));
    } finally {
      if (mounted) setState(() => _isAnalyzing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final langProv = context.watch<LanguageProvider>();
    final isMr = langProv.isMarathi();
    final lang = langProv.currentLanguage;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(isMr ? 'समस्या निदान' : 'Diagnose Issue',
          style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context)),
      ),
      body: Column(children: [
        // Search bar
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          child: Row(children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderLight, width: 1.5),
                ),
                child: TextField(
                  controller: _searchCtrl,
                  focusNode: _searchFocus,
                  onSubmitted: (_) => _doSearch(),
                  style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600),
                  decoration: InputDecoration(
                    hintText: isMr ? '🔍 समस्या शोधा...' : '🔍 Describe the problem...',
                    hintStyle: GoogleFonts.inter(fontSize: 15, color: AppColors.textTertiary),
                    prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary, size: 22),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.mic_rounded, color: AppColors.primary, size: 22),
                      onPressed: () => _openVoice(lang)),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            PressableScale(
              onTap: _doSearch,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: const Color(0xFF1B5E20).withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4))],
                ),
                child: const Icon(Icons.search_rounded, color: Colors.white, size: 22)),
            ),
          ]),
        ),
        // Photo button
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
          child: PressableScale(
            onTap: () => _pickImage(lang),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borderLight)),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.camera_alt_rounded, size: 18, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(isMr ? '📷 फोटो काढून शोधा' : '📷 Scan with Photo',
                  style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primary)),
              ]),
            ),
          ),
        ),
        const Divider(height: 1),
        // Results
        Expanded(child: _buildResults(isMr, lang)),
      ]),
    );
  }

  Widget _buildResults(bool isMr, String lang) {
    return Consumer<DiagnosisProvider>(builder: (_, dp, __) {
      if (dp.isDiagnosing || _isAnalyzing) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SizedBox(height: 8),
            Text(_isAnalyzing
              ? (isMr ? 'फोटो विश्लेषण करत आहे...' : 'Analyzing photo...')
              : (isMr ? 'शोधत आहे...' : 'Searching...'),
              style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
            const SizedBox(height: 20),
            const ShimmerLoading(itemCount: 4, height: 90),
          ]),
        );
      }

      // If photo analysis returned text, show it
      if (_photoSuggestion.isNotEmpty) {
        return _buildPhotoResult(dp, isMr, lang);
      }

      // If auto-selected, go straight to solution
      if (dp.currentProblem != null && dp.diagnosisCandidates.isEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            Navigator.pushReplacement(context, AppAnimations.slideUpRoute(const SolutionScreen()));
          }
        });
        return const Center(child: CircularProgressIndicator());
      }

      // Decision tree
      if (dp.hasDecisionTree) {
        return _buildDecisionTree(dp, isMr, lang);
      }

      // Candidates list
      if (dp.visibleCandidates.isNotEmpty) {
        return _buildCandidates(dp, isMr, lang);
      }

      if (_hasSearched && dp.errorMessage != null) {
        return _buildNoResults(isMr, dp.errorMessage!);
      }

      if (_hasSearched) {
        return _buildNoResults(isMr, isMr ? 'काहीही सापडले नाही' : 'No results found');
      }

      return _buildSuggestionChips(isMr);
    });
  }

  Widget _buildCandidates(DiagnosisProvider dp, bool isMr, String lang) {
    final candidates = dp.visibleCandidates;
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: candidates.length + 1,
      itemBuilder: (_, i) {
        if (i == 0) {
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (dp.diagnosisInfoMessage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(12)),
                  child: Row(children: [
                    const Icon(Icons.info_outline_rounded, size: 18, color: AppColors.primary),
                    const SizedBox(width: 10),
                    Expanded(child: Text(dp.diagnosisInfoMessage!, style: GoogleFonts.inter(
                      fontSize: 13, color: AppColors.textSecondary))),
                  ]),
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(isMr ? '${candidates.length} परिणाम' : '${candidates.length} results found',
                style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textTertiary))),
          ]);
        }
        final c = candidates[i - 1];
        final p = c.problem;
        final delay = Duration(milliseconds: 80 * i);
        return FadeSlideIn(delay: delay, child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: PressableScale(
            onTap: () {
              dp.selectCandidate(p);
              Navigator.push(context, AppAnimations.slideUpRoute(const SolutionScreen()));
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: AppStyles.premiumCard(),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.getSeverityBgColor(p.severity),
                    borderRadius: BorderRadius.circular(12)),
                  child: Icon(AppColors.getSeverityIcon(p.severity), size: 20,
                    color: AppColors.getSeverityColor(p.severity))),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p.getTitle(lang), maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(p.getDescription(lang), maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(fontSize: 12, color: AppColors.textTertiary)),
                ])),
                const SizedBox(width: 8),
                _severityDot(p.severity),
              ]),
            ),
          ),
        ));
      },
    );
  }

  Widget _severityDot(String severity) {
    final c = AppColors.getSeverityColor(severity);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8)),
      child: Text(severity.toUpperCase(), style: GoogleFonts.inter(
        fontSize: 10, fontWeight: FontWeight.w700, color: c, letterSpacing: 0.5)),
    );
  }

  Widget _buildDecisionTree(DiagnosisProvider dp, bool isMr, String lang) {
    final question = dp.currentDecisionQuestion(lang);
    if (question == null) return const SizedBox.shrink();

    final progress = dp.decisionTreeQuestionCount > 0
        ? dp.decisionTreeQuestionIndex / dp.decisionTreeQuestionCount
        : 0.0;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        LinearProgressIndicator(
          value: progress,
          backgroundColor: AppColors.surfaceDim,
          valueColor: const AlwaysStoppedAnimation(AppColors.primary),
          borderRadius: BorderRadius.circular(4)),
        const SizedBox(height: 20),
        Text(isMr ? 'अधिक माहिती सांगा' : 'Tell us more',
          style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text(question,
          style: GoogleFonts.inter(fontSize: 15, color: AppColors.textSecondary, height: 1.5)),
        const SizedBox(height: 20),
        ...[DecisionAnswer.yes, DecisionAnswer.no, DecisionAnswer.notSure].map((ans) {
          final label = ans == DecisionAnswer.yes
              ? (isMr ? 'होय' : 'Yes')
              : ans == DecisionAnswer.no
                  ? (isMr ? 'नाही' : 'No')
                  : (isMr ? 'माहित नाही' : 'Not sure');
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: PressableScale(
              onTap: () {
                dp.answerDecisionQuestion(ans, lang);
                if (dp.currentProblem != null) {
                  Navigator.push(context, AppAnimations.slideUpRoute(const SolutionScreen()));
                }
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: AppStyles.premiumCard(),
                child: Text(label, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500))),
            ),
          );
        }),
      ]),
    );
  }

  Widget _buildPhotoResult(DiagnosisProvider dp, bool isMr, String lang) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: AppStyles.premiumCard(color: AppColors.primarySurface),
          child: Row(children: [
            const Icon(Icons.auto_awesome_rounded, color: AppColors.primary),
            const SizedBox(width: 12),
            Expanded(child: Text(isMr ? 'AI विश्लेषण पूर्ण' : 'AI Analysis Complete',
              style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.primary))),
          ]),
        ),
        const SizedBox(height: 16),
        Text(_photoSuggestion, style: GoogleFonts.inter(
          fontSize: 14, color: AppColors.textSecondary, height: 1.6)),
        const SizedBox(height: 20),
        if (dp.visibleCandidates.isNotEmpty) ...[
          Text(isMr ? 'संबंधित समस्या:' : 'Related issues:',
            style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          ...dp.visibleCandidates.map((c) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: PressableScale(
              onTap: () {
                dp.selectCandidate(c.problem);
                Navigator.push(context, AppAnimations.slideUpRoute(const SolutionScreen()));
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: AppStyles.premiumCard(),
                child: Row(children: [
                  Icon(AppColors.getSeverityIcon(c.problem.severity), size: 20,
                    color: AppColors.getSeverityColor(c.problem.severity)),
                  const SizedBox(width: 12),
                  Expanded(child: Text(c.problem.getTitle(lang),
                    style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500))),
                  const Icon(Icons.chevron_right, size: 20, color: AppColors.textTertiary),
                ]),
              ),
            ),
          )),
        ],
      ]),
    );
  }

  Widget _buildNoResults(bool isMr, String message) {
    return Center(child: Padding(
      padding: const EdgeInsets.all(40),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant, shape: BoxShape.circle),
          child: const Icon(Icons.search_off_rounded, size: 40, color: AppColors.textTertiary)),
        const SizedBox(height: 20),
        Text(message, textAlign: TextAlign.center,
          style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
        const SizedBox(height: 8),
        Text(isMr ? 'वेगळे शब्द वापरून पहा' : 'Try different keywords',
          style: GoogleFonts.inter(fontSize: 14, color: AppColors.textTertiary)),
      ]),
    ));
  }

  Widget _buildSuggestionChips(bool isMr) {
    final suggestions = isMr
        ? ['इंजिन सुरू नाही', 'काळा धूर', 'ब्रेक', 'हायड्रॉलिक', 'बॅटरी', 'पंचर', 'तेल लीक']
        : ['Engine won\'t start', 'Black smoke', 'Brakes', 'Hydraulic', 'Battery', 'Flat tire', 'Oil leak'];

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(isMr ? 'सामान्य समस्या' : 'Common Problems',
          style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 14),
        Wrap(spacing: 8, runSpacing: 8, children: suggestions.map((s) =>
          PressableScale(
            onTap: () { _searchCtrl.text = s; _doSearch(); },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: AppStyles.premiumCard(),
              child: Text(s, style: GoogleFonts.inter(
                fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textSecondary))),
          ),
        ).toList()),
      ]),
    );
  }
}
