import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/spellora_logo.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onFinished;
  final Duration duration;

  const SplashScreen({
    super.key,
    required this.onFinished,
    this.duration = const Duration(milliseconds: 2400),
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _titleOpacity;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _dividerScale;
  late final Animation<double> _taglineOpacity;
  late final Animation<Offset> _taglineSlide;
  Timer? _timer;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    );

    _logoScale = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.55, curve: Curves.easeOutBack),
    );
    _logoOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
    );
    _titleOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.28, 0.68, curve: Curves.easeOut),
    );
    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.28, 0.68, curve: Curves.easeOutCubic),
    ));
    _dividerScale = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.50, 0.80, curve: Curves.easeOutCubic),
    );
    _taglineOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.60, 0.96, curve: Curves.easeOut),
    );
    _taglineSlide = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.60, 0.96, curve: Curves.easeOutCubic),
    ));

    _controller.forward();
    _timer = Timer(widget.duration, _finish);
  }

  void _finish() {
    if (_completed || !mounted) return;
    _completed = true;
    _timer?.cancel();
    widget.onFinished();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary =
        isDark ? SpelloraColors.primaryDark : SpelloraColors.primaryLight;
    final amber =
        isDark ? SpelloraColors.accentAmberDark : SpelloraColors.accentAmber;
    final textPrimary =
        isDark ? SpelloraColors.darkText : SpelloraColors.lightText;
    final textMuted =
        isDark ? SpelloraColors.darkTextMuted : SpelloraColors.lightTextMuted;

    final bgColors = isDark
        ? const [Color(0xFF0E1821), Color(0xFF13222A), Color(0xFF111720)]
        : const [Color(0xFFFDFBF6), Color(0xFFF4EFE5), Color(0xFFECF4F2)];

    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _finish,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: bgColors,
            ),
          ),
          child: Stack(
            children: [
              // Soft ambient glow orbs
              Positioned(
                top: -80,
                right: -60,
                child: _AmbientGlow(
                  size: 240,
                  color: primary.withValues(alpha: isDark ? 0.14 : 0.12),
                ),
              ),
              Positioned(
                bottom: -70,
                left: -50,
                child: _AmbientGlow(
                  size: 220,
                  color: amber.withValues(alpha: isDark ? 0.12 : 0.11),
                ),
              ),

              // Subtle floating background letter tiles
              _FloatingTile(
                letter: 'A',
                alignment: const Alignment(-0.78, -0.62),
                angle: -0.22,
                color: primary,
                isDark: isDark,
              ),
              _FloatingTile(
                letter: 'S',
                alignment: const Alignment(0.76, -0.48),
                angle: 0.18,
                color: amber,
                isDark: isDark,
              ),
              _FloatingTile(
                letter: 'E',
                alignment: const Alignment(-0.72, 0.56),
                angle: 0.16,
                color: amber,
                isDark: isDark,
              ),
              _FloatingTile(
                letter: 'Z',
                alignment: const Alignment(0.74, 0.48),
                angle: -0.18,
                color: primary,
                isDark: isDark,
              ),

              // Main centered branding block
              SafeArea(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FadeTransition(
                          opacity: _logoOpacity,
                          child: ScaleTransition(
                            scale: _logoScale,
                            child: const SpelloraLogo(size: 118),
                          ),
                        ),
                        const SizedBox(height: 26),
                        FadeTransition(
                          opacity: _titleOpacity,
                          child: SlideTransition(
                            position: _titleSlide,
                            child: Text(
                              'Spellora',
                              style: TextStyle(
                                fontSize: 42,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -1.1,
                                color: textPrimary,
                                height: 1.05,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        ScaleTransition(
                          scale: _dividerScale,
                          child: Container(
                            width: 72,
                            height: 3.5,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(99),
                              gradient: LinearGradient(
                                colors: [primary, amber],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        FadeTransition(
                          opacity: _taglineOpacity,
                          child: SlideTransition(
                            position: _taglineSlide,
                            child: Text(
                              'LEARN,PRACTICE,SPELL.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 2.4,
                                color: primary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Bottom progress bar & hint
              Positioned(
                left: 0,
                right: 0,
                bottom: 42,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedBuilder(
                      animation: _controller,
                      builder: (context, _) {
                        return Container(
                          width: 116,
                          height: 4,
                          alignment: Alignment.centerLeft,
                          decoration: BoxDecoration(
                            color: primary.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: FractionallySizedBox(
                            widthFactor:
                                _controller.value.clamp(0.08, 1.0),
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(99),
                                gradient: LinearGradient(
                                  colors: [primary, amber],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'English Spelling Trainer',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                        color: textMuted,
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

class _AmbientGlow extends StatelessWidget {
  final double size;
  final Color color;

  const _AmbientGlow({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}

class _FloatingTile extends StatelessWidget {
  final String letter;
  final Alignment alignment;
  final double angle;
  final Color color;
  final bool isDark;

  const _FloatingTile({
    required this.letter,
    required this.alignment,
    required this.angle,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: IgnorePointer(
        child: Transform.rotate(
          angle: angle * math.pi / 1.8,
          child: Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: isDark ? 0.11 : 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: color.withValues(alpha: isDark ? 0.22 : 0.16),
                width: 1.2,
              ),
            ),
            child: Text(
              letter,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: color.withValues(alpha: isDark ? 0.45 : 0.35),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
