import 'dart:math';
import 'package:flutter/material.dart';
import 'package:vaultflow/core/theme/app_theme.dart';

class VoiceWaveWidget extends StatefulWidget {
  final bool isActive;

  const VoiceWaveWidget({
    super.key,
    required this.isActive,
  });

  @override
  State<VoiceWaveWidget> createState() => _VoiceWaveWidgetState();
}

class _VoiceWaveWidgetState extends State<VoiceWaveWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    if (widget.isActive) {
      _waveController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant VoiceWaveWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !_waveController.isAnimating) {
      _waveController.repeat();
    } else if (!widget.isActive) {
      _waveController.stop();
    }
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      width: double.infinity,
      child: AnimatedBuilder(
        animation: _waveController,
        builder: (context, child) {
          return CustomPaint(
            painter: _VoiceWavePainter(
              _waveController.value,
              widget.isActive ? 25.0 : 4.0, // Scale amplitude based on active status
              AppTheme.accent,
            ),
          );
        },
      ),
    );
  }
}

class _VoiceWavePainter extends CustomPainter {
  final double animationValue;
  final double baseAmplitude;
  final Color color;

  _VoiceWavePainter(this.animationValue, this.baseAmplitude, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint1 = Paint()
      ..color = color.withOpacity(0.6)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final paint2 = Paint()
      ..color = AppTheme.accentLight.withOpacity(0.4)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final paint3 = Paint()
      ..color = AppTheme.accentCyan.withOpacity(0.3)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final path1 = Path();
    final path2 = Path();
    final path3 = Path();

    final halfHeight = size.height / 2;
    final width = size.width;

    path1.moveTo(0, halfHeight);
    path2.moveTo(0, halfHeight);
    path3.moveTo(0, halfHeight);

    for (double x = 0; x <= width; x++) {
      // Sinusoidal formulas with different offsets and frequencies to simulate rich liquid waves
      final y1 = halfHeight +
          sin((x / width * 3.5 * pi) - (animationValue * 2 * pi)) *
              baseAmplitude *
              sin(x / width * pi); // Fade to edges using envelope sine wave

      final y2 = halfHeight +
          sin((x / width * 5.0 * pi) + (animationValue * 2 * pi)) *
              (baseAmplitude * 0.7) *
              sin(x / width * pi);

      final y3 = halfHeight +
          cos((x / width * 2.0 * pi) - (animationValue * pi)) *
              (baseAmplitude * 0.4) *
              sin(x / width * pi);

      path1.lineTo(x, y1);
      path2.lineTo(x, y2);
      path3.lineTo(x, y3);
    }

    canvas.drawPath(path1, paint1);
    canvas.drawPath(path2, paint2);
    canvas.drawPath(path3, paint3);
  }

  @override
  bool shouldRepaint(covariant _VoiceWavePainter oldDelegate) => true;
}
