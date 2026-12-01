import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hisabio/core/constants/app_colors.dart';
import 'package:hisabio/screens/home_screen.dart';

class SplashEntryTransition extends StatefulWidget {
  final Widget child;

  const SplashEntryTransition({
    super.key,
    required this.child,
  });

  @override
  State<SplashEntryTransition> createState() =>
      _SplashEntryTransitionState();
}

class _SplashEntryTransitionState
    extends State<SplashEntryTransition>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  late final Animation<double> _loginFade;
  late final Animation<double> _loginScale;
  late final Animation<Offset> _loginSlide;

  bool get isHomeScreen => widget.child is HomeScreen;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    );

    // LOGIN ENTRANCE ANIMATION.
    _loginFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(
        0.0,
        0.40,
        curve: Curves.easeOutCubic,
      ),
    );

    _loginScale = Tween<double>(
      begin: 0.97,
      end: 1.0,
    ).animate(_loginFade);

    _loginSlide = Tween<Offset>(
      begin: const Offset(0, 0.035),
      end: Offset.zero,
    ).animate(_loginFade);

    _controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    // EXPIRED / MISSING TOKEN:
    // SPLASH -> LOGIN

    if (!isHomeScreen) {
      return FadeTransition(
        opacity: _loginFade,
        child: SlideTransition(
          position: _loginSlide,
          child: ScaleTransition(
            scale: _loginScale,
            child: widget.child,
          ),
        ),
      );
    }

    // VALID TOKEN:
    // SPLASH -> HOME WITH PURPLE WAVE

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final progress = Curves.easeInOutCubic.transform(
          _controller.value,
        );

        return Stack(
          fit: StackFit.expand,
          children: [
            // White splash background.
            const ColoredBox(
              color: Colors.white,
            ),

            // Home screen revealed by the wave.
            ClipPath(
              clipper: _SplashWaveClipper(
                progress: progress,
              ),
              child: child,
            ),

            // Purple glowing wave and ring.
            IgnorePointer(
              child: CustomPaint(
                painter: _SplashWavePainter(
                  progress: progress,
                  color: AppColors.primaryPurple,
                ),
                size: Size.infinite,
              ),
            ),
          ],
        );
      },
      child: widget.child,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

// SPLASH TO HOME WAVE CLIPPER

class _SplashWaveClipper extends CustomClipper<Path> {
  final double progress;

  const _SplashWaveClipper({
    required this.progress,
  });

  double _waveY(double x, Size size) {
    final amplitude = 38 * math.sin(math.pi * progress);

    final wave = math.sin(
      (x / size.width * math.pi * 2) +
          (progress * math.pi * 2),
    );

    return (
        size.height * progress + amplitude * wave
    ).clamp(0.0, size.height);
  }

  @override
  Path getClip(Size size) {
    final path = Path();

    path.moveTo(0, 0);
    path.lineTo(size.width, 0);

    for (int i = 60; i >= 0; i--) {
      final x = size.width * i / 60;

      path.lineTo(
        x,
        _waveY(x, size),
      );
    }

    path.close();

    return path;
  }

  @override
  bool shouldReclip(
      covariant _SplashWaveClipper oldClipper,
      ) {
    return oldClipper.progress != progress;
  }
}

// PURPLE WAVE + GLOWING RING PAINTER

class _SplashWavePainter extends CustomPainter {
  final double progress;
  final Color color;

  const _SplashWavePainter({
    required this.progress,
    required this.color,
  });

  double _waveY(double x, Size size) {
    final amplitude = 38 * math.sin(math.pi * progress);

    final wave = math.sin(
      (x / size.width * math.pi * 2) +
          (progress * math.pi * 2),
    );

    return (
        size.height * progress + amplitude * wave
    ).clamp(0.0, size.height);
  }

  @override
  void paint(Canvas canvas, Size size) {
    // GLOWING RING

    final ringProgress = (progress / 0.38).clamp(0.0, 1.0);

    final ringOpacity = (1.0 - progress / 0.48).clamp(0.0, 1.0);

    if (ringOpacity > 0) {
      final center = Offset(
        size.width / 2,
        size.height / 2,
      );

      final radius = math.min(
        size.width * 0.20,
        size.height * 0.13,
      );

      final ringRect = Rect.fromCircle(
        center: center,
        radius: radius,
      );

      // Faint circular track.
      final trackPaint = Paint()
        ..color = color.withValues(
          alpha: 0.10 * ringOpacity,
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5;

      canvas.drawCircle(
        center,
        radius,
        trackPaint,
      );

      // Moving purple arc.
      final ringPaint = Paint()
        ..color = color.withValues(alpha: ringOpacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          3,
        );

      final sweep = 2 * math.pi * ringProgress;

      canvas.drawArc(
        ringRect,
        -math.pi / 2,
        sweep,
        false,
        ringPaint,
      );

      // Glowing moving endpoint.
      final angle = -math.pi / 2 + sweep;

      final dot = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );

      final glowPaint = Paint()
        ..color = color.withValues(
          alpha: 0.35 * ringOpacity,
        )
        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          12,
        );

      canvas.drawCircle(
        dot,
        11,
        glowPaint,
      );

      canvas.drawCircle(
        dot,
        4,
        Paint()
          ..color = color.withValues(alpha: ringOpacity),
      );
    }

    // PURPLE WAVE EDGE

    if (progress <= 0 || progress >= 1) return;

    final path = Path();

    for (int i = 0; i <= 80; i++) {
      final x = size.width * i / 80;
      final y = _waveY(x, size);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final rect = Rect.fromLTWH(
      0,
      size.height * progress - 45,
      size.width,
      90,
    );

    // Outer purple glow.
    final glowPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          color.withValues(alpha: 0.0),
          color.withValues(alpha: 0.65),
          Colors.deepPurpleAccent.withValues(alpha: 0.9),
          color.withValues(alpha: 0.0),
        ],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 13
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(
        BlurStyle.normal,
        12,
      );

    canvas.drawPath(
      path,
      glowPaint,
    );

    // Sharp purple wave edge.
    final edgePaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Colors.deepPurpleAccent,
          Color(0xFF7036D9),
          Color(0xFFB58AFF),
        ],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(
      path,
      edgePaint,
    );
  }

  @override
  bool shouldRepaint(
      covariant _SplashWavePainter oldDelegate,
      ) {
    return oldDelegate.progress != progress;
  }
}