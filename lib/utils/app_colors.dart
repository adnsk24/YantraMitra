import 'package:flutter/material.dart';

/// Premium color palette for YantraMitra AI
/// Organized into semantic groups for consistency
class AppColors {
  // Private constructor to prevent instantiation
  AppColors._();

  // ==================== PRIMARY GREENS ====================
  /// Deep forest green for primary actions and branding
  static const Color primaryGreen = Color(0xFF1B5E20);
  static const Color primary = Color(0xFF1B5E20);

  /// Medium green for interactive elements
  static const Color primaryGreenMedium = Color(0xFF2E7D32);
  static const Color primaryLight = Color(0xFF2E7D32);

  /// Light green for hover and accent states
  static const Color primaryGreenLight = Color(0xFF66BB6A);
  static const Color secondaryLight = Color(0xFF66BB6A);

  /// Softer green for backgrounds
  static const Color primaryGreenSoft = Color(0xFFA5D6A7);
  static const Color secondary = Color(0xFFA5D6A7);

  static const Color primaryDark = Color(0xFF0D4A1E);
  static const Color primarySurface = Color(0xFFE8F5E9);
  static const Color accent = Color(0xFF00C853);
  static const Color accentAmber = Color(0xFFFFB300);

  // ==================== SEVERITY COLORS ====================
  /// DIY/Safe fix - soft green
  static const Color severityGreen = Color(0xFF4CAF50);
  static const Color severityGreenBg = Color(0xFFE8F5E9);
  static const Color severityGreenLight = Color(0xFFC8E6C9);
  static const Color severityGreenBackground = Color(0xFFF1F8E9);

  /// Caution/Warning - amber/orange
  static const Color severityOrange = Color(0xFFFFA726);
  static const Color severityOrangeBg = Color(0xFFFFF3E0);
  static const Color severityAmber = Color(0xFFFFA726);
  static const Color severityAmberLight = Color(0xFFFFE0B2);
  static const Color severityAmberBackground = Color(0xFFFFF3E0);

  /// Critical/Emergency - red
  static const Color severityRed = Color(0xFFEF5350);
  static const Color severityRedBg = Color(0xFFFFEBEE);
  static const Color severityRedLight = Color(0xFFEF9A9A);
  static const Color severityRedBackground = Color(0xFFFFEBEE);

  // ==================== SURFACES & BACKGROUNDS ====================
  /// Light background for cards and surfaces
  static const Color surface = Color(0xFFFAFDFA);
  static const Color surfaceVariant = Color(0xFFF0F5EE);
  static const Color background = Color(0xFFF5F9F3);
  static const Color surfaceDim = Color(0xFFE8EDE6);
  static const Color cardBackground = Color(0xFFFAFDFA);

  /// Dark background (near black)
  static const Color backgroundDark = Color(0xFF0F0F0F);
  static const Color backgroundMedium = Color(0xFF1A1A1A);

  /// True white
  static const Color white = Color(0xFFFFFFFF);

  // ==================== BORDERS ====================
  static const Color border = Color(0xFFDDD9D5);
  static const Color borderLight = Color(0xFFEDE9E4);
  static const Color divider = Color(0xFFF0EDE8);

  // ==================== TEXT COLORS ====================
  static const Color textPrimary = Color(0xFF1A1C1A);
  static const Color textDark = Color(0xFF1D1D1D);
  static const Color textSecondary = Color(0xFF4A5A4E);
  static const Color textMedium = Color(0xFF424242);
  static const Color textTertiary = Color(0xFF7A8A7E);
  static const Color textLight = Color(0xFF757575);
  static const Color textHint = Color(0xFFBDBDBD);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnDark = Color(0xFFF0F5F0);

