import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/speech_service.dart';
import '../utils/app_colors.dart';

/// Floating animated microphone button with pulsing glow rings.
class AnimatedMicButton extends StatefulWidget {
  final VoidCallback onTap;
  final bool isListening;
  final double size;

  const AnimatedMicButton({
    super.key,
    required this.onTap,
    this.isListening = false,
    this.size = 60,
  });

  @override
  State<AnimatedMicButton> createState() => _AnimatedMicButtonState();
}

class _AnimatedMicButtonState extends State<AnimatedMicButton>
    with TickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  late final AnimationController _glowCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _glowCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: SizedBox(
        width: widget.size + 30,
        height: widget.size + 30,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Outer pulse rings (only when listening)
            if (widget.isListening) ...[
              AnimatedBuilder(
                animation: _glowCtrl,
                builder: (_, __) {
                  return CustomPaint(
                    size: Size(widget.size + 30, widget.size + 30),
                    painter: _PulseRingPainter(
                      progress: _glowCtrl.value,
                      color: AppColors.primary,
                    ),
                  );
                },
              ),
            ],
            // Main button
            AnimatedBuilder(
              animation: _pulseCtrl,
              builder: (_, child) {
                final scale = widget.isListening
                    ? 1.0 + _pulseCtrl.value * 0.06
                    : 1.0;
                return Transform.scale(scale: scale, child: child);
              },
              child: Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: widget.isListening
                      ? const LinearGradient(
                          colors: [Color(0xFFD32F2F), Color(0xFFE53935)],
                        )
                      : AppColors.heroGradient,
                  boxShadow: [
                    BoxShadow(
                      color: (widget.isListening
                              ? AppColors.severityRed
                              : AppColors.primary)
                          .withValues(alpha: 0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Icon(
                  widget.isListening ? Icons.stop_rounded : Icons.mic_rounded,
                  color: Colors.white,
                  size: widget.size * 0.45,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PulseRingPainter extends CustomPainter {
  final double progress;
  final Color color;

  _PulseRingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    for (var i = 0; i < 3; i++) {
      final ringProgress = (progress + i * 0.33) % 1.0;
      final radius = size.width * 0.3 + ringProgress * size.width * 0.25;
      final opacity = (1 - ringProgress).clamp(0.0, 0.3);
      final paint = Paint()
        ..color = color.withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _PulseRingPainter old) =>
      old.progress != progress;
}

/// Voice input bottom sheet with live transcription.
class VoiceInputSheet extends StatefulWidget {
  final String language;

  const VoiceInputSheet({
    super.key,
    required this.language,
  });

  /// Show as a modal bottom sheet - returns transcribed text or null if cancelled.
  static Future<String?> show(
    BuildContext context, {
    required String language,
  }) async {
    final result = await showModalBottomSheet<String?>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => VoiceInputSheet(
        language: language,
      ),
    );
    return result;
  }

  @override
  State<VoiceInputSheet> createState() => _VoiceInputSheetState();
}

class _VoiceInputSheetState extends State<VoiceInputSheet>
    with TickerProviderStateMixin {
  final SpeechService _speech = SpeechService();
  String _transcribedText = '';
  bool _isListening = false;
  bool _hasError = false;
  late final AnimationController _waveCtrl;

  @override
  void initState() {
    super.initState();
    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _startListening();
  }

  @override
  void dispose() {
    _waveCtrl.dispose();
    _speech.stopListening();
    super.dispose();
  }

  Future<void> _startListening() async {
    // 1. Request microphone permission first
    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      if (mounted) setState(() => _hasError = true);
      return;
    }

    // 2. Initialise speech engine
    final available = await _speech.initialize();
    if (!available) {
      if (mounted) setState(() => _hasError = true);
      return;
    }

    setState(() {
      _isListening = true;
      _hasError = false;
    });

    await _speech.startListening(
      language: widget.language,
      onResult: (text, isFinal) {
        if (!mounted) return;
        setState(() => _transcribedText = text);
        if (isFinal && text.trim().isNotEmpty) {
          Navigator.of(context).pop(text.trim());
        }
      },
      onDone: () {
        if (!mounted) return;
        if (_transcribedText.trim().isNotEmpty) {
          Navigator.of(context).pop(_transcribedText.trim());
        } else {
          setState(() => _isListening = false);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMr = widget.language == 'mr';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 20,
            spreadRadius: 1,
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(28, 16, 28, 44),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle with enhanced style
          Center(
            child: Container(
              width: 48,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(3),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.divider.withOpacity(0.3),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          // Title with premium typography
          Text(
            _isListening
                ? (isMr ? '🎤 ऐकत आहे...' : '🎤 Listening...')
                : (isMr ? '🎙️ बोला' : '🎙️ Speak now'),
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            isMr
                ? 'आपली समस्या स्पष्टपणे वर्णन करा'
                : 'Clearly describe your machinery issue',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.textTertiary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 32),
          // Animated mic
          AnimatedMicButton(
            isListening: _isListening,
            onTap: () {
              if (_isListening) {
                _speech.stopListening();
                setState(() => _isListening = false);
                if (_transcribedText.trim().isNotEmpty) {
                  Navigator.of(context).pop(_transcribedText.trim());
                }
              } else {
                _startListening();
              }
            },
          ),
          const SizedBox(height: 24),
          // Waveform visualization
          if (_isListening)
            AnimatedBuilder(
              animation: _waveCtrl,
              builder: (_, __) {
                return CustomPaint(
                  size: const Size(200, 40),
                  painter: _WaveformPainter(
                    progress: _waveCtrl.value,
                    color: AppColors.primary,
                  ),
                );
              },
            ),
          const SizedBox(height: 20),
          // Transcription with enhanced styling
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 70),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.borderLight, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Text(
              _transcribedText.isEmpty
                  ? (isMr ? 'तुमचे बोलणे येथे दिसेल...' : 'Your speech will appear here...')
                  : _transcribedText,
              style: GoogleFonts.inter(
                fontSize: 16,
                color: _transcribedText.isEmpty
                    ? AppColors.textTertiary
                    : AppColors.textPrimary,
                fontWeight: _transcribedText.isEmpty
                    ? FontWeight.w400
                    : FontWeight.w500,
                height: 1.5,
              ),
            ),
          ),
          if (_hasError) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.severityRedBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: AppColors.severityRed, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isMr
                          ? 'व्हॉइस इनपुट उपलब्ध नाही. कृपया परवानगी तपासा.'
                          : 'Voice input unavailable. Please check permissions.',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: AppColors.severityRed,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          // Language indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              isMr ? '🇮🇳 मराठी' : '🇮🇳 English',
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WaveformPainter extends CustomPainter {
  final double progress;
  final Color color;

  _WaveformPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3;

    final rng = Random(77);
    const barCount = 24;
    final barWidth = size.width / (barCount * 2);

    for (var i = 0; i < barCount; i++) {
      final x = i * (size.width / barCount) + barWidth;
      final phase = progress * pi * 4 + i * 0.5;
      final amplitude = rng.nextDouble() * 0.6 + 0.4;
      final height = (sin(phase) * amplitude + 1) * size.height * 0.35 + 4;
      final y = (size.height - height) / 2;

      paint.color = color.withValues(alpha: 0.3 + amplitude * 0.5);
      canvas.drawLine(Offset(x, y), Offset(x, y + height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _WaveformPainter old) =>
      old.progress != progress;
}
