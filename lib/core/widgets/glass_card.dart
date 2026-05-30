import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:vaultflow/core/theme/app_theme.dart';

/// Premium glassmorphism card with optional glow, gradient border, and NeoPOP depth.
class GlassCard extends StatelessWidget {
  final Widget child;
  final double blur;
  final double borderRadius;
  final Color? glowColor;
  final LinearGradient? borderGradient;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final bool showBorder;
  final VoidCallback? onTap;
  final bool neoPop; // Adds bottom-edge depth shadow

  const GlassCard({
    super.key,
    required this.child,
    this.blur = 18.0,
    this.borderRadius = 24.0,
    this.glowColor,
    this.borderGradient,
    this.padding = const EdgeInsets.all(20.0),
    this.margin,
    this.width,
    this.height,
    this.showBorder = true,
    this.onTap,
    this.neoPop = false,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveShadows = [
      // Ambient glow
      if (glowColor != null) ...AppTheme.premiumGlow(glowColor!, opacity: 0.2, radius: 28),
      // Depth shadow
      ...AppTheme.sleekShadows,
      // NeoPOP bottom edge
      if (neoPop && glowColor != null) ...AppTheme.neopopDepth(glowColor!),
    ];

    final card = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: effectiveShadows,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: _GradientBorderWrapper(
            borderRadius: borderRadius,
            showBorder: showBorder,
            borderGradient: borderGradient ??
                LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.10),
                    Colors.white.withOpacity(0.03),
                    Colors.transparent,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  stops: const [0.0, 0.4, 1.0],
                ),
            child: Container(
              padding: padding,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(borderRadius),
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.055),
                    Colors.white.withOpacity(0.015),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );

    if (onTap != null) {
      return Container(
        margin: margin,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(borderRadius),
            splashColor: (glowColor ?? AppTheme.accent).withOpacity(0.08),
            highlightColor: (glowColor ?? AppTheme.accent).withOpacity(0.04),
            child: card,
          ),
        ),
      );
    }

    return Container(margin: margin, child: card);
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _GradientBorderWrapper extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final bool showBorder;
  final LinearGradient borderGradient;

  const _GradientBorderWrapper({
    required this.child,
    required this.borderRadius,
    required this.showBorder,
    required this.borderGradient,
  });

  @override
  Widget build(BuildContext context) {
    if (!showBorder) return child;
    return CustomPaint(
      painter: _GradientBorderPainter(
        strokeWidth: 1.0,
        radius: borderRadius,
        gradient: borderGradient,
      ),
      child: child,
    );
  }
}

class _GradientBorderPainter extends CustomPainter {
  final double strokeWidth;
  final double radius;
  final Gradient gradient;

  _GradientBorderPainter({
    required this.strokeWidth,
    required this.radius,
    required this.gradient,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final Paint paint = Paint()
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;
    paint.shader = gradient.createShader(rect);
    final RRect rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _GradientBorderPainter old) =>
      old.strokeWidth != strokeWidth || old.radius != radius || old.gradient != gradient;
}

// ─────────────────────────────────────────────────────────────────────────────
/// Accent-bordered variant for highlighted cards (e.g. balance card)
class AccentGlassCard extends StatelessWidget {
  final Widget child;
  final Color accentColor;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  const AccentGlassCard({
    super.key,
    required this.child,
    required this.accentColor,
    this.borderRadius = 28.0,
    this.padding = const EdgeInsets.all(24.0),
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      glowColor: accentColor,
      borderRadius: borderRadius,
      padding: padding,
      margin: margin,
      neoPop: true,
      borderGradient: LinearGradient(
        colors: [
          accentColor.withOpacity(0.45),
          accentColor.withOpacity(0.10),
          Colors.white.withOpacity(0.03),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: const [0.0, 0.4, 1.0],
      ),
      child: child,
    );
  }
}
