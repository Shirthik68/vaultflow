import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AnimatedCounter extends StatelessWidget {
  final double value;
  final TextStyle? style;
  final String prefix;
  final String suffix;
  final Duration duration;
  final Curve curve;

  const AnimatedCounter({
    super.key,
    required this.value,
    this.style,
    this.prefix = '',
    this.suffix = '',
    this.duration = const Duration(milliseconds: 1500),
    this.curve = Curves.fastOutSlowIn,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '',
      decimalDigits: 2,
    );

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: value),
      duration: duration,
      curve: curve,
      builder: (context, animatedValue, child) {
        // Safe check for negative values or formatting irregularities
        String formatted = currencyFormat.format(animatedValue);
        return RichText(
          text: TextSpan(
            style: style ?? Theme.of(context).textTheme.displayMedium,
            children: [
              if (prefix.isNotEmpty)
                TextSpan(text: prefix),
              TextSpan(text: formatted),
              if (suffix.isNotEmpty)
                TextSpan(text: suffix),
            ],
          ),
        );
      },
    );
  }
}
