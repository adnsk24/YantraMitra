import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../database/expert_suggestions.dart';
import '../providers/language_provider.dart';
import '../providers/history_provider.dart';
import '../providers/diagnosis_provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_styles.dart';
import '../utils/app_animations.dart';
import '../widgets/voice_input_sheet.dart';
import '../widgets/language_switch_sheet.dart';
import 'diagnosis_screen.dart';
import 'history_screen.dart';
import 'nearby_mechanics_screen.dart';
import 'maintenance_tips_screen.dart';
import 'emergency_screen.dart';
import 'saved_solutions_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HistoryProvider>().loadHistory();
    });
  }

  void _openDiagnosis({String? prefill}) {
    Navigator.push(
      context,
      AppAnimations.slideUpRoute(DiagnosisScreen(initialQuery: prefill)),
    );
  }

  void _openVoiceInput(String lang) async {
    final result = await VoiceInputSheet.show(
      context,
      language: lang,
    );
    if (result != null && result.isNotEmpty) {
      _openDiagnosis(prefill: result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, langProv, _) {
        final isMr = langProv.isMarathi();
        final lang = langProv.currentLanguage;
        return Scaffold(
          backgroundColor: AppColors.background,
          body: Stack(
            children: [
              // Main scrollable content
              CustomScrollView(
                slivers: [
                  _buildPremiumAppBar(isMr, langProv),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        const SizedBox(height: 12),
                        _buildPremiumHeroSection(isMr),
                        const SizedBox(height: 28),
                        _buildSearchBar(isMr),
                        const SizedBox(height: 24),
                        _buildQuickFeatures(isMr),
                        const SizedBox(height: 28),
                        _buildRecentSearchesSection(isMr),
                        const SizedBox(height: 28),
                        _buildSmartSuggestions(isMr),
                        const SizedBox(height: 28),
                        _buildSeasonalHighlight(isMr),
                        const SizedBox(height: 24),
                        _buildEmergencyBanner(isMr),
                        const SizedBox(height: 20),
                      ]),
                    ),
                  ),
                ],
              ),

              // Floating animated mic button
              Positioned(
                bottom: 28,
                right: 20,
                child: AnimatedMicButton(
                  onTap: () => _openVoiceInput(lang),
                  isListening: false,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  SliverAppBar _buildPremiumAppBar(bool isMr, LanguageProvider langProv) {
    final hour = DateTime.now().hour;
    final greeting = isMr
        ? (hour < 12
            ? 'सुप्रभात'
            : hour < 17
                ? 'नमस्कार'
                : 'शुभ संध्या')
        : (hour < 12
            ? 'Good Morning'
            : hour < 17
                ? 'Good Afternoon'
                : 'Good Evening');

    return SliverAppBar(
      floating: true,
      snap: true,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      toolbarHeight: 64,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primaryGreen.withOpacity(0.95),
                AppColors.primaryGreenMedium.withOpacity(0.95),
              ],
            ),
          ),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: Colors.transparent),
          ),
        ),
      ),
      title: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: const Center(
              child: Icon(Icons.agriculture_rounded, color: Colors.white, size: 22),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                greeting,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
              Text(
                'YantraMitra',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        // Language Switch Button
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Center(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => LanguageSwitchSheet.show(context),
                borderRadius: BorderRadius.circular(10),
                splashColor: Colors.white.withOpacity(0.2),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
                  ),
                  child: Center(
                    child: Text(
                      isMr ? '🇮🇳' : '🇬🇧',
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        // More Options Menu
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Center(
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
              ),
              child: PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert_rounded, color: Colors.white, size: 20),
                onSelected: (value) {
                  if (value == 'history') {
                    Navigator.push(context, AppAnimations.fadeRoute(const HistoryScreen()));
                  } else if (value == 'saved') {
                    Navigator.push(context, AppAnimations.fadeRoute(const SavedSolutionsScreen()));
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(value: 'history', child: Text(isMr ? 'इतिहास' : 'History')),
                  PopupMenuItem(value: 'saved', child: Text(isMr ? 'सहेजलेले' : 'Saved')),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPremiumHeroSection(bool isMr) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1B5E20).withOpacity(0.3),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
                ),
                child: const Icon(Icons.agriculture_rounded, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isMr ? 'आपल्या यंत्राचे स्वास्थ्य' : 'Your Machine Health',
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isMr ? 'समस्या ओळखा, सोडवा आणि शिका' : 'Identify, solve & learn instantly',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withOpacity(0.9),
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(bool isMr) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderLight, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        readOnly: true,
        onTap: () => _openDiagnosis(),
        style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: isMr ? '🔍 समस्या शोधा...' : '🔍 Search problems...',
          hintStyle: GoogleFonts.inter(fontSize: 15, color: AppColors.textTertiary),
          filled: true,
          fillColor: Colors.transparent,
          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary, size: 22),
          suffixIcon: const Icon(Icons.mic_rounded, color: AppColors.primary, size: 22),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  Widget _buildQuickFeatures(bool isMr) {
    final features = [
      (
        icon: Icons.image_rounded,
        label: isMr ? 'चित्र अपलोड' : 'Upload Photo',
        color: const Color(0xFF1B5E20),
        onTap: () => _openDiagnosis()
      ),
      (
        icon: Icons.location_on_rounded,
        label: isMr ? 'मिस्त्री खोजा' : 'Find Mechanic',
        color: const Color(0xFF0D47A1),
        onTap: () => Navigator.push(context, AppAnimations.slideUpRoute(const NearbyMechanicsScreen()))
      ),
      (
        icon: Icons.build_rounded,
        label: isMr ? 'देखभाल टिप्स' : 'Maintenance',
        color: const Color(0xFFF57C00),
        onTap: () => Navigator.push(context, AppAnimations.slideUpRoute(const MaintenanceTipsScreen()))
      ),
      (
        icon: Icons.warning_rounded,
        label: isMr ? 'आपातकाल' : 'Emergency',
        color: const Color(0xFFC62828),
        onTap: () => Navigator.push(context, AppAnimations.slideUpRoute(const EmergencyScreen()))
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 0.95,
      ),
      itemCount: features.length,
      itemBuilder: (context, index) {
        final feature = features[index];
        return FadeSlideIn(
          delay: Duration(milliseconds: 100 * index),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: feature.onTap,
              borderRadius: BorderRadius.circular(22),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      feature.color.withOpacity(0.9),
                      feature.color.withOpacity(0.7),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: feature.color.withOpacity(0.25),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 1.5,
                        ),
                      ),
                      child: Icon(feature.icon, size: 28, color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      feature.label,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRecentSearchesSection(bool isMr) {
    return Consumer<HistoryProvider>(
      builder: (context, historyProv, _) {
        final searches = historyProv.history.take(3).toList();
        if (searches.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 12),
              child: Text(
                isMr ? 'हाल की खोज' : 'Recent Searches',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: searches.length,
              itemBuilder: (context, index) {
                final search = searches[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => _openDiagnosis(prefill: search.query),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: AppColors.white,
                          border: Border.all(color: AppColors.borderLight, width: 1),
                          boxShadow: AppStyles.softShadow,
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.history_rounded, color: AppColors.textTertiary, size: 18),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                search.query,
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: AppColors.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Icon(Icons.arrow_forward_rounded, color: AppColors.textTertiary, size: 16),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildSmartSuggestions(bool isMr) {
    final suggestions = [
      (
        title: isMr ? 'गर्मीचे रखरखाव' : 'Summer Care',
        desc: isMr ? 'हीट म्यानेजमेंट टिप्स' : 'Heat management tips',
        icon: Icons.whatshot_rounded,
        color: const Color(0xFFFF6F00),
      ),
      (
        title: isMr ? 'बेल्ट समस्या' : 'Belt Issues',
        desc: isMr ? 'सामान्य समस्याएं' : 'Common problems',
        icon: Icons.settings_rounded,
        color: const Color(0xFF7C4DFF),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Text(
            isMr ? 'स्मार्ट सुझाव' : 'Smart Suggestions',
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: suggestions.length,
          itemBuilder: (context, index) {
            final s = suggestions[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      s.color.withOpacity(0.1),
                      s.color.withOpacity(0.05),
                    ],
                  ),
                  border: Border.all(color: s.color.withOpacity(0.15), width: 1),
                ),
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: s.color.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(s.icon, color: s.color, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.title,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            s.desc,
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: s.color.withOpacity(0.5),
                      size: 14,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSeasonalHighlight(bool isMr) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.accentAmber.withOpacity(0.15),
            AppColors.accentAmber.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.accentAmber.withOpacity(0.2), width: 1),
        boxShadow: AppStyles.softShadow,
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.accentAmber.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.calendar_today_rounded, color: AppColors.accentAmber, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isMr ? 'मौसमी देखभाल' : 'Seasonal Care',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isMr ? 'इस मौसम के लिए रखरखाव सुझाव' : 'Maintenance tips for this season',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_rounded, color: AppColors.accentAmber.withOpacity(0.7), size: 20),
        ],
      ),
    );
  }

  Widget _buildEmergencyBanner(bool isMr) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => Navigator.push(context, AppAnimations.slideUpRoute(const EmergencyScreen())),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.severityRed.withOpacity(0.1),
                AppColors.severityRed.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.severityRed.withOpacity(0.2), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: AppColors.severityRed.withOpacity(0.1),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.severityRed.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.emergency_rounded, color: AppColors.severityRed, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isMr ? 'आपातकालीन सहायता' : 'Emergency Support',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.severityRed,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isMr ? 'तुरंत मिस्त्रीसाठी संपर्क करा' : 'Contact mechanic immediately',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