  // ==================== STATUS & FEEDBACK ====================
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFF9A825);
  static const Color error = Color(0xFFD32F2F);
  static const Color info = Color(0xFF1565C0);

  // ==================== GLASS/TRANSPARENCY ====================
  /// For glassmorphic elements - soft white overlay
  static const Color glassWhite = Color(0x40FFFFFF);
  static const Color glassBorder = Color(0x30FFFFFF);
  static const Color glassOverlay = Color(0x0DFFFFFF);

  // ==================== SHIMMER ====================
  static const Color shimmerBase = Color(0xFFF8FCF7);
  static const Color shimmerHighlight = Color(0xFFE8F5E9);

  // ==================== GRADIENT COLOR LISTS ====================
  /// Hero gradient colors - top to bottom
  static const List<Color> heroGradientColors = [primaryGreen, primaryGreenMedium];

  /// Card gradient colors - subtle diagonal
  static const List<Color> cardGradientColors = [
    Color(0xFFFAFDFA),
    Color(0xFFF5FAF8),
  ];

  /// Loading shimmer gradient colors
  static const List<Color> shimmerGradientColors = [
    Color(0xFFF8FCF7),
    Color(0xFFE8F5E9),
    Color(0xFFF8FCF7),
  ];

  // ==================== SHADOW PRESETS ====================
  /// Subtle elevation shadow
  static const List<BoxShadow> shadowSubtle = [
    BoxShadow(
      color: Color(0x1F000000),
      blurRadius: 4,
      offset: Offset(0, 2),
    ),
  ];

  /// Medium elevation shadow
  static const List<BoxShadow> shadowMedium = [
    BoxShadow(
      color: Color(0x26000000),
      blurRadius: 8,
      offset: Offset(0, 4),
    ),
  ];

  /// Elevated shadow
  static const List<BoxShadow> shadowElevated = [
    BoxShadow(
      color: Color(0x33000000),
      blurRadius: 16,
      offset: Offset(0, 8),
    ),
  ];

  /// Green-tinted shadow for premium effect
  static const List<BoxShadow> shadowGreen = [
    BoxShadow(
      color: Color(0x261B5E20),
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];

  // ==================== GRADIENT BUILDERS ====================
  /// Hero gradient for top sections
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0D4A1E), Color(0xFF1B6B2E), Color(0xFF2E8B42)],
  );

  /// Card background gradient
  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFFFF), Color(0xFFF0F7EF)],
  );

  /// Splash screen gradient
  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0D3B16), Color(0xFF1B6B2E), Color(0xFF0D4A1E)],
  );

  /// Emergency/Critical gradient
  static const LinearGradient emergencyGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFD32F2F), Color(0xFFE53935)],
  );

  // ==================== HELPER METHODS ====================
  /// Get gradient based on severity level
  static LinearGradient severityGradient(String severity) {
    switch (severity.toLowerCase()) {
      case 'green':
        return const LinearGradient(
          colors: [Color(0xFF2E7D32), Color(0xFF43A047)],
        );
      case 'orange':
        return const LinearGradient(
          colors: [Color(0xFFEF6C00), Color(0xFFFB8C00)],
        );
      case 'red':
        return const LinearGradient(
          colors: [Color(0xFFD32F2F), Color(0xFFE53935)],
        );
      default:
        return const LinearGradient(
          colors: [Color(0xFF2E7D32), Color(0xFF43A047)],
        );
    }
  }

  /// Get color based on severity level
  static Color getSeverityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'green':
        return severityGreen;
      case 'orange':
        return severityOrange;
      case 'red':
        return severityRed;
      default:
        return severityGreen;
    }
  }

  /// Get background color based on severity level
  static Color getSeverityBgColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'green':
        return severityGreenBg;
      case 'orange':
        return severityOrangeBg;
      case 'red':
        return severityRedBg;
      default:
        return severityGreenBg;
    }
  }

  /// Get localized severity label
  static String getSeverityLabel(String severity, String language) {
    switch (severity.toLowerCase()) {
      case 'green':
        return language == 'mr' ? 'à¤¸à¥à¤µà¤¤à¤ƒ à¤¦à¥à¤°à¥à¤¸à¥à¤¤à¥€ à¤•à¤°à¤¾' : 'DIY Fix';
      case 'orange':
        return language == 'mr' ? 'à¤¸à¤¾à¤µà¤§à¤¾à¤¨' : 'Caution';
      case 'red':
        return language == 'mr' ? 'à¤®à¤¿à¤¸à¥à¤¤à¥à¤°à¥€à¤•à¤¡à¥‡ à¤œà¤¾' : 'Visit Mechanic';
      default:
        return language == 'mr' ? 'à¤¸à¥à¤µà¤¤à¤ƒ à¤¦à¥à¤°à¥à¤¸à¥à¤¤à¥€ à¤•à¤°à¤¾' : 'DIY Fix';
    }
  }

  /// Get icon based on severity level
  static IconData getSeverityIcon(String severity) {
    switch (severity.toLowerCase()) {
      case 'green':
        return Icons.build_rounded;
      case 'orange':
        return Icons.warning_amber_rounded;
      case 'red':
        return Icons.emergency_rounded;
      default:
        return Icons.build_rounded;
    }
  }
}

