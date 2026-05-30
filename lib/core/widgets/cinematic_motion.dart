import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vaultflow/core/theme/app_theme.dart';

/// A custom physics-based curve implementing a damped harmonic oscillator.
/// This models realistic spring mechanics for stiff, bouncy, or soft profiles.
class DampedSpringCurve extends Curve {
  final double damping; // damping coefficient (zeta)
  final double stiffness; // spring constant (omega)
  final double mass;

  const DampedSpringCurve({
    this.damping = 10.0,
    this.stiffness = 120.0,
    this.mass = 1.0,
  });

  @override
  double transformInternal(double t) {
    if (t == 0.0) return 0.0;
    if (t == 1.0) return 1.0;

    final double omega = math.sqrt(stiffness / mass);
    final double zeta = damping / (2.0 * math.sqrt(stiffness * mass));

    if (zeta >= 1.0) {
      // Overdamped/Critically damped fallback
      return t;
    }

    final double omegaD = omega * math.sqrt(1.0 - zeta * zeta);
    final double expTerm = math.exp(-zeta * omega * t);
    final double cosTerm = math.cos(omegaD * t);
    final double sinTerm = math.sin(omegaD * t);

    // Damped harmonic vibration formula settling to 1.0
    return 1.0 - expTerm * (cosTerm + (zeta * omega / omegaD) * sinTerm);
  }
}

/// Dynamic spring presets for clean premium velocity animations
class SpringPresets {
  static const Curve bouncy = DampedSpringCurve(damping: 7.0, stiffness: 80.0);
  static const Curve stiff = DampedSpringCurve(damping: 12.0, stiffness: 160.0);
  static const Curve soft = DampedSpringCurve(damping: 14.0, stiffness: 60.0);
}

/// A wrapper widget that drives scaling, translation, and opacity using Spring physics.
class SpringTransition extends StatefulWidget {
  final Widget child;
  final double beginScale;
  final double endScale;
  final Offset beginOffset;
  final Offset endOffset;
  final double beginOpacity;
  final double endOpacity;
  final Duration duration;
  final Curve curve;
  final Duration delay;

  const SpringTransition({
    super.key,
    required this.child,
    this.beginScale = 0.85,
    this.endScale = 1.0,
    this.beginOffset = const Offset(0.0, 40.0),
    this.endOffset = Offset.zero,
    this.beginOpacity = 0.0,
    this.endOpacity = 1.0,
    this.duration = const Duration(milliseconds: 900),
    this.curve = SpringPresets.stiff,
    this.delay = Duration.zero,
  });

  @override
  State<SpringTransition> createState() => _SpringTransitionState();
}

