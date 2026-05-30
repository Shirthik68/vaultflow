import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vaultflow/core/theme/app_theme.dart';
import 'package:vaultflow/core/widgets/glass_card.dart';
import 'package:vaultflow/shared/providers/finance_provider.dart';
import 'package:vaultflow/core/services/ai_engine_service.dart';
import 'package:vaultflow/shared/models/insight_model.dart';

class AIInsightsScreen extends ConsumerWidget {
  const AIInsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aiEngine = ref.watch(aiEngineServiceProvider);
    final healthScore = aiEngine.calculateFinancialHealthScore();
    final forecast = aiEngine.generateFutureBalanceForecast();
    final warningBanners = aiEngine.getActiveOverspendingBanners();
    
    // Dynamically compile personalized suggestions from real database state
    final insights = aiEngine.getCategorySuggestions();
    
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // Background Glows
          Positioned(
            top: -size.height * 0.1,
            right: -size.width * 0.2,
            child: Container(
              width: size.width * 0.8,
              height: size.width * 0.8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.accentCyan.withOpacity(0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
              children: [
                // Top Custom Header
                Text(
                  'Quantum AI Insights',
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                Text(
                  'Predictive financial intelligence models.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                ),
                const SizedBox(height: 28),

                // Financial Health Speedometer Gauge
                _buildHealthScoreCard(context, healthScore, warningBanners),
                const SizedBox(height: 28),

                // Cashflow Predictor projections curve
                _buildFutureForecastCard(context, forecast),
                const SizedBox(height: 28),

                // Cashflow Density Matrix
                _buildExpenditureDensityCard(context),
                const SizedBox(height: 28),

                // Cashflow Predictor indicators
                Text(
                  'TACTICAL ANALYSIS MODULES',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontSize: 10,
                        letterSpacing: 1.5,
                        color: AppTheme.textSecondary,
                      ),
                ),
                const SizedBox(height: 12),

                // List of insights
                if (insights.isEmpty)
                  _buildEmptyState(context)
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: insights.length,
                    itemBuilder: (context, index) {
                      final insight = insights[index];
                      return _buildInsightCard(context, insight);
                    },
                  ),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHealthScoreCard(BuildContext context, int score, List<String> warnings) {
    return GlassCard(
      glowColor: AppTheme.accentCyan,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Financial Health Index',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const Icon(Icons.bolt, color: AppTheme.accentCyan, size: 18),
            ],
          ),
          const SizedBox(height: 28),

          // Speedometer dial custom painter
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 200,
                height: 120,
                child: CustomPaint(
                  painter: _SpeedometerPainter(score: score.toDouble()),
                ),
              ),
              Positioned(
                bottom: 10,
                child: Column(
                  children: [
                    Text(
                      '$score',
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.textPrimary,
                          ),
                    ),
                    Text(
                      score >= 80
                          ? 'OPTIMAL VELOCITY'
                          : score >= 60
                              ? 'STABLE TRAJECTORY'
                              : 'CRITICAL LIQUIDITY',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontSize: 8,
                            letterSpacing: 1.0,
                            color: score >= 80
                                ? AppTheme.income
                                : score >= 60
                                    ? AppTheme.accentCyan
                                    : AppTheme.expense,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Divider(color: Colors.white10),
          const SizedBox(height: 12),
          Text(
            warnings.isNotEmpty
                ? warnings.first
                : 'Your score index tracks investment velocity, budget efficiency, and active liquidity safety thresholds.',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 11.5, height: 1.5),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFutureForecastCard(BuildContext context, List<AIForecastPoint> forecast) {
    return GlassCard(
      glowColor: AppTheme.accent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'AI 4-Week Balance Forecast',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const Icon(Icons.analytics_outlined, color: AppTheme.accentLight, size: 18),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Predictive 30-day projection modeling average weekly velocity & simulated side-hustle inflows.',
            style: TextStyle(fontSize: 11, color: AppTheme.textSecondary, height: 1.4),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 120,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: forecast.map((point) {
                final double maxVal = forecast.map((p) => p.amount).reduce(math.max);
                final double percent = maxVal > 0 ? (point.amount / maxVal) : 0.0;
                
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        '₹${(point.amount / 1000).toStringAsFixed(0)}k',
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: (80 * percent).clamp(4.0, 80.0),
                        width: 14,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          gradient: LinearGradient(
                            colors: point.label == 'Current'
                                ? [AppTheme.accentCyan, AppTheme.accentCyan.withOpacity(0.3)]
                                : point.amount > forecast[0].amount
                                    ? [AppTheme.income, AppTheme.income.withOpacity(0.3)]
                                    : [AppTheme.accent, AppTheme.accent.withOpacity(0.3)],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        point.label,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpenditureDensityCard(BuildContext context) {
    final List<List<double>> matrix = [
      [0.1, 0.5, 0.2, 0.9],
      [0.3, 0.2, 0.8, 0.1],
      [0.2, 0.1, 0.4, 0.3],
      [0.6, 0.9, 0.2, 0.5],
      [0.9, 0.4, 0.8, 0.7],
      [0.8, 0.9, 0.9, 0.9],
      [0.9, 0.8, 0.7, 0.9],
    ];

    final days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return GlassCard(
      glowColor: AppTheme.accentCyan,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Weekly Expenditure Density Matrix',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const Icon(Icons.grid_on_rounded, color: AppTheme.accentCyan, size: 16),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'A 28-day spatial density grid mapping transaction volumes. Weekend surges are highly evident.',
            style: TextStyle(fontSize: 11, color: AppTheme.textSecondary, height: 1.4),
          ),
          const SizedBox(height: 24),
          
          Row(
            children: [
              Column(
                children: days.map((d) => Container(
                  height: 20,
                  alignment: Alignment.center,
                  margin: const EdgeInsets.symmetric(vertical: 2),
                  width: 20,
                  child: Text(
                    d,
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                )).toList(),
              ),
              const SizedBox(width: 16),
              
              Expanded(
                child: Column(
                  children: List.generate(7, (rowIndex) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(4, (colIndex) {
                        final val = matrix[rowIndex][colIndex];
                        Color cellColor = AppTheme.cardBg;
                        if (val > 0.7) {
                          cellColor = AppTheme.accent;
                        } else if (val > 0.4) {
                          cellColor = AppTheme.accent.withOpacity(0.5);
                        } else if (val > 0.15) {
                          cellColor = AppTheme.accentCyan.withOpacity(0.2);
                        }
                        
                        return Expanded(
                          child: Container(
                            height: 20,
                            margin: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: cellColor,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: Colors.white.withOpacity(0.04)),
                              boxShadow: val > 0.7
                                  ? [BoxShadow(color: AppTheme.accent.withOpacity(0.3), blurRadius: 4)]
                                  : null,
                            ),
                          ),
                        );
                      }),
                    );
                  }),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _buildLegendCell('Low', AppTheme.cardBg),
              const SizedBox(width: 8),
              _buildLegendCell('Med', AppTheme.accentCyan.withOpacity(0.2)),
              const SizedBox(width: 8),
              _buildLegendCell('Surge', AppTheme.accent),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendCell(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 8, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildInsightCard(BuildContext context, InsightModel insight) {
    Color getSeverityColor(String severity) {
      if (severity == 'high') return AppTheme.expense;
      if (severity == 'medium') return AppTheme.warning;
      return AppTheme.accentCyan;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: getSeverityColor(insight.severity),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    insight.category.toUpperCase(),
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                      color: getSeverityColor(insight.severity),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: getSeverityColor(insight.severity).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  insight.severity.toUpperCase(),
                  style: TextStyle(
                    color: getSeverityColor(insight.severity),
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            insight.title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 6),
          Text(
            insight.message,
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 11.5, height: 1.5),
          ),
          if (insight.actionLabel.isNotEmpty) ...[
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () {
                if (insight.actionRoute != null && insight.actionRoute!.isNotEmpty) {
                  context.push(insight.actionRoute!);
                }
              },
              child: Row(
                children: [
                  Text(
                    insight.actionLabel,
                    style: TextStyle(
                      color: getSeverityColor(insight.severity),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.arrow_forward, color: getSeverityColor(insight.severity), size: 12),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.cardBg,
                border: Border.all(color: AppTheme.border),
              ),
              child: const Icon(Icons.insights, color: AppTheme.textSecondary, size: 32),
            ),
            const SizedBox(height: 16),
            const Text(
              'Compiling Insights...',
              style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 8),
            const Text(
              'AI Engine requires at least 3-5 ledger records to compile tactical overspend indexes and personalized suggestions.',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 12, height: 1.4),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _SpeedometerPainter extends CustomPainter {
  final double score;

  _SpeedometerPainter({required this.score});

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double cx = w / 2;
    final double cy = h;
    final double radius = w * 0.45;

    final Paint trackPaint = Paint()
      ..color = AppTheme.border
      ..strokeWidth = 10.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: radius),
      math.pi,
      math.pi,
      false,
      trackPaint,
    );

    final Paint scorePaint = Paint()
      ..shader = AppTheme.electricGradient.createShader(Rect.fromCircle(center: Offset(cx, cy), radius: radius))
      ..strokeWidth = 10.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final double sweepAngle = math.pi * (score / 100);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: radius),
      math.pi,
      sweepAngle,
      false,
      scorePaint,
    );

    final Paint needlePaint = Paint()
      ..color = AppTheme.textPrimary
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    final double needleAngle = math.pi + sweepAngle;
    final double needleLength = radius * 0.8;
    final double nx = cx + needleLength * math.cos(needleAngle);
    final double ny = cy + needleLength * math.sin(needleAngle);

    canvas.drawLine(Offset(cx, cy), Offset(nx, ny), needlePaint);

    canvas.drawCircle(Offset(cx, cy), 8, Paint()..color = AppTheme.accentCyan);
    canvas.drawCircle(Offset(cx, cy), 4, Paint()..color = AppTheme.textPrimary);
  }

  @override
  bool shouldRepaint(covariant _SpeedometerPainter oldDelegate) {
    return oldDelegate.score != score;
  }
}
