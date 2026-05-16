import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/language_provider.dart';
import '../providers/diagnosis_provider.dart';
import '../providers/saved_solutions_provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_styles.dart';
import '../utils/app_animations.dart';
import '../services/tts_service.dart';
import '../widgets/shimmer_loading.dart';
import 'nearby_mechanics_screen.dart';

class SolutionScreen extends StatefulWidget {
  const SolutionScreen({super.key});
  @override
  State<SolutionScreen> createState() => _SolutionScreenState();
}

class _SolutionScreenState extends State<SolutionScreen> {
  final TTSService _tts = TTSService();
  bool _isSpeaking = false;
  final Set<int> _expandedSteps = {};
  final Set<int> _completedSteps = {};

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  void _speakSolution(String text) async {
    if (_isSpeaking) {
      await _tts.stop();
      setState(() => _isSpeaking = false);
    } else {
      setState(() => _isSpeaking = true);
      final lang = context.read<LanguageProvider>();
      await _tts.speak(text, lang.currentLanguage);
      if (mounted) setState(() => _isSpeaking = false);
    }
  }

  void _shareSolution(String title, List<String> steps) {
    final text = '$title\n\n${steps.asMap().entries.map((e) => '${e.key + 1}. ${e.value}').join('\n')}\n\n— YantraMitra AI';
    Share.share(text);
  }

  @override
  Widget build(BuildContext context) {
    final langProv = context.watch<LanguageProvider>();
    final isMr = langProv.isMarathi();
    final lang = langProv.currentLanguage;
    final dp = context.watch<DiagnosisProvider>();
    final problem = dp.currentProblem;
    final solutions = dp.currentSolutions;

    if (problem == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(backgroundColor: AppColors.background),
        body: const Center(child: ShimmerLoading()),
      );
    }

