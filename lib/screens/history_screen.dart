import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/language_provider.dart';
import '../providers/history_provider.dart';
import '../providers/diagnosis_provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_styles.dart';
import '../utils/app_animations.dart';
import '../widgets/premium_empty_state.dart';
import 'solution_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HistoryProvider>().loadHistory();
    });
  }

  String _formatTimestamp(String timestamp, bool isMr) {
    try {
      final dt = DateTime.parse(timestamp);
      final now = DateTime.now();
      final diff = now.difference(dt);
      if (diff.inDays == 0) return DateFormat('HH:mm').format(dt);
      if (diff.inDays == 1) return isMr ? 'काल' : 'Yesterday';
      if (diff.inDays < 7) return isMr ? '${diff.inDays} दिवसांपूर्वी' : '${diff.inDays} days ago';
      return DateFormat('MMM dd, yyyy').format(dt);
    } catch (_) { return timestamp; }
  }

  Future<void> _viewItem(dynamic item) async {
    final dp = context.read<DiagnosisProvider>();
    final lp = context.read<LanguageProvider>();
    await dp.openHistoryItem(item.problemId, item.query, lp.isMarathi() ? 'mr' : 'en');
    if (!mounted || dp.currentProblem == null) return;
    Navigator.push(context, AppAnimations.slideUpRoute(const SolutionScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final isMr = context.watch<LanguageProvider>().isMarathi();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(isMr ? 'शोध इतिहास' : 'Search History',
          style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w700)),
        actions: [
          Consumer<HistoryProvider>(builder: (_, hp, __) {
            if (hp.history.isEmpty) return const SizedBox.shrink();
            return IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.textTertiary),
              onPressed: () => _showClearDialog(isMr));
          }),
        ],
      ),
      body: Consumer<HistoryProvider>(builder: (_, hp, __) {
        if (hp.isLoading) return const Center(child: CircularProgressIndicator());
        if (hp.history.isEmpty) {
          return PremiumEmptyState(
            icon: Icons.history_rounded,
            title: isMr ? 'कोणताही इतिहास नाही' : 'No history yet',
            subtitle: isMr ? 'आपल्या शोधांचा इतिहास येथे दिसेल' : 'Your search history will appear here');
        }
        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: hp.history.length,
          itemBuilder: (_, i) {
            final h = hp.history[i];
            return FadeSlideIn(
              delay: Duration(milliseconds: 50 * i.clamp(0, 10)),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Dismissible(
                  key: ValueKey(h.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: AppColors.severityRedBg,
                      borderRadius: BorderRadius.circular(16)),
                    child: const Icon(Icons.delete_rounded, color: AppColors.severityRed)),
                  onDismissed: (_) => hp.loadHistory(),
                  child: PressableScale(
                    onTap: () => _viewItem(h),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: AppStyles.premiumCard(),
                      child: Row(children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.primarySurface,
                            borderRadius: BorderRadius.circular(12)),
                          child: const Icon(Icons.search_rounded, size: 18, color: AppColors.primary)),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(h.query, maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text(_formatTimestamp(h.timestamp, isMr),
                            style: GoogleFonts.inter(fontSize: 12, color: AppColors.textTertiary)),
                        ])),
                        const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.textTertiary),
                      ]),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }

  void _showClearDialog(bool isMr) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: Text(isMr ? 'इतिहास साफ करा?' : 'Clear History?'),
      content: Text(isMr ? 'सर्व इतिहास हटवला जाईल.' : 'All history will be deleted.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx),
          child: Text(isMr ? 'रद्द' : 'Cancel')),
        TextButton(
          onPressed: () { context.read<HistoryProvider>().clearHistory(); Navigator.pop(ctx); },
          style: TextButton.styleFrom(foregroundColor: AppColors.severityRed),
          child: Text(isMr ? 'साफ करा' : 'Clear')),
      ],
    ));
  }
}
