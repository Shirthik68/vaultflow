import 'package:flutter/material.dart';
import 'package:vaultflow/core/theme/app_theme.dart';

/// Animated shimmer skeleton — mirrors real card layout for premium loading feel.
class LoadingWidget extends StatefulWidget {
  final double height;
  final double width;
  final double borderRadius;

  const LoadingWidget({
    super.key,
    this.height = 80,
    this.width = double.infinity,
    this.borderRadius = 20,
  });

  @override
  State<LoadingWidget> createState() => _LoadingWidgetState();
}

class _LoadingWidgetState extends State<LoadingWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _shimmerAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
    _shimmerAnim = Tween<double>(begin: -2.0, end: 2.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.linear),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shimmerAnim,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              colors: [
                const Color(0xFF111118),
                const Color(0xFF1E1E2A),
                const Color(0xFF111118),
              ],
              stops: const [0.1, 0.5, 0.9],
              begin: Alignment(_shimmerAnim.value - 1, -0.2),
              end: Alignment(_shimmerAnim.value + 1, 0.2),
            ),
            border: Border.all(color: AppTheme.border),
          ),
        );
      },
    );
  }
}

/// A list of shimmer skeleton items that mimic transaction tile layout.
class LoadingListWidget extends StatelessWidget {
  final int count;
  const LoadingListWidget({super.key, this.count = 4});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: count,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.only(bottom: 10.0),
        child: _TransactionShimmerTile(),
      ),
    );
  }
}

class _TransactionShimmerTile extends StatefulWidget {
  @override
  State<_TransactionShimmerTile> createState() => _TransactionShimmerTileState();
}

class _TransactionShimmerTileState extends State<_TransactionShimmerTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat();
    _anim = Tween<double>(begin: -2.0, end: 2.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.linear),
    );
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  Widget _shimmer({double w = double.infinity, double h = 12, double r = 8}) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        width: w,
        height: h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(r),
          gradient: LinearGradient(
            colors: [const Color(0xFF1A1A24), const Color(0xFF252535), const Color(0xFF1A1A24)],
            stops: const [0.1, 0.5, 0.9],
            begin: Alignment(_anim.value - 1, 0),
            end: Alignment(_anim.value + 1, 0),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 68,
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          // Left bar
          Container(
            width: 4,
            decoration: BoxDecoration(
              color: AppTheme.border,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                bottomLeft: Radius.circular(20),
              ),
            ),
          ),
          // Icon placeholder
          Padding(
            padding: const EdgeInsets.all(14),
            child: _shimmer(w: 40, h: 40, r: 14),
          ),
          // Lines
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _shimmer(w: 120, h: 11),
                  _shimmer(w: 70, h: 9),
                ],
              ),
            ),
          ),
          // Amount placeholder
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _shimmer(w: 60, h: 13),
                const SizedBox(height: 5),
                _shimmer(w: 35, h: 9),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
