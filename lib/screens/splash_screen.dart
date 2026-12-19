import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';

import '../l10n/l10n_extension.dart';
import 'dashboard_screen.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final AnimationController _pulseController;
  late final AnimationController _progressController;

  late final Animation<double> _logoFade;
  late final Animation<double> _logoScale;
  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _subtitleFade;
  late final Animation<Offset> _subtitleSlide;
  late final Animation<double> _dividerExpand;
  late final Animation<double> _footerFade;

  static const Color _bgDark = Color(0xFF071E4A);
  static const Color _bgMid = Color(0xFF0B2C6F);
  static const Color _bgLight = Color(0xFF1565C0);
  static const Color _gold = Color(0xFFF5B942);

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _navigateToHome();
  }

  void _initAnimations() {
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..forward();

    _logoFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
    );

    _logoScale = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOutBack),
      ),
    );

    _dividerExpand = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.35, 0.7, curve: Curves.easeOutCubic),
    );

    _titleFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.38, 0.72, curve: Curves.easeOut),
    );

    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.35),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.38, 0.78, curve: Curves.easeOutCubic),
      ),
    );

    _subtitleFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.55, 0.9, curve: Curves.easeOut),
    );

    _subtitleSlide = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.55, 0.95, curve: Curves.easeOutCubic),
      ),
    );

    _footerFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.65, 1.0, curve: Curves.easeIn),
    );

    _introController.forward();
  }

  void _navigateToHome() {
    Future.delayed(const Duration(milliseconds: 3200), () {
      if (!mounted) return;
      final Widget nextScreen = LoginScreen.isRemembered()
          ? const DashboardScreen()
          : const LoginScreen();
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 650),
          pageBuilder: (context, animation, secondaryAnimation) => nextScreen,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOutCubic,
            );
            return FadeTransition(
              opacity: curved,
              child: ScaleTransition(
                scale: Tween<double>(begin: 1.03, end: 1.0).animate(curved),
                child: child,
              ),
            );
          },
        ),
      );
    });
  }

  @override
  void dispose() {
    _introController.dispose();
    _pulseController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [_bgDark, _bgMid, _bgLight],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0.0, 0.55, 1.0],
            ),
          ),
          child: Stack(
            children: [
              // Subtle animated ambient background glow & particles
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, _) {
                    return CustomPaint(
                      painter: _SplashBackgroundPainter(
                        progress: _pulseController.value,
                      ),
                    );
                  },
                ),
              ),

              // Main centered content
              SafeArea(
                child: Column(
                  children: [
                    const Spacer(flex: 3),

                    // Animated Logo with pulsing rings & gentle float
                    AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, child) {
                        final floatOffset =
                            math.sin(_pulseController.value * 2 * math.pi) *
                                5.0;
                        return Transform.translate(
                          offset: Offset(0, floatOffset),
                          child: SizedBox(
                            width: 260,
                            height: 260,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                SizedBox(
                                  width: 260,
                                  height: 260,
                                  child: Lottie.asset(
                                    'assets/animations/splash_animation.json',
                                    fit: BoxFit.contain,
                                    repeat: true,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          _buildPulseRing(0.0),
                                          _buildPulseRing(0.5),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                                child!,
                              ],
                            ),
                          ),
                        );
                      },
                      child: FadeTransition(
                        opacity: _logoFade,
                        child: ScaleTransition(
                          scale: _logoScale,
                          child: Container(
                            width: 152,
                            height: 152,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(36),
                              boxShadow: [
                                BoxShadow(
                                  color: _gold.withOpacity(0.28),
                                  blurRadius: 32,
                                  spreadRadius: 2,
                                ),
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.35),
                                  blurRadius: 24,
                                  offset: const Offset(0, 12),
                                ),
                              ],
                              border: Border.all(
                                color: _gold.withOpacity(0.75),
                                width: 2,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(34),
                              child: Image.asset(
                                'assets/images/logo.png',
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return _buildFallbackLogo();
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Expanding Golden Divider
                    AnimatedBuilder(
                      animation: _dividerExpand,
                      builder: (context, _) {
                        return Container(
                          width: 68 * _dividerExpand.value,
                          height: 3,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2),
                            gradient: const LinearGradient(
                              colors: [
                                Colors.transparent,
                                _gold,
                                Colors.transparent,
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 22),

                    // App Name
                    FadeTransition(
                      opacity: _titleFade,
                      child: SlideTransition(
                        position: _titleSlide,
                        child: Text(
                          context.l10n.appTitle,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 0.5,
                            shadows: [
                              Shadow(
                                color: Colors.black26,
                                blurRadius: 12,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Subtitle
                    FadeTransition(
                      opacity: _subtitleFade,
                      child: SlideTransition(
                        position: _subtitleSlide,
                        child: Text(
                          context.l10n.appSubtitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Colors.white.withOpacity(0.85),
                          ),
                        ),
                      ),
                    ),

                    const Spacer(flex: 3),

                    // Bottom Animated Progress Bar & Tagline
                    FadeTransition(
                      opacity: _footerFade,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 56),
                        child: Column(
                          children: [
                            AnimatedBuilder(
                              animation: _progressController,
                              builder: (context, _) {
                                return ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    height: 4,
                                    width: double.infinity,
                                    color: Colors.white.withOpacity(0.18),
                                    alignment: Alignment.centerRight,
                                    child: FractionallySizedBox(
                                      widthFactor: _progressController.value
                                          .clamp(0.0, 1.0),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          gradient: const LinearGradient(
                                            colors: [_gold, Colors.white],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 14),
                            Text(
                              context.l10n.churchTagline,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white.withOpacity(0.65),
                                letterSpacing: 0.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 36),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPulseRing(double delay) {
    final value = (_pulseController.value + delay) % 1.0;
    final scale = 0.72 + (value * 0.55);
    final opacity = (1.0 - value).clamp(0.0, 1.0) * 0.35;

    return Transform.scale(
      scale: scale,
      child: Container(
        width: 175,
        height: 175,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(44),
          border: Border.all(
            color: _gold.withOpacity(opacity),
            width: 2,
          ),
        ),
      ),
    );
  }

  Widget _buildFallbackLogo() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_bgLight, _bgDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Center(
        child: Icon(
          Icons.church_rounded,
          size: 76,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _SplashBackgroundPainter extends CustomPainter {
  _SplashBackgroundPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final angle = progress * 2 * math.pi;

    // Top-right soft radial glow
    final topGlowCenter = Offset(
      size.width * 0.85 + math.cos(angle) * 18,
      size.height * 0.14 + math.sin(angle) * 14,
    );
    final topGlowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFF5B942).withOpacity(0.14),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: topGlowCenter, radius: 190));
    canvas.drawCircle(topGlowCenter, 190, topGlowPaint);

    // Bottom-left soft radial glow
    final bottomGlowCenter = Offset(
      size.width * 0.15 + math.sin(angle) * 20,
      size.height * 0.86 + math.cos(angle) * 16,
    );
    final bottomGlowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF42A5F5).withOpacity(0.18),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: bottomGlowCenter, radius: 220));
    canvas.drawCircle(bottomGlowCenter, 220, bottomGlowPaint);

    // Subtle floating golden sparkles
    final dotPaint = Paint()..style = PaintingStyle.fill;
    final points = <Offset>[
      Offset(size.width * 0.18, size.height * 0.25),
      Offset(size.width * 0.82, size.height * 0.34),
      Offset(size.width * 0.12, size.height * 0.62),
      Offset(size.width * 0.86, size.height * 0.72),
      Offset(size.width * 0.28, size.height * 0.16),
      Offset(size.width * 0.74, size.height * 0.80),
    ];

    for (var i = 0; i < points.length; i++) {
      final phase = angle + i * 1.1;
      final offset = Offset(
        points[i].dx + math.cos(phase) * 8,
        points[i].dy + math.sin(phase) * 12,
      );
      final twinkle = (math.sin(phase * 1.5) + 1) / 2;
      dotPaint.color = const Color(0xFFF5B942).withOpacity(0.12 + twinkle * 0.28);
      canvas.drawCircle(offset, 2.0 + twinkle * 2.0, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SplashBackgroundPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
