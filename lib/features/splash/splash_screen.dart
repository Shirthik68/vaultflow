import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vaultflow/core/theme/app_theme.dart';
import 'package:vaultflow/shared/repositories/settings_repository.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulseAnimation;
  late Animation<double> _glowAnimation;
  late Animation<double> _textFadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );

    _pulseAnimation = Tween<double>(begin: 0.85, end: 1.05).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.elasticOut),
      ),
    );

    _glowAnimation = Tween<double>(begin: 0.2, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.2, 0.8, curve: Curves.easeInOut),
      ),
    );

    _textFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.6, 1.0, curve: Curves.easeIn),
      ),
    );

    _controller.forward();

    // Initialize state & decide routing after cinematic duration
    _initAppAndNavigate();
  }

  Future<void> _initAppAndNavigate() async {
    await Future.delayed(const Duration(milliseconds: 3200));
    if (!mounted) return;

    try {
      final repo = ref.read(settingsRepositoryProvider);
      
      // Increment session counter
      await repo.incrementAppOpen();
      
      final completed = await repo.isOnboardingCompleted();
      final settings = await repo.getSettings();

      if (completed) {
        // If settings specify security lock is enabled, go to secure passcode
        if (settings.biometricLock || settings.faceIdEnabled) {
          context.go('/auth');
        } else {
          context.go('/home');
        }
      } else {
        context.go('/onboarding');
      }
    } catch (e) {
      // Fallback
      context.go('/onboarding');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        alignment: Alignment.center,
        children: [
          // Background rich deep obsidian
          Container(color: AppTheme.background),

          // Dynamic Cinematic Ambient Light Glow
          AnimatedBuilder(
            animation: _glowAnimation,
            builder: (context, child) {
              return Positioned(
                top: size.height * 0.25,
                child: Container(
                  width: size.width * 0.9,
                  height: size.width * 0.9,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppTheme.accent.withOpacity(0.12 * _glowAnimation.value),
                        AppTheme.accentLight.withOpacity(0.04 * _glowAnimation.value),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          // Center Vault Logo with spring scales and glowing rings
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedBuilder(
                animation: _pulseAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _pulseAnimation.value,
                    child: Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: AppTheme.premiumGlow(
                          AppTheme.accent,
                          opacity: 0.3 * _glowAnimation.value,
                          radius: 35,
                        ),
                      ),
                      child: CustomPaint(
                        painter: _VaultLogoPainter(progress: _controller.value),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 48),

              // Glowing App Title
              AnimatedBuilder(
                animation: _textFadeAnimation,
                builder: (context, child) {
                  return Opacity(
                    opacity: _textFadeAnimation.value,
                    child: Transform.translate(
                      offset: Offset(0, 15 * (1 - _textFadeAnimation.value)),
                      child: Column(
                        children: [
                          Text(
                            'VAULTFLOW',
                            style: Theme.of(context).textTheme.displayMedium?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 8,
                                  color: AppTheme.textPrimary,
                                ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Track every rupee. Predict every move.',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppTheme.textSecondary,
                                  letterSpacing: 1.5,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),

          // Bottom visual credits
          Positioned(
            bottom: 40,
            child: AnimatedBuilder(
              animation: _textFadeAnimation,
              builder: (context, child) {
                return Opacity(
                  opacity: _textFadeAnimation.value * 0.6,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.security,
                        color: AppTheme.accentCyan,
                        size: 14,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'SECURE MOCK QUANTUM ENCRYPTED',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              fontSize: 10,
                              color: AppTheme.accentCyan,
                              letterSpacing: 2.0,
                            ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _VaultLogoPainter extends CustomPainter {
  final double progress;

  _VaultLogoPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double cx = w / 2;
    final double cy = h / 2;
    final double radius = w * 0.45;

    final Paint borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..shader = LinearGradient(
        colors: [
          AppTheme.accent,
          AppTheme.accentCyan.withOpacity(0.5),
          AppTheme.accentLight,
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawCircle(Offset(cx, cy), radius, borderPaint);

    final double innerRadius = radius * 0.7;
    final Paint nodePaint = Paint()
      ..color = AppTheme.textPrimary.withOpacity(0.8)
      ..style = PaintingStyle.fill;

    final Paint linePaint = Paint()
      ..color = AppTheme.accentLight.withOpacity(0.5)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final int nodeCount = 5;
    final double angleStep = (2 * math.pi) / nodeCount;

    final double rotationOffset = progress * 2 * math.pi * 0.2;
    final List<Offset> nodes = [];

    for (int i = 0; i < nodeCount; i++) {
      double angle = i * angleStep + rotationOffset;
      double nx = cx + innerRadius * math.cos(angle);
      double ny = cy + innerRadius * math.sin(angle);
      nodes.add(Offset(nx, ny));
    }

    for (int i = 0; i < nodeCount; i++) {
      canvas.drawLine(nodes[i], nodes[(i + 2) % nodeCount], linePaint);
      canvas.drawLine(nodes[i], Offset(cx, cy), linePaint);
    }

    final Paint coreOuterPaint = Paint()
      ..color = AppTheme.accentCyan
      ..style = PaintingStyle.fill
      ..shader = const RadialGradient(
        colors: [AppTheme.accentCyan, AppTheme.accent],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: 15));

    canvas.drawCircle(Offset(cx, cy), 15 * (0.5 + 0.5 * progress), coreOuterPaint);

    for (int i = 0; i < nodeCount; i++) {
      canvas.drawCircle(nodes[i], 6, nodePaint);
      canvas.drawCircle(
        nodes[i],
        10,
        Paint()
          ..color = AppTheme.accentCyan.withOpacity(0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _VaultLogoPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
