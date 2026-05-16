import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../providers/diagnosis_provider.dart';
import '../providers/saved_solutions_provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_styles.dart';
import '../utils/app_animations.dart';
import '../widgets/premium_empty_state.dart';
import 'solution_screen.dart';

class SavedSolutionsScreen extends StatefulWidget {
  const SavedSolutionsScreen({super.key});
  @override
  State<SavedSolutionsScreen> createState() => _SavedSolutionsScreenState();
}

class _SavedSolutionsScreenState extends State<SavedSolutionsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SavedSolutionsProvider>().loadSaved();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isMr = context.watch<LanguageProvider>().isMarathi();
    final lang = context.read<LanguageProvider>().currentLanguage;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(isMr ? 'सेव्ह केलेले उपाय' : 'Saved Solutions',
          style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w700))),
      body: Consumer<SavedSolutionsProvider>(builder: (_, sp, __) {
        if (sp.isLoading) return const Center(child: CircularProgressIndicator());
        if (sp.savedSolutions.isEmpty) {
          return PremiumEmptyState(
            icon: Icons.bookmark_border_rounded,
            title: isMr ? 'कोणतेही सेव्ह केलेले उपाय नाहीत' : 'No saved solutions',
            subtitle: isMr ? 'उपाय पाहताना बुकमार्क करा' : 'Bookmark solutions while viewing them');
        }
        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: sp.savedSolutions.length,
          itemBuilder: (_, i) {
            final saved = sp.savedSolutions[i];
            final problemId = saved['problemId'] as int;
            return FadeSlideIn(
              delay: Duration(milliseconds: 60 * i.clamp(0, 10)),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: FutureBuilder(
                  future: sp.getProblem(problemId),
                  builder: (_, snap) {
                    final problem = snap.data;
                    final title = problem?.getTitle(lang) ?? '#$problemId';
                    final sev = problem?.severity ?? 'green';
                    return PressableScale(
                      onTap: () async {
                        if (problem == null) return;
                        final dp = context.read<DiagnosisProvider>();
                        await dp.openHistoryItem(problemId, title, lang);
                        if (!mounted || dp.currentProblem == null) return;
                        Navigator.push(context, AppAnimations.slideUpRoute(const SolutionScreen()));
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: AppStyles.premiumCard(),
                        child: Row(children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.getSeverityBgColor(sev),
                              borderRadius: BorderRadius.circular(12)),
                            child: Icon(AppColors.getSeverityIcon(sev), size: 20,
                              color: AppColors.getSeverityColor(sev))),
                          const SizedBox(width: 14),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(title, maxLines: 2, overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600)),
                            if (problem != null) ...[
                              const SizedBox(height: 4),
                              Text(problem.getDescription(lang), maxLines: 1, overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.inter(fontSize: 12, color: AppColors.textTertiary)),
                            ],
                          ])),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.bookmark_remove_rounded, size: 20, color: AppColors.textTertiary),
                            onPressed: () => sp.removeSolution(problemId)),
                        ]),
                      ),
                    );
                  },
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