class _SpringTransitionState extends State<SpringTransition> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _offsetAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    final CurvedAnimation curve = CurvedAnimation(
      parent: _controller,
      curve: widget.curve,
    );

    _scaleAnimation = Tween<double>(
      begin: widget.beginScale,
      end: widget.endScale,
    ).animate(curve);

    _offsetAnimation = Tween<Offset>(
      begin: widget.beginOffset,
      end: widget.endOffset,
    ).animate(curve);

    _opacityAnimation = Tween<double>(
      begin: widget.beginOpacity,
      end: widget.endOpacity,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));

    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _opacityAnimation.value,
          child: Transform.translate(
            offset: _offsetAnimation.value,
            child: Transform.scale(
              scale: _scaleAnimation.value,
              child: child,
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Coordinates staggered mount animation sweeps for groups of items.
class StaggeredEntrance extends StatelessWidget {
  final int index;
  final Widget child;
  final Duration delayPerItem;
  final double beginScale;
  final Offset beginOffset;
  final Duration duration;
  final Curve curve;

  const StaggeredEntrance({
    super.key,
    required this.index,
    required this.child,
    this.delayPerItem = const Duration(milliseconds: 60),
    this.beginScale = 0.9,
    this.beginOffset = const Offset(0.0, 30.0),
    this.duration = const Duration(milliseconds: 800),
    this.curve = SpringPresets.stiff,
  });

  @override
  Widget build(BuildContext context) {
    return SpringTransition(
      delay: delayPerItem * index,
      beginScale: beginScale,
      beginOffset: beginOffset,
      duration: duration,
      curve: curve,
      child: child,
    );
  }
}

/// Perpetual vertical floating motion that bobs cards smoothly at 60fps.
class FloatingMotion extends StatefulWidget {
  final Widget child;
  final double amplitude;
  final Duration duration;

  const FloatingMotion({
    super.key,
    required this.child,
    this.amplitude = 6.0,
    this.duration = const Duration(seconds: 4),
  });

  @override
  State<FloatingMotion> createState() => _FloatingMotionState();
}

class _FloatingMotionState extends State<FloatingMotion> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final double translation = math.sin(_controller.value * 2.0 * math.pi) * widget.amplitude;
        return Transform.translate(
          offset: Offset(0.0, translation),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// A premium, hardware-accelerated interactive 3D tilt card.
/// Tracks pointer hover coordinates to apply subtle perspective shift,
/// rotating in response to gesture velocity and shifting visual reflections.
class InteractiveTiltCard extends StatefulWidget {
  final Widget child;
  final double maxRotation; // Max angle in radians (e.g. 0.08 is ~5 degrees)
  final double glowSize;
  final double borderRadius;

  const InteractiveTiltCard({
    super.key,
    required this.child,
    this.maxRotation = 0.08,
    this.glowSize = 250.0,
    this.borderRadius = 24.0,
  });

  @override
  State<InteractiveTiltCard> createState() => _InteractiveTiltCardState();
}

class _InteractiveTiltCardState extends State<InteractiveTiltCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _tiltAnimation;
  Offset _currentTilt = Offset.zero; // x = pitch (rotationX), y = yaw (rotationY)
  Offset _pointerPosition = Offset.zero;
  bool _isHovering = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _tiltAnimation = Tween<Offset>(begin: Offset.zero, end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPointerMove(PointerMoveEvent event, Size size) {
    final double halfWidth = size.width / 2;
    final double halfHeight = size.height / 2;

    // Normalize coordinates relative to card center (-1.0 to 1.0)
    final double px = (event.localPosition.dx - halfWidth) / halfWidth;
    final double py = (event.localPosition.dy - halfHeight) / halfHeight;

    // Cap values to prevent layout breaks
    final double normalizedX = px.clamp(-1.0, 1.0);
    final double normalizedY = py.clamp(-1.0, 1.0);

    setState(() {
      _isHovering = true;
      _pointerPosition = event.localPosition;
      // Pitch relies on vertical touch delta, Yaw on horizontal touch delta
      _currentTilt = Offset(-normalizedY * widget.maxRotation, normalizedX * widget.maxRotation);
    });
  }

  void _onPointerLeave() {
    HapticFeedback.lightImpact();
    _tiltAnimation = Tween<Offset>(begin: _currentTilt, end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    setState(() {
      _isHovering = false;
      _currentTilt = Offset.zero;
    });
    _controller.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final Size size = Size(constraints.maxWidth, constraints.maxHeight == double.infinity ? 200 : constraints.maxHeight);
        
        return MouseRegion(
          onExit: (_) => _onPointerLeave(),
          child: Listener(
            onPointerDown: (_) => HapticFeedback.selectionClick(),
            onPointerMove: (event) => _onPointerMove(event, size),
            onPointerUp: (_) => _onPointerLeave(),
            onPointerCancel: (_) => _onPointerLeave(),
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final Offset tilt = _isHovering ? _currentTilt : _tiltAnimation.value;
                
                return Transform(
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.0012) // Perspective factor (depth matrix)
                    ..rotateX(tilt.dx)
                    ..rotateY(tilt.dy),
                  alignment: FractionalOffset.center,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(widget.borderRadius),
                    child: Stack(
                      children: [
                        child!,
                        
                        // Atmospheric holographic light glare overlay
                        if (_isHovering)
                          Positioned.fill(
                            child: IgnorePointer(
                              child: ClipPath(
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: RadialGradient(
                                      colors: [
                                        Colors.white.withOpacity(0.08),
                                        Colors.white.withOpacity(0.0),
                                      ],
                                      radius: widget.glowSize / math.max(size.width, 1.0),
                                      center: Alignment(
                                        (_pointerPosition.dx / size.width) * 2 - 1,
                                        (_pointerPosition.dy / size.height) * 2 - 1,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
              child: widget.child,
            ),
          ),
        );
      },
    );
  }
}

/// Custom tap ripple that shoots concentric glowing vector neon rings.
class NeonRipple extends StatefulWidget {
  final Widget child;
  final Color rippleColor;
  final VoidCallback? onTap;
  final double borderRadius;

  const NeonRipple({
    super.key,
    required this.child,
    this.rippleColor = AppTheme.accentCyan,
    this.onTap,
    this.borderRadius = 18.0,
  });

  @override
  State<NeonRipple> createState() => _NeonRippleState();
}

class _NeonRippleState extends State<NeonRipple> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  Offset _tapPosition = Offset.zero;
  bool _animating = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          setState(() => _animating = false);
        }
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap(TapUpDetails details) {
    if (widget.onTap != null) {
      HapticFeedback.lightImpact();
      setState(() {
        _tapPosition = details.localPosition;
        _animating = true;
      });
      _controller.forward(from: 0.0);
      widget.onTap!();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapUp: _handleTap,
      behavior: HitTestBehavior.opaque,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        child: Stack(
          children: [
            widget.child,
            if (_animating)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _NeonRipplePainter(
                      position: _tapPosition,
                      progress: _controller.value,
                      color: widget.rippleColor,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NeonRipplePainter extends CustomPainter {
  final Offset position;
  final double progress;
  final Color color;

  _NeonRipplePainter({
    required this.position,
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double maxRadius = math.sqrt(size.width * size.width + size.height * size.height);
    final double radius = maxRadius * progress;
    final double opacity = (1.0 - progress).clamp(0.0, 1.0);

    final Paint fillPaint = Paint()
      ..color = color.withOpacity(opacity * 0.15)
      ..style = PaintingStyle.fill;

    final Paint borderPaint = Paint()
      ..color = color.withOpacity(opacity * 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // Draw solid light expansion
    canvas.drawCircle(position, radius, fillPaint);
    // Draw concentric shockwave border
    canvas.drawCircle(position, radius, borderPaint);
    
    // Ambient double concentric outline
    if (progress > 0.3) {
      final Paint secondaryPaint = Paint()
        ..color = color.withOpacity((opacity * 0.2).clamp(0.0, 1.0))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;
      canvas.drawCircle(position, radius * 0.7, secondaryPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _NeonRipplePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.position != position ||
        oldDelegate.color != color;
  }
}

/// Cinematic sweeping metal shimmering gradient loader skeleton.
class CinematicShimmer extends StatefulWidget {
  final double height;
  final double width;
  final double borderRadius;

  const CinematicShimmer({
    key,
    this.height = 80,
    this.width = double.infinity,
    this.borderRadius = 18,
  }) : super(key: key);

  @override
  State<CinematicShimmer> createState() => _CinematicShimmerState();
}

class _CinematicShimmerState extends State<CinematicShimmer> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              colors: [
                AppTheme.cardBg,
                AppTheme.elevatedCardBg,
                Colors.white.withOpacity(0.08),
                AppTheme.elevatedCardBg,
                AppTheme.cardBg,
              ],
              stops: const [0.0, 0.35, 0.5, 0.65, 1.0],
              begin: Alignment(_controller.value * 3.0 - 2.0, -0.2),
              end: Alignment(_controller.value * 3.0 - 1.0, 0.2),
            ),
            border: Border.all(color: AppTheme.border),
          ),
        );
      },
    );
  }
}

/// Multi-layout structural card that morphs gracefully between states.
class MorphingCard extends StatefulWidget {
  final bool isExpanded;
  final Widget collapsedChild;
  final Widget expandedChild;
  final Duration duration;
  final Curve curve;

  const MorphingCard({
    super.key,
    required this.isExpanded,
    required this.collapsedChild,
    required this.expandedChild,
    this.duration = const Duration(milliseconds: 450),
    this.curve = SpringPresets.stiff,
  });

  @override
  State<MorphingCard> createState() => _MorphingCardState();
}

class _MorphingCardState extends State<MorphingCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _expansionAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _expansionAnimation = CurvedAnimation(
      parent: _controller,
      curve: widget.curve,
    );

    if (widget.isExpanded) {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant MorphingCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isExpanded != oldWidget.isExpanded) {
      if (widget.isExpanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _expansionAnimation,
      builder: (context, child) {
        final double progress = _expansionAnimation.value;
        return ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: progress,
            child: Opacity(
              opacity: progress.clamp(0.0, 1.0),
              child: child,
            ),
          ),
        );
      },
      child: widget.isExpanded ? widget.expandedChild : widget.collapsedChild,
    );
  }
}