    final severity = problem.severity;
    final sevColor = AppColors.getSeverityColor(severity);
    final sevBg = AppColors.getSeverityBgColor(severity);
    final sevLabel = AppColors.getSeverityLabel(severity, lang);
    final sevIcon = AppColors.getSeverityIcon(severity);
    final title = problem.getTitle(lang);
    final desc = problem.getDescription(lang);
    final materials = problem.getRequiredMaterials(lang).split('\n').where((s) => s.trim().isNotEmpty).toList();
    final steps = solutions.map((s) => s.getStep(lang)).toList();
    final savedProv = context.watch<SavedSolutionsProvider>();
    final isSaved = savedProv.isSaved(problem.id);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(slivers: [
        // Severity hero header
        SliverAppBar(
          expandedHeight: 180, pinned: true,
          backgroundColor: sevColor,
          foregroundColor: Colors.white,
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: BoxDecoration(gradient: AppColors.severityGradient(severity)),
              padding: const EdgeInsets.fromLTRB(24, 90, 24, 20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.end, children: [
                Row(children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10)),
                    child: Icon(sevIcon, color: Colors.white, size: 22)),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20)),
                    child: Text(sevLabel, style: GoogleFonts.inter(
                      fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white))),
                ]),
                const SizedBox(height: 12),
                Text(title, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -0.5)),
              ]),
            ),
          ),
          actions: [
            IconButton(
              icon: Icon(isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded),
              onPressed: () {
                if (isSaved) { savedProv.removeSolution(problem.id); }
                else { savedProv.saveSolution(problem.id); }
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(isSaved
                    ? (isMr ? 'काढले' : 'Removed')
                    : (isMr ? 'सेव्ह केले' : 'Saved')),
                  duration: const Duration(seconds: 1)));
              }),
            const SizedBox(width: 4),
          ],
        ),
        // Content
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
          sliver: SliverList(delegate: SliverChildListDelegate([
            // Description
            FadeSlideIn(child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.borderLight, width: 1.5),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(isMr ? 'समस्या वर्णन' : 'Problem Description',
                  style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.primary, letterSpacing: -0.3)),
                const SizedBox(height: 12),
                Text(desc, style: GoogleFonts.inter(fontSize: 15, color: AppColors.textSecondary, height: 1.6, fontWeight: FontWeight.w500)),
              ]),
            )),
            const SizedBox(height: 20),

            // Listen & share buttons
            FadeSlideIn(delay: const Duration(milliseconds: 100), child: Row(children: [
              Expanded(child: _actionBtn(
                icon: _isSpeaking ? Icons.stop_rounded : Icons.volume_up_rounded,
                label: _isSpeaking ? (isMr ? 'थांबा' : 'Stop') : (isMr ? 'ऐका' : 'Listen'),
                color: AppColors.primary,
                onTap: () => _speakSolution(steps.join('. ')))),
              const SizedBox(width: 10),
              Expanded(child: _actionBtn(
                icon: Icons.share_rounded,
                label: isMr ? 'शेअर' : 'Share',
                color: AppColors.info,
                onTap: () => _shareSolution(title, steps))),
            ])),
            const SizedBox(height: 24),

            // Steps header
            FadeSlideIn(delay: const Duration(milliseconds: 150), child:
              Row(children: [
                Text(isMr ? 'समधान' : 'Solution Steps',
                  style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                const Spacer(),
                Text('${_completedSteps.length}/${steps.length}',
                  style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textTertiary)),
              ]),
            ),
            const SizedBox(height: 4),
            FadeSlideIn(delay: const Duration(milliseconds: 180), child:
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: steps.isEmpty ? 0 : _completedSteps.length / steps.length,
                  backgroundColor: AppColors.surfaceDim,
                  valueColor: AlwaysStoppedAnimation(sevColor),
                  minHeight: 4),
              ),
            ),
            const SizedBox(height: 16),

            // Steps
            ...steps.asMap().entries.map((e) {
              final idx = e.key;
              final step = e.value;
              final isComplete = _completedSteps.contains(idx);
              return FadeSlideIn(
                delay: Duration(milliseconds: 200 + idx * 80),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: PressableScale(
                    onTap: () => setState(() {
                      if (isComplete) { _completedSteps.remove(idx); }
                      else { _completedSteps.add(idx); }
                    }),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isComplete ? sevBg : AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: isComplete ? sevColor.withValues(alpha: 0.3) : AppColors.borderLight)),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Container(
                          width: 30, height: 30,
                          decoration: BoxDecoration(
                            color: isComplete ? sevColor : sevColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10)),
                          child: Center(child: isComplete
                            ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
                            : Text('${idx + 1}', style: GoogleFonts.inter(
                                fontSize: 14, fontWeight: FontWeight.w700, color: sevColor)))),
                        const SizedBox(width: 12),
                        Expanded(child: Text(step, style: GoogleFonts.inter(
                          fontSize: 14, fontWeight: FontWeight.w500,
                          color: isComplete ? AppColors.textTertiary : AppColors.textPrimary,
                          height: 1.5,
                          decoration: isComplete ? TextDecoration.lineThrough : null))),
                        IconButton(
                          icon: const Icon(Icons.volume_up_outlined, size: 18),
                          color: AppColors.textTertiary,
                          onPressed: () => _speakSolution(step),
                          padding: EdgeInsets.zero, constraints: const BoxConstraints()),
                      ]),
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 24),

            // Materials
            if (materials.isNotEmpty)
              FadeSlideIn(delay: Duration(milliseconds: 200 + steps.length * 80), child:
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: AppStyles.premiumCard(color: const Color(0xFFFFF8E1)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      const Icon(Icons.handyman_rounded, size: 18, color: Color(0xFF6D4C41)),
                      const SizedBox(width: 8),
                      Text(isMr ? 'आवश्यक साहित्य' : 'Required Materials',
                        style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: const Color(0xFF6D4C41))),
                    ]),
                    const SizedBox(height: 12),
                    ...materials.map((m) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(children: [
                        Container(width: 6, height: 6, decoration: const BoxDecoration(
                          shape: BoxShape.circle, color: Color(0xFF6D4C41))),
                        const SizedBox(width: 10),
                        Expanded(child: Text(m, style: GoogleFonts.inter(
                          fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textSecondary))),
                      ]),
                    )),
                  ]),
                ),
              ),
            const SizedBox(height: 20),

            // Mechanic CTA for orange/red
            if (severity != 'green')
              FadeSlideIn(delay: Duration(milliseconds: 300 + steps.length * 80), child:
                PressableScale(
                  onTap: () => Navigator.push(context,
                    AppAnimations.slideUpRoute(const NearbyMechanicsScreen())),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: AppStyles.gradientCard(
                      gradient: severity == 'red' ? AppColors.emergencyGradient : AppColors.severityGradient('orange')),
                    child: Row(children: [
                      const Icon(Icons.location_on_rounded, color: Colors.white, size: 24),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(isMr ? 'जवळचा मेकॅनिक शोधा' : 'Find Nearby Mechanic',
                          style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                        Text(severity == 'red'
                          ? (isMr ? 'तातडीची दुरुस्ती आवश्यक!' : 'Urgent repair needed!')
                          : (isMr ? 'व्यावसायिक तपासणी सुचवली' : 'Professional inspection recommended'),
                          style: GoogleFonts.inter(fontSize: 12, color: Colors.white70)),
                      ])),
                      const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white70, size: 16),
                    ]),
                  ),
                ),
              ),
          ])),
        ),
      ]),
    );
  }

  Widget _actionBtn({required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return PressableScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.2))),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 8),
          Text(label, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: color)),
        ]),
      ),
    );
  }
}
