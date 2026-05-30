import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vaultflow/core/theme/app_theme.dart';
import 'package:vaultflow/core/widgets/glass_card.dart';
import 'package:vaultflow/shared/providers/settings_provider.dart';
import 'package:vaultflow/core/services/permission_service.dart';
import 'package:flutter/services.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  final TextEditingController _nameController = TextEditingController(text: 'Shirthik');
  int _currentPage = 0;

  final List<OnboardingData> _screens = [
    OnboardingData(
      title: 'Welcome to VaultFlow',
      subtitle: 'Your premium, real-time financial command cockpit. Take control of cash flows, declare emergency shields, and outsmart budgets.',
      illustrationType: IllustrationType.welcome,
    ),
    OnboardingData(
      title: 'Explain Smart Tracking',
      subtitle: 'VaultFlow intercepts bank SMS & digital wallet alerts locally in real-time. Zero manual logging required.',
      illustrationType: IllustrationType.expense,
    ),
    OnboardingData(
      title: 'Explain OCR Scanning',
      subtitle: 'Snap a picture of paper receipts or invoices. Our local on-device vision models parse prices and categories instantly.',
      illustrationType: IllustrationType.ocr,
    ),
    OnboardingData(
      title: 'Explain Privacy Shield',
      subtitle: 'Your financial secrets are secure. All SMS reading, OCR scanning, and AI analytics run 100% on-device. No cloud uploads.',
      illustrationType: IllustrationType.privacy,
    ),
    OnboardingData(
      title: 'Ask Your Name',
      subtitle: 'What should we call you? Your name will be used to customize greetings, cockpit alerts, and monthly intelligence reports.',
      illustrationType: IllustrationType.profile,
    ),
    OnboardingData(
      title: 'Request SMS Permission',
      subtitle: 'VaultFlow reads banking SMS feeds locally to automatically compile transaction records. Enable SMS permissions below.',
      illustrationType: IllustrationType.sms,
    ),
    OnboardingData(
      title: 'Request Notification Access',
      subtitle: 'Capture transactions from digital apps like Google Pay, Paytm, or PhonePe instantly. Enable push alerts.',
      illustrationType: IllustrationType.notification,
    ),
    OnboardingData(
      title: 'Request Camera Access',
      subtitle: 'Scan receipt photos using local vision models. Enable camera access to unlock high-fidelity OCR scanning.',
      illustrationType: IllustrationType.camera,
    ),
    OnboardingData(
      title: 'Complete Setup',
      subtitle: 'Your command cockpit is fully configured. VaultFlow\'s 10-rule intelligence engine is primed and active.',
      illustrationType: IllustrationType.complete,
    ),
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _handleGetStarted() async {
    final nameInput = _nameController.text.trim();
    final finalName = nameInput.isNotEmpty ? nameInput : 'Shirthik';
    
    // Save to settings
    final notifier = ref.read(settingsNotifierProvider.notifier);
    await notifier.setUserName(finalName);
    await notifier.completeOnboarding();
    
    if (mounted) {
      context.go('/home');
    }
  }

  Future<void> _triggerPermission(IllustrationType type) async {
    HapticFeedback.mediumImpact();
    final notifier = ref.read(permissionProvider.notifier);
    bool granted = false;

    if (type == IllustrationType.sms) {
      granted = await notifier.requestSmsPermission();
    } else if (type == IllustrationType.notification) {
      granted = await notifier.requestNotificationPermission();
    } else if (type == IllustrationType.camera) {
      granted = await notifier.requestCameraPermission();
    }

    if (granted && mounted) {
      HapticFeedback.lightImpact();
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted && _currentPage < _screens.length - 1) {
          _pageController.nextPage(
            duration: const Duration(milliseconds: 600),
            curve: Curves.fastOutSlowIn,
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final permissionState = ref.watch(permissionProvider);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // Background Glow Decoration
          Positioned(
            top: -size.height * 0.15,
            right: -size.width * 0.2,
            child: Container(
              width: size.width * 0.9,
              height: size.width * 0.9,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.accent.withOpacity(0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -size.height * 0.15,
            left: -size.width * 0.2,
            child: Container(
              width: size.width * 0.9,
              height: size.width * 0.9,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.accentCyan.withOpacity(0.06),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Main Page View Carousel
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemCount: _screens.length,
            itemBuilder: (context, index) {
              final screen = _screens[index];
              final isProfileStep = screen.illustrationType == IllustrationType.profile;
              final isSmsStep = screen.illustrationType == IllustrationType.sms;
              final isNotifStep = screen.illustrationType == IllustrationType.notification;
              final isCameraStep = screen.illustrationType == IllustrationType.camera;

              bool isAuthorized = false;
              if (isSmsStep) isAuthorized = permissionState.hasSmsPermission;
              if (isNotifStep) isAuthorized = permissionState.hasNotificationPermission;
              if (isCameraStep) isAuthorized = permissionState.hasCameraPermission;

              return SingleChildScrollView(
                child: Container(
                  height: size.height,
                  padding: const EdgeInsets.symmetric(horizontal: 28.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 60),
                      // Custom Painter Illustration inside a premium GlassCard
                      GlassCard(
                        glowColor: isAuthorized
                            ? AppTheme.income
                            : (index == 0 || index == 4 || index == 8
                                ? AppTheme.accent
                                : (index == 1 || index == 5 ? AppTheme.accentCyan : AppTheme.savings)),
                        height: size.height * 0.35,
                        width: double.infinity,
                        child: Center(
                          child: CustomPaint(
                            size: Size(size.width * 0.6, size.height * 0.24),
                            painter: _OnboardingIllustrationPainter(
                              type: screen.illustrationType,
                              progress: 1.0,
                              isGranted: isAuthorized,
                            ),
                          ),
                        ),
                      ).animate().scale(
                            duration: 600.ms,
                            curve: Curves.fastOutSlowIn,
                          ),
                      const SizedBox(height: 36),

                      // Staggered Title & Description
                      Text(
                        screen.title,
                        style: Theme.of(context).textTheme.displayMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                              fontSize: 26,
                            ),
                        textAlign: TextAlign.center,
                      ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
                      const SizedBox(height: 12),
                      
                      Text(
                        screen.subtitle,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 14,
                              color: AppTheme.textSecondary,
                              height: 1.5,
                            ),
                        textAlign: TextAlign.center,
                      ).animate().fadeIn(delay: 150.ms, duration: 400.ms).slideY(begin: 0.1, end: 0),
                      
                      // Profile Input Form elements
                      if (isProfileStep) ...[
                        const SizedBox(height: 24),
                        Container(
                          decoration: BoxDecoration(
                            color: AppTheme.cardBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppTheme.border),
                            boxShadow: AppTheme.sleekShadows,
                          ),
                          child: TextField(
                            controller: _nameController,
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Enter your name...',
                              hintStyle: TextStyle(color: AppTheme.textSecondary.withOpacity(0.5)),
                              prefixIcon: const Icon(Icons.person_outline, color: AppTheme.accentCyan),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                            ),
                            keyboardType: TextInputType.name,
                            textInputAction: TextInputAction.done,
                          ),
                        ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2, end: 0),
                      ],

                      // Permission Trigger Buttons
                      if (isSmsStep || isNotifStep || isCameraStep) ...[
                        const SizedBox(height: 24),
                        GestureDetector(
                          onTap: isAuthorized ? null : () => _triggerPermission(screen.illustrationType),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(100),
                              gradient: isAuthorized ? null : AppTheme.accentGradient,
                              color: isAuthorized ? AppTheme.income.withOpacity(0.12) : null,
                              border: Border.all(
                                color: isAuthorized ? AppTheme.income.withOpacity(0.4) : AppTheme.accent.withOpacity(0.4),
                              ),
                              boxShadow: isAuthorized ? null : AppTheme.premiumGlow(AppTheme.accent, opacity: 0.2),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isAuthorized ? Icons.check_circle_outline : Icons.lock_open_rounded,
                                  color: isAuthorized ? AppTheme.income : AppTheme.textPrimary,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  isAuthorized ? 'ACCESS GRANTED' : 'GRANT AUTHORIZATION',
                                  style: TextStyle(
                                    color: isAuthorized ? AppTheme.income : AppTheme.textPrimary,
                                    fontSize: 12,
                                    letterSpacing: 0.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2, end: 0),
                      ],
                      const SizedBox(height: 100), // Reserve space for bottom actions
                    ],
                  ),
                ),
              );
            },
          ),

          // Top Header Action Bar (Skip button)
          Positioned(
            top: 50,
            left: 28,
            right: 28,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppTheme.accentGradient,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'VAULTFLOW',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            letterSpacing: 2.0,
                            color: AppTheme.textPrimary,
                          ),
                    ),
                  ],
                ),
                if (_currentPage < _screens.length - 1 && _currentPage < 5)
                  TextButton(
                    onPressed: () {
                      _pageController.animateToPage(
                        8,
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.fastOutSlowIn,
                      );
                    },
                    child: Text(
                      'Skip',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: AppTheme.textSecondary,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
              ],
            ),
          ),

          // Bottom Action Bar (Indicators & CTA Button)
          Positioned(
            bottom: 40,
            left: 28,
            right: 28,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Animated Dots Indicator
                Row(
                  children: List.generate(
                    _screens.length,
                    (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.only(right: 6),
                      height: 6,
                      width: _currentPage == index ? 18 : 6,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(3),
                        gradient: _currentPage == index
                            ? AppTheme.accentGradient
                            : null,
                        color: _currentPage == index
                            ? null
                            : AppTheme.border,
                      ),
                    ),
                  ),
                ),

                // Premium Floating CTA Button
                GestureDetector(
                  onTap: () {
                    if (_currentPage < _screens.length - 1) {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.fastOutSlowIn,
                      );
                    } else {
                      _handleGetStarted();
                    }
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    padding: EdgeInsets.symmetric(
                      horizontal: _currentPage == _screens.length - 1 ? 24 : 16,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(100),
                      gradient: AppTheme.accentGradient,
                      boxShadow: AppTheme.premiumGlow(AppTheme.accent, opacity: 0.3),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _currentPage == _screens.length - 1
                              ? 'Enter Vault'
                              : 'Next',
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                color: AppTheme.textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.arrow_forward,
                          color: AppTheme.textPrimary,
                          size: 15,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum IllustrationType { welcome, expense, ocr, privacy, profile, sms, notification, camera, complete }

class OnboardingData {
  final String title;
  final String subtitle;
  final IllustrationType illustrationType;

  OnboardingData({
    required this.title,
    required this.subtitle,
    required this.illustrationType,
  });
}

// Stunning dynamic illustration vectors drawn dynamically via Custom Painter
class _OnboardingIllustrationPainter extends CustomPainter {
  final IllustrationType type;
  final double progress;
  final bool isGranted;

  _OnboardingIllustrationPainter({
    required this.type,
    required this.progress,
    this.isGranted = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double cx = w / 2;
    final double cy = h / 2;

    final Paint accentPaint = Paint()
      ..color = isGranted ? AppTheme.income : AppTheme.accent
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final Paint secondaryPaint = Paint()
      ..color = isGranted ? AppTheme.income : AppTheme.accentCyan
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    switch (type) {
      case IllustrationType.welcome:
        // Futuristic glowing welcome gate with visual concentric rings
        final Paint rings = Paint()
          ..color = AppTheme.accent.withOpacity(0.12)
          ..strokeWidth = 2.0
          ..style = PaintingStyle.stroke;
        canvas.drawCircle(Offset(cx, cy), 50, rings);
        canvas.drawCircle(Offset(cx, cy), 30, rings);

        canvas.drawArc(
          Rect.fromCircle(center: Offset(cx, cy), radius: 50),
          -math.pi / 3,
          2 * math.pi / 3,
          false,
          accentPaint..strokeWidth = 3.5,
        );

        canvas.drawArc(
          Rect.fromCircle(center: Offset(cx, cy), radius: 30),
          2 * math.pi / 3,
          math.pi / 2,
          false,
          secondaryPaint..strokeWidth = 2.5,
        );

        canvas.drawCircle(Offset(cx, cy), 12, Paint()..color = AppTheme.textPrimary);
        break;

      case IllustrationType.expense:
        // Draw futuristic holographic wallet emitting glowing currency spheres
        final Rect walletRect = Rect.fromCenter(
          center: Offset(cx, cy + 15),
          width: w * 0.5,
          height: h * 0.45,
        );
        final RRect walletRRect = RRect.fromRectAndRadius(
          walletRect,
          const Radius.circular(16),
        );

        final Paint gridPaint = Paint()
          ..color = AppTheme.accent.withOpacity(0.1)
          ..strokeWidth = 1.0;
        for (int i = 0; i < 5; i++) {
          double x = cx - w * 0.3 + (i * w * 0.15);
          canvas.drawLine(Offset(x, cy - h * 0.3), Offset(x, cy + h * 0.3), gridPaint);
        }

        canvas.drawRRect(
          walletRRect,
          Paint()
            ..shader = AppTheme.accentGradient.createShader(walletRect)
            ..strokeWidth = 2.0
            ..style = PaintingStyle.stroke,
        );

        canvas.drawPath(
          Path()
            ..moveTo(cx - w * 0.25, cy + 10)
            ..lineTo(cx + w * 0.1, cy + 10)
            ..lineTo(cx + w * 0.25, cy + 25)
            ..lineTo(cx - w * 0.25, cy + 25)
            ..close(),
          Paint()..color = AppTheme.accent.withOpacity(0.15),
        );

        canvas.drawCircle(Offset(cx - 30, cy - 45), 10, Paint()..color = AppTheme.accentCyan.withOpacity(0.6));
        canvas.drawCircle(Offset(cx + 40, cy - 60), 14, Paint()..color = AppTheme.accent.withOpacity(0.5));
        canvas.drawCircle(Offset(cx + 10, cy - 85), 8, Paint()..color = AppTheme.accentLight.withOpacity(0.7));

        canvas.drawLine(Offset(cx - 30, cy - 45), Offset(cx, cy + 10), secondaryPaint);
        canvas.drawLine(Offset(cx + 40, cy - 60), Offset(cx, cy + 10), accentPaint);
        canvas.drawLine(Offset(cx + 10, cy - 85), Offset(cx + 40, cy - 60), secondaryPaint);
        break;

      case IllustrationType.ocr:
        // Scanning lens with glowing laser beam lines on a receipt doc
        final Rect docRect = Rect.fromCenter(
          center: Offset(cx, cy + 20),
          width: 70,
          height: 90,
        );
        canvas.drawRect(
          docRect,
          Paint()
            ..color = AppTheme.border.withOpacity(0.2)
            ..style = PaintingStyle.fill,
        );
        canvas.drawRect(docRect, secondaryPaint);

        // Lines on receipt
        final Paint textPaint = Paint()
          ..color = AppTheme.border
          ..strokeWidth = 2.0;
        canvas.drawLine(Offset(cx - 20, cy - 10), Offset(cx + 20, cy - 10), textPaint);
        canvas.drawLine(Offset(cx - 20, cy + 10), Offset(cx + 15, cy + 10), textPaint);
        canvas.drawLine(Offset(cx - 20, cy + 30), Offset(cx + 5, cy + 30), textPaint);

        // Scanner beam line
        canvas.drawLine(Offset(cx - 45, cy - 5), Offset(cx + 45, cy - 5), accentPaint..strokeWidth = 3.0);

        // Scanner emitter at top
        canvas.drawCircle(Offset(cx, cy - 60), 8, Paint()..color = AppTheme.accentCyan);
        canvas.drawLine(Offset(cx, cy - 60), Offset(cx - 25, cy - 5), secondaryPaint);
        canvas.drawLine(Offset(cx, cy - 60), Offset(cx + 25, cy - 5), secondaryPaint);
        break;

      case IllustrationType.privacy:
        // Obsidian Shield Lock
        final Paint shieldBg = Paint()
          ..color = AppTheme.accent.withOpacity(0.08)
          ..style = PaintingStyle.fill;
        
        final Path shield = Path()
          ..moveTo(cx, cy - 40)
          ..lineTo(cx + 35, cy - 40)
          ..lineTo(cx + 35, cy - 5)
          ..quadraticBezierTo(cx + 35, cy + 25, cx, cy + 45)
          ..quadraticBezierTo(cx - 35, cy + 25, cx - 35, cy - 5)
          ..lineTo(cx - 35, cy - 40)
          ..close();

        canvas.drawPath(shield, shieldBg);
        canvas.drawPath(shield, accentPaint..strokeWidth = 2.5);

        // Keyhole
        canvas.drawCircle(Offset(cx, cy - 10), 8, Paint()..color = AppTheme.accentCyan);
        final Path hole = Path()
          ..moveTo(cx - 4, cy - 4)
          ..lineTo(cx + 4, cy - 4)
          ..lineTo(cx + 8, cy + 15)
          ..lineTo(cx - 8, cy + 15)
          ..close();
        canvas.drawPath(hole, Paint()..color = AppTheme.accentCyan);
        break;

      case IllustrationType.profile:
        final Paint glowDial = Paint()
          ..color = AppTheme.accentCyan.withOpacity(0.2)
          ..strokeWidth = 2.0
          ..style = PaintingStyle.stroke;
        canvas.drawCircle(Offset(cx, cy - 10), 55, glowDial);

        final Paint energyArc = Paint()
          ..shader = AppTheme.accentGradient.createShader(Rect.fromCircle(center: Offset(cx, cy), radius: 55))
          ..strokeWidth = 3.0
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;

        canvas.drawArc(
          Rect.fromCircle(center: Offset(cx, cy - 10), radius: 55),
          -math.pi / 4,
          math.pi / 2,
          false,
          energyArc,
        );
        canvas.drawArc(
          Rect.fromCircle(center: Offset(cx, cy - 10), radius: 55),
          3 * math.pi / 4,
          math.pi / 2,
          false,
          energyArc,
        );

        final Paint fillPaint = Paint()
          ..color = AppTheme.textPrimary
          ..style = PaintingStyle.fill;

        canvas.drawCircle(Offset(cx, cy - 25), 18, fillPaint);
        final Path shoulders = Path()
          ..moveTo(cx - 30, cy + 15)
          ..quadraticBezierTo(cx - 30, cy - 5, cx - 18, cy - 5)
          ..lineTo(cx + 18, cy - 5)
          ..quadraticBezierTo(cx + 30, cy - 5, cx + 30, cy + 15)
          ..close();
        canvas.drawPath(shoulders, fillPaint);
        break;

      case IllustrationType.sms:
        // Message speech envelope radiating dynamic telemetry pulses
        final Rect smsRect = Rect.fromCenter(
          center: Offset(cx, cy - 10),
          width: 80,
          height: 60,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(smsRect, const Radius.circular(12)),
          accentPaint..strokeWidth = 2.5,
        );

        // Envelope details
        canvas.drawLine(Offset(cx - 40, cy - 40), Offset(cx, cy + 5), secondaryPaint);
        canvas.drawLine(Offset(cx + 40, cy - 40), Offset(cx, cy + 5), secondaryPaint);

        // Holographic pulses
        canvas.drawArc(Rect.fromCircle(center: Offset(cx, cy - 10), radius: 65), -0.5, 1.0, false, secondaryPaint..strokeWidth = 1.0);
        canvas.drawArc(Rect.fromCircle(center: Offset(cx, cy - 10), radius: 80), -0.5, 1.0, false, secondaryPaint..strokeWidth = 0.8);
        break;

      case IllustrationType.notification:
        // Alert notification bell swinging with ripples
        canvas.save();
        canvas.translate(cx, cy - 15);
        
        final Path bell = Path()
          ..moveTo(0, -35)
          ..quadraticBezierTo(18, -35, 18, -10)
          ..lineTo(22, 10)
          ..lineTo(-22, 10)
          ..lineTo(-18, -10)
          ..quadraticBezierTo(-18, -35, 0, -35)
          ..close();

        canvas.drawPath(bell, accentPaint..strokeWidth = 2.8);
        canvas.drawCircle(Offset(0, 16), 6, Paint()..color = AppTheme.accentCyan);

        // Bell ring rays
        canvas.drawArc(Rect.fromCircle(center: const Offset(0, -10), radius: 32), -math.pi/6, math.pi/3, false, secondaryPaint..strokeWidth = 1.0);
        canvas.drawArc(Rect.fromCircle(center: const Offset(0, -10), radius: 32), 5*math.pi/6, math.pi/3, false, secondaryPaint..strokeWidth = 1.0);

        canvas.restore();
        break;

      case IllustrationType.camera:
        // Cinematic Camera lens aperture with visual focus guides
        canvas.drawCircle(Offset(cx, cy), 45, accentPaint..strokeWidth = 3.0);
        canvas.drawCircle(Offset(cx, cy), 25, secondaryPaint..strokeWidth = 1.8);

        // Aperture blades
        for (int i = 0; i < 6; i++) {
          double angle = i * math.pi / 3;
          double x1 = cx + 25 * math.cos(angle);
          double y1 = cy + 25 * math.sin(angle);
          double x2 = cx + 45 * math.cos(angle + math.pi/4);
          double y2 = cy + 45 * math.sin(angle + math.pi/4);
          canvas.drawLine(Offset(x1, y1), Offset(x2, y2), secondaryPaint..strokeWidth = 1.2);
        }
        break;

      case IllustrationType.complete:
        // Celebration crown or massive checked badge
        final Paint checkBg = Paint()
          ..shader = AppTheme.accentGradient.createShader(Rect.fromCircle(center: Offset(cx, cy), radius: 45))
          ..style = PaintingStyle.fill;
        canvas.drawCircle(Offset(cx, cy), 45, checkBg);

        final Path check = Path()
          ..moveTo(cx - 20, cy - 2)
          ..lineTo(cx - 6, cy + 12)
          ..lineTo(cx + 20, cy - 14);

        canvas.drawPath(
          check,
          Paint()
            ..color = AppTheme.textPrimary
            ..strokeWidth = 5.0
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..style = PaintingStyle.stroke,
        );

        // Particles
        canvas.drawCircle(Offset(cx - 50, cy - 30), 4, Paint()..color = AppTheme.accentCyan);
        canvas.drawCircle(Offset(cx + 45, cy + 30), 6, Paint()..color = AppTheme.accentLight);
        canvas.drawCircle(Offset(cx + 50, cy - 40), 3, Paint()..color = AppTheme.accent);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _OnboardingIllustrationPainter oldDelegate) {
    return oldDelegate.type != type || oldDelegate.progress != progress || oldDelegate.isGranted != isGranted;
  }
}
