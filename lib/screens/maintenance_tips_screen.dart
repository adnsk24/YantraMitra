import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../database/seasonal_maintenance_data.dart';
import '../database/expert_suggestions.dart';
import '../providers/language_provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_styles.dart';
import '../utils/app_animations.dart';

class MaintenanceTipsScreen extends StatelessWidget {
  const MaintenanceTipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isMr = context.watch<LanguageProvider>().isMarathi();
    final advisory = getSeasonalAdvisory(DateTime.now());

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(isMr ? 'रखरखाव सूचना' : 'Maintenance Tips',
          style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.5))),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        // Current season
        FadeSlideIn(child: _seasonCard(advisory.current, isMr, true)),
        const SizedBox(height: 16),
        FadeSlideIn(delay: const Duration(milliseconds: 100),
          child: _seasonCard(advisory.next, isMr, false)),
        const SizedBox(height: 24),

        // Expert tips
        FadeSlideIn(delay: const Duration(milliseconds: 200), child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.tips_and_updates_rounded, size: 20, color: AppColors.accentAmber),
              const SizedBox(width: 8),
              Text(isMr ? 'तज्ज्ञ सूचना' : 'Expert Tips',
                style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700)),
            ]),
            const SizedBox(height: 14),
            ...expertSuggestions.asMap().entries.map((e) {
              final i = e.key;
              final tip = e.value.forLanguage(isMr ? 'mr' : 'en');
              return FadeSlideIn(
                delay: Duration(milliseconds: 250 + i * 60),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: AppStyles.premiumCard(),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Container(
                        width: 28, height: 28,
                        decoration: BoxDecoration(
                          color: AppColors.accentAmber.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8)),
                        child: Center(child: Text('${i + 1}', style: GoogleFonts.inter(
                          fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.accentAmber)))),
                      const SizedBox(width: 12),
                      Expanded(child: Text(tip, style: GoogleFonts.inter(
                        fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textSecondary, height: 1.45))),
                    ]),
                  ),
                ),
              );
            }),
          ],
        )),
      ]),
    );
  }

  Widget _seasonCard(SeasonalMaintenancePlan plan, bool isMr, bool isCurrent) {
    final name = isMr ? plan.seasonMr : plan.seasonEn;
    final tasks = isMr ? plan.tasksMr : plan.tasksEn;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: isCurrent
          ? const LinearGradient(colors: [Color(0xFF1B6B2E), Color(0xFF2E8B42)])
          : null,
        color: isCurrent ? null : AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: isCurrent ? null : Border.all(color: AppColors.borderLight),
        boxShadow: AppStyles.softShadow),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(isCurrent ? Icons.wb_sunny_rounded : Icons.schedule_rounded,
            size: 20, color: isCurrent ? Colors.white : AppColors.textTertiary),
          const SizedBox(width: 8),
          Text(isCurrent ? (isMr ? 'सध्याचा हंगाम' : 'Current Season') : (isMr ? 'पुढचा हंगाम' : 'Next Season'),
            style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600,
              color: isCurrent ? Colors.white70 : AppColors.textTertiary)),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isCurrent ? Colors.white.withValues(alpha: 0.2) : AppColors.primarySurface,
              borderRadius: BorderRadius.circular(8)),
            child: Text(name, style: GoogleFonts.inter(
              fontSize: 12, fontWeight: FontWeight.w600,
              color: isCurrent ? Colors.white : AppColors.primary))),
        ]),
        const SizedBox(height: 14),
        ...tasks.map((t) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              margin: const EdgeInsets.only(top: 6), width: 6, height: 6,
              decoration: BoxDecoration(shape: BoxShape.circle,
                color: isCurrent ? Colors.white60 : AppColors.primary)),
            const SizedBox(width: 10),
            Expanded(child: Text(t, style: GoogleFonts.inter(
              fontSize: 13, fontWeight: FontWeight.w500, height: 1.4,
              color: isCurrent ? Colors.white.withValues(alpha: 0.9) : AppColors.textSecondary))),
          ]),
        )),
      ]),
    );
  }
}
