import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:vaultflow/core/theme/app_theme.dart';
import 'package:vaultflow/core/widgets/glass_card.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  String _passcode = '';
  bool _isBiometricScanning = false;
  bool _scanComplete = false;

  late AnimationController _scannerController;

  @override
  void initState() {
    super.initState();
    _scannerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
  }

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  void _onKeyPress(String digit) {
    if (_passcode.length < 4) {
      setState(() {
        _passcode += digit;
      });

      if (_passcode.length == 4) {
        // Auto check passcode and authenticate
        Future.delayed(const Duration(milliseconds: 300), () {
          _authenticateSuccess();
        });
      }
    }
  }

  void _onBackspace() {
    if (_passcode.isNotEmpty) {
      setState(() {
        _passcode = _passcode.substring(0, _passcode.length - 1);
      });
    }
  }

  void _startBiometricScan() {
    setState(() {
      _isBiometricScanning = true;
      _scanComplete = false;
    });
    _scannerController.repeat();

    // Mock biometric scan latency
    Timer(const Duration(milliseconds: 1800), () {
      if (mounted) {
        setState(() {
          _scanComplete = true;
        });
        _scannerController.stop();

        // Unlock dashboard
        Timer(const Duration(milliseconds: 600), () {
          if (mounted) {
            _authenticateSuccess();
          }
        });
      }
    });
  }

  void _authenticateSuccess() {
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // Background Glows
          Positioned(
            top: size.height * 0.1,
            left: size.width * 0.15,
            child: Container(
              width: size.width * 0.7,
              height: size.width * 0.7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.accent.withOpacity(0.06),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Top Branding & Security Status
                  Column(
                    children: [
                      const SizedBox(height: 20),
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.cardBg,
                          border: Border.all(color: AppTheme.border),
                          boxShadow: AppTheme.sleekShadows,
                        ),
                        child: const Icon(
                          Icons.lock_outline,
                          color: AppTheme.accentLight,
                          size: 20,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Enter Secure Vault',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.2,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Unlock with Face ID or numeric secure key',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                      ),
                    ],
                  ),

                  // Numeric indicators (Passcode circles)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(4, (index) {
                      final hasDigit = index < _passcode.length;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 12),
                        height: 16,
                        width: 16,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: hasDigit ? null : Colors.transparent,
                          gradient: hasDigit ? AppTheme.accentGradient : null,
                          border: Border.all(
                            color: hasDigit ? Colors.transparent : AppTheme.border,
                            width: 2.0,
                          ),
                          boxShadow: hasDigit
                              ? AppTheme.premiumGlow(AppTheme.accent, opacity: 0.4, radius: 10)
                              : null,
                        ),
                      );
                    }),
                  ).animate().shake(delay: 1500.ms),

                  // Numeric Tactile Keypad
                  Column(
                    children: [
                      // Grid of numeric buttons
                      ...List.generate(3, (row) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: List.generate(3, (col) {
                              final digit = (row * 3 + col + 1).toString();
                              return _buildKeypadButton(digit);
                            }),
                          ),
                        );
                      }),
                      // Bottom Row (Face ID, 0, Backspace)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildBiometricButton(),
                          _buildKeypadButton('0'),
                          _buildBackspaceButton(),
                        ],
                      ),
                    ],
                  ).animate().slideY(begin: 0.3, end: 0, duration: 800.ms, curve: Curves.fastOutSlowIn),

                  // Secure Legal Footnote
                  Text(
                    'VaultFlow uses 256-bit AES cryptographic protocol.',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontSize: 10,
                          color: AppTheme.textSecondary.withOpacity(0.5),
                        ),
                  ),
                ],
              ),
            ),
          ),

          // Glowing Biometric Scanning Backdrop Overlay
          if (_isBiometricScanning)
            _buildBiometricOverlay(size),
        ],
      ),
    );
  }

  // Elegant circular digit button with rich active states
  Widget _buildKeypadButton(String digit) {
    return GestureDetector(
      onTap: () => _onKeyPress(digit),
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppTheme.cardBg,
          border: Border.all(color: AppTheme.border),
          boxShadow: AppTheme.sleekShadows,
        ),
        child: Center(
          child: Text(
            digit,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
          ),
        ),
      ),
    );
  }

  // Biometric toggle icon trigger
  Widget _buildBiometricButton() {
    return GestureDetector(
      onTap: _startBiometricScan,
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppTheme.accent.withOpacity(0.1),
          border: Border.all(color: AppTheme.accent.withOpacity(0.3)),
        ),
        child: const Center(
          child: Icon(
            Icons.face,
            color: AppTheme.accentLight,
            size: 28,
          ),
        ),
      ),
    );
  }

  Widget _buildBackspaceButton() {
    return GestureDetector(
      onTap: _onBackspace,
      child: Container(
        width: 72,
        height: 72,
        color: Colors.transparent,
        child: const Center(
          child: Icon(
            Icons.backspace_outlined,
            color: AppTheme.textSecondary,
            size: 22,
          ),
        ),
      ),
    );
  }

  // Futuristic holographic scanner overlay
  Widget _buildBiometricOverlay(Size size) {
    return Container(
      color: Colors.black.withOpacity(0.85),
      width: double.infinity,
      height: double.infinity,
      child: Center(
        child: GlassCard(
          glowColor: _scanComplete ? AppTheme.income : AppTheme.accent,
          width: size.width * 0.8,
          height: size.height * 0.45,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Scanner Animation Custom Paint
              SizedBox(
                width: 140,
                height: 140,
                child: AnimatedBuilder(
                  animation: _scannerController,
                  builder: (context, child) {
                    return CustomPaint(
                      painter: _BiometricRadarPainter(
                        scanProgress: _scannerController.value,
                        isComplete: _scanComplete,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 40),
              Text(
                _scanComplete ? 'BIOMETRIC SUCCESS' : 'SECURE FACE SCANNING',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      letterSpacing: 1.0,
                      fontWeight: FontWeight.w900,
                      color: _scanComplete ? AppTheme.income : AppTheme.textPrimary,
                    ),
              ),
              const SizedBox(height: 12),
              Text(
                _scanComplete
                    ? 'Authentication credentials verified'
                    : 'Align face with front-facing camera frame',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Draw futuristic Face ID scanning lines and concentric radar curves
class _BiometricRadarPainter extends CustomPainter {
  final double scanProgress;
  final bool isComplete;

  _BiometricRadarPainter({required this.scanProgress, required this.isComplete});

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double cx = w / 2;
    final double cy = h / 2;
    final double maxRadius = w * 0.45;

    // Background circle
    final Paint bgPaint = Paint()
      ..color = AppTheme.border.withOpacity(0.3)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(Offset(cx, cy), maxRadius, bgPaint);

    if (isComplete) {
      // Draw massive glowing checkmark
      final Paint successPaint = Paint()
        ..color = AppTheme.income
        ..strokeWidth = 5.0
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      final Path checkPath = Path()
        ..moveTo(cx - 24, cy + 2)
        ..lineTo(cx - 6, cy + 20)
        ..lineTo(cx + 26, cy - 16);

      canvas.drawPath(checkPath, successPaint);

      // Glowing success circle
      canvas.drawCircle(
        Offset(cx, cy),
        maxRadius,
        Paint()
          ..color = AppTheme.income
          ..strokeWidth = 2.5
          ..style = PaintingStyle.stroke,
      );
      return;
    }

    // Scanning radar sweeps
    final Paint radarPaint = Paint()
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..shader = SweepGradient(
        colors: [
          AppTheme.accentCyan.withOpacity(0.0),
          AppTheme.accent.withOpacity(0.8),
          AppTheme.accentCyan.withOpacity(0.0),
        ],
        stops: const [0.0, 0.5, 1.0],
        transform: GradientRotation(scanProgress * 2 * math.pi),
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: maxRadius));

    canvas.drawCircle(Offset(cx, cy), maxRadius, radarPaint);

    // Crosshairs
    final Paint linePaint = Paint()
      ..color = AppTheme.accentCyan.withOpacity(0.3)
      ..strokeWidth = 1.0;

    canvas.drawLine(Offset(cx - maxRadius, cy), Offset(cx + maxRadius, cy), linePaint);
    canvas.drawLine(Offset(cx, cy - maxRadius), Offset(cx, cy + maxRadius), linePaint);

    // Laser bar animation scanning vertically
    final double scanLineY = cy - maxRadius + (maxRadius * 2 * scanProgress);
    final Paint laserPaint = Paint()
      ..color = AppTheme.accentCyan
      ..strokeWidth = 2.5
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          AppTheme.accentCyan,
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTRB(cx - maxRadius, scanLineY - 2, cx + maxRadius, scanLineY + 2));

    canvas.drawLine(
      Offset(cx - maxRadius * math.sin(math.acos((scanLineY - cy).abs() / maxRadius)), scanLineY),
      Offset(cx + maxRadius * math.sin(math.acos((scanLineY - cy).abs() / maxRadius)), scanLineY),
      laserPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _BiometricRadarPainter oldDelegate) {
    return oldDelegate.scanProgress != scanProgress || oldDelegate.isComplete != isComplete;
  }
}
