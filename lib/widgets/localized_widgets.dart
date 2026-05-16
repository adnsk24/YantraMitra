import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../utils/app_animations.dart';

/// High-level localization helper widget that wraps content
/// and automatically animates language changes with smooth transitions
class LocalizedContent extends StatefulWidget {
  final Widget Function(BuildContext context, String language) builder;
  final Duration transitionDuration;
  final bool enableAnimation;

  const LocalizedContent({
    super.key,
    required this.builder,
    this.transitionDuration = const Duration(milliseconds: 300),
    this.enableAnimation = true,
  });

  @override
  State<LocalizedContent> createState() => _LocalizedContentState();
}

class _LocalizedContentState extends State<LocalizedContent> {
  late String _lastLanguage;

  @override
  void initState() {
    super.initState();
    _lastLanguage = context.read<LanguageProvider>().currentLanguage;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, langProvider, _) {
        final contentKey = ValueKey(langProvider.currentLanguage);
        final languageChanged =
            _lastLanguage != langProvider.currentLanguage;

        if (languageChanged) {
          _lastLanguage = langProvider.currentLanguage;
        }

        final content = widget.builder(context, langProvider.currentLanguage);

        if (!widget.enableAnimation || !languageChanged) {
          return content;
        }

        return LanguageFadeTransition(
          contentKey: contentKey,
          duration: widget.transitionDuration,
          child: content,
        );
      },
    );
  }
}

/// Utility class for accessing localized strings with BuildContext
extension LocalizationExt on BuildContext {
  /// Get current language
  String get language => read<LanguageProvider>().currentLanguage;

  /// Check if current language is Marathi
  bool get isMarathi => read<LanguageProvider>().isMarathi();

  /// Get localized string based on language key
  String l(String enText, String mrText) {
    return isMarathi ? mrText : enText;
  }

  /// Get conditional text based on language
  String lc(String text) {
    // For simple cases where Marathi and English are the same
    return text;
  }

  /// Change language with animation
  Future<void> changeLanguageTo(String language) async {
    await read<LanguageProvider>().setLanguage(language);
  }
}

/// Animated language-aware text widget
class LocalizedText extends StatelessWidget {
  final String enText;
  final String mrText;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final Duration animationDuration;

  const LocalizedText(
    this.enText,
    this.mrText, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.animationDuration = const Duration(milliseconds: 300),
  });

  @override
  Widget build(BuildContext context) {
    return LocalizedContent(
      transitionDuration: animationDuration,
      builder: (ctx, language) {
        final text = language == 'mr' ? mrText : enText;
        return Text(
          text,
          style: style,
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: overflow,
        );
      },
    );
  }
}

/// Animated language-aware rich text widget
class LocalizedRichText extends StatelessWidget {
  final List<InlineSpan> Function(String language) childrenBuilder;
  final TextStyle? style;
  final TextAlign textAlign;
  final Duration animationDuration;

  const LocalizedRichText({
    super.key,
    required this.childrenBuilder,
    this.style,
    this.textAlign = TextAlign.start,
    this.animationDuration = const Duration(milliseconds: 300),
  });

  @override
  Widget build(BuildContext context) {
    return LocalizedContent(
      transitionDuration: animationDuration,
      builder: (ctx, language) {
        return RichText(
          textAlign: textAlign,
          text: TextSpan(
            style: style,
            children: childrenBuilder(language),
          ),
        );
      },
    );
  }
}

/// Conditional widget that changes based on language
class LanguageBuilder extends StatelessWidget {
  final Widget Function(BuildContext) englishBuilder;
  final Widget Function(BuildContext) marathiBuilder;
  final Duration transitionDuration;

  const LanguageBuilder({
    super.key,
    required this.englishBuilder,
    required this.marathiBuilder,
    this.transitionDuration = const Duration(milliseconds: 300),
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, langProvider, _) {
        final contentKey = ValueKey(langProvider.currentLanguage);
        final widget = langProvider.isMarathi()
            ? marathiBuilder(context)
            : englishBuilder(context);

        return LanguageFadeTransition(
          contentKey: contentKey,
          duration: transitionDuration,
          child: widget,
        );
      },
    );
  }
}

/// Localizable button with smooth transitions
class LocalizedButton extends StatelessWidget {
  final String enLabel;
  final String mrLabel;
  final VoidCallback onPressed;
  final ButtonStyle? style;
  final bool isFilledButton;

  const LocalizedButton({
    super.key,
    required this.enLabel,
    required this.mrLabel,
    required this.onPressed,
    this.style,
    this.isFilledButton = true,
  });

  @override
  Widget build(BuildContext context) {
    return LocalizedContent(
      builder: (ctx, language) {
        final label = language == 'mr' ? mrLabel : enLabel;

        if (isFilledButton) {
          return FilledButton(
            onPressed: onPressed,
            style: style,
            child: Text(label),
          );
        } else {
          return OutlinedButton(
            onPressed: onPressed,
            style: style,
            child: Text(label),
          );
        }
      },
    );
  }
}

/// Localizable dialog
class LocalizedDialog extends StatelessWidget {
  final String enTitle;
  final String mrTitle;
  final String enContent;
  final String mrContent;
  final String enYesLabel;
  final String mrYesLabel;
  final String? enNoLabel;
  final String? mrNoLabel;
  final VoidCallback? onYes;
  final VoidCallback? onNo;

  const LocalizedDialog({
    super.key,
    required this.enTitle,
    required this.mrTitle,
    required this.enContent,
    required this.mrContent,
    required this.enYesLabel,
    required this.mrYesLabel,
    this.enNoLabel,
    this.mrNoLabel,
    this.onYes,
    this.onNo,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, langProvider, _) {
        final isMr = langProvider.isMarathi();
        final title = isMr ? mrTitle : enTitle;
        final content = isMr ? mrContent : enContent;
        final yesLabel = isMr ? mrYesLabel : enYesLabel;
        final noLabel = isMr ? (mrNoLabel ?? 'रद्द करा') : (enNoLabel ?? 'Cancel');

        return AlertDialog(
          title: Text(title),
          content: Text(content),
          actions: [
            if (enNoLabel != null || mrNoLabel != null)
              TextButton(
                onPressed: onNo ?? () => Navigator.pop(context),
                child: Text(noLabel),
              ),
            TextButton(
              onPressed: onYes ?? () => Navigator.pop(context),
              child: Text(yesLabel),
            ),
          ],
        );
      },
    );
  }
}
