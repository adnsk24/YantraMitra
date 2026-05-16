import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/language_provider.dart';
import '../providers/diagnosis_provider.dart';
import '../services/mechanic_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_styles.dart';
import '../utils/app_animations.dart';
import 'solution_screen.dart';
import 'nearby_mechanics_screen.dart';

class EmergencyScreen extends StatefulWidget {
  const EmergencyScreen({super.key});
  @override
  State<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends State<EmergencyScreen> {
  final MechanicService _ms = MechanicService();
  MechanicDetails? _mechanic;

  @override
  void initState() {
    super.initState();
    _ms.getMechanicDetails().then((d) {
      if (mounted) setState(() => _mechanic = d);
    });
  }

  Future<void> _call(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone.replaceAll(' ', ''));
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    final isMr = context.watch<LanguageProvider>().isMarathi();
    final lang = context.read<LanguageProvider>().currentLanguage;

    // Critical (red severity) problems
    final criticalLabels = isMr
      ? ['इंजिन ओव्हरहीट', 'तेल दाब कमी', 'ब्रेक खराब', 'डीझेल लीक']
      : ['Engine Overheating', 'Low Oil Pressure', 'Brakes Failing', 'Diesel Leaking'];
    final criticalQueries = ['overheating', 'oil pressure', 'brakes weak', 'diesel leak'];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(isMr ? 'तातडीची सहायत' : 'Emergency Help',
          style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.5))),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        // Emergency call card
        FadeSlideIn(child: Container(
          padding: const EdgeInsets.all(20),
          decoration: AppStyles.gradientCard(gradient: AppColors.emergencyGradient, borderRadius: 24),
          child: Column(children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle),
              child: const Icon(Icons.phone_in_talk_rounded, color: Colors.white, size: 36)),
            const SizedBox(height: 16),
            Text(isMr ? 'तातडीने मेकॅनिक कॉल करा' : 'Call Mechanic Now',
              style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
            const SizedBox(height: 8),
            Text(_mechanic?.name ?? 'Demo Mechanic',
              style: GoogleFonts.inter(fontSize: 14, color: Colors.white70)),
            const SizedBox(height: 16),
            SizedBox(width: double.infinity, child: ElevatedButton.icon(
              onPressed: () => _call(_mechanic?.phone ?? '+919022270070'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white, foregroundColor: AppColors.severityRed,
                padding: const EdgeInsets.symmetric(vertical: 14)),
              icon: const Icon(Icons.call_rounded),
              label: Text(isMr ? 'कॉल करा' : 'Call Now',
                style: GoogleFonts.inter(fontWeight: FontWeight.w700)))),
          ]),
        )),
        const SizedBox(height: 24),

        // Safety checklist
        FadeSlideIn(delay: const Duration(milliseconds: 100), child: Container(
          padding: const EdgeInsets.all(16),
          decoration: AppStyles.premiumCard(color: const Color(0xFFFFF8E1)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.warning_amber_rounded, size: 20, color: AppColors.severityOrange),
              const SizedBox(width: 8),
              Text(isMr ? 'सुरक्षा चेकलिस्ट' : 'Safety Checklist',
                style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.severityOrange)),
            ]),
            const SizedBox(height: 12),
            ...(isMr
              ? ['इंजिन बंद करा', 'पार्किंग ब्रेक लावा', 'सुरक्षित ठिकाणी जा', 'मदत बोलवा']
              : ['Stop the engine', 'Engage parking brake', 'Move to safe location', 'Call for help']
            ).map((s) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                const Icon(Icons.check_circle_outline_rounded, size: 18, color: AppColors.severityOrange),
                const SizedBox(width: 10),
                Text(s, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
              ]),
            )),
          ]),
        )),
        const SizedBox(height: 24),

        // Critical problems quick access
        Text(isMr ? 'गंभीर समस्या' : 'Critical Issues',
          style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 14),
        ...criticalLabels.asMap().entries.map((e) {
          final i = e.key;
          return FadeSlideIn(
            delay: Duration(milliseconds: 200 + i * 60),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PressableScale(
                onTap: () async {
                  final dp = context.read<DiagnosisProvider>();
                  await dp.diagnose(criticalQueries[i], lang);
                  await Future.delayed(const Duration(milliseconds: 300));
                  if (!mounted) return;
                  if (dp.visibleCandidates.isNotEmpty) {
                    dp.selectCandidate(dp.visibleCandidates.first.problem);
                    Navigator.push(context, AppAnimations.slideUpRoute(const SolutionScreen()));
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: AppStyles.premiumCard(),
                  child: Row(children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.severityRedBg, borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.emergency_rounded, size: 18, color: AppColors.severityRed)),
                    const SizedBox(width: 12),
                    Expanded(child: Text(e.value, style: GoogleFonts.inter(
                      fontSize: 14, fontWeight: FontWeight.w600))),
                    const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.textTertiary),
                  ]),
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 16),
        // Find mechanic button
        FadeSlideIn(delay: const Duration(milliseconds: 500), child:
          SizedBox(width: double.infinity, child: OutlinedButton.icon(
            onPressed: () => Navigator.push(context,
              AppAnimations.slideUpRoute(const NearbyMechanicsScreen())),
            icon: const Icon(Icons.location_on_rounded),
            label: Text(isMr ? 'जवळचा मेकॅनिक शोधा' : 'Find Nearby Mechanic')))),
      ]),
    );
  }
}
