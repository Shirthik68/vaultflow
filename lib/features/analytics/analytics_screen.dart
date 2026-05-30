import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultflow/core/theme/app_theme.dart';
import 'package:vaultflow/core/widgets/glass_card.dart';
import 'package:vaultflow/core/widgets/cinematic_motion.dart';
import 'package:fl_chart/fl_chart.dart';

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen>
    with SingleTickerProviderStateMixin {
  int _activeChartIndex = 0; // 0 = Cashflow, 1 = Category Donut
  String _selectedTimeline = 'Monthly';
  late AnimationController _chartRevealController;
  late Animation<double> _chartRevealAnimation;

  @override
  void initState() {
    super.initState();
    _chartRevealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _chartRevealAnimation = CurvedAnimation(
      parent: _chartRevealController,
      curve: SpringPresets.soft,
    );
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _chartRevealController.forward();
    });
  }

  @override
  void dispose() {
    _chartRevealController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // Background Glows
          Positioned(
            top: size.height * 0.15,
            right: -size.width * 0.3,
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
              padding: const EdgeInsets.all(20.0),
              children: [
                // Top Custom Header — Staggered
                StaggeredEntrance(
                  index: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'AI Quantum Trends',
                        style: Theme.of(context).textTheme.displayMedium?.copyWith(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      _buildTimelineSelector(),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Dual Tab Switcher — Staggered
                StaggeredEntrance(
                  index: 1,
                  child: Row(
                    children: [
                      _buildTabSelector('Cashflow Forecast', _activeChartIndex == 0, () {
                        setState(() => _activeChartIndex = 0);
                        _chartRevealController.forward(from: 0.0);
                      }),
                      const SizedBox(width: 12),
                      _buildTabSelector('Core Breakdown', _activeChartIndex == 1, () {
                        setState(() => _activeChartIndex = 1);
                        _chartRevealController.forward(from: 0.0);
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Premium Interactive Charts — Staggered + Animated
                StaggeredEntrance(
                  index: 2,
                  child: _activeChartIndex == 0 ? _buildCashflowChart() : _buildBreakdownChart(),
                ),
                const SizedBox(height: 28),

                // Cashflow Predictor Metrics — Staggered
                StaggeredEntrance(
                  index: 3,
                  child: _buildAnalyticsMetrics(),
                ),
                const SizedBox(height: 28),

                // Spend Heatmap — Staggered
                StaggeredEntrance(
                  index: 4,
                  child: _buildSpendHeatmap(),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          Text(
            _selectedTimeline,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.keyboard_arrow_down, size: 14, color: AppTheme.accentLight),
        ],
      ),
    );
  }

  Widget _buildTabSelector(String title, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(vertical: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? AppTheme.accent.withOpacity(0.1) : AppTheme.cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: active ? AppTheme.accent : AppTheme.border,
            ),
          ),
          child: Text(
            title,
            style: TextStyle(
              color: active ? AppTheme.textPrimary : AppTheme.textSecondary,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCashflowChart() {
    return GlassCard(
      glowColor: AppTheme.accentCyan,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PROJECTION RANGE',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontSize: 9,
                          letterSpacing: 1.5,
                          color: AppTheme.textSecondary,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '₹1,75,000 max',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              const Row(
                children: [
                  Icon(Icons.circle, color: AppTheme.accent, size: 8),
                  SizedBox(width: 4),
                  Text('Spent', style: TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                  SizedBox(width: 12),
                  Icon(Icons.circle, color: AppTheme.accentCyan, size: 8),
                  SizedBox(width: 4),
                  Text('Forecast', style: TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 28),
          SizedBox(
            height: 180,
            child: AnimatedBuilder(
              animation: _chartRevealAnimation,
              builder: (context, child) {
                return Opacity(
                  opacity: _chartRevealAnimation.value.clamp(0.0, 1.0),
                  child: RepaintBoundary(
                    child: LineChart(
                      LineChartData(
                        gridData: const FlGridData(show: false),
                        titlesData: FlTitlesData(
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];
                                if (value.toInt() >= 0 && value.toInt() < months.length) {
                                  return Text(
                                    months[value.toInt()],
                                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 10),
                                  );
                                }
                                return const Text('');
                              },
                              reservedSize: 22,
                            ),
                          ),
                          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                        borderData: FlBorderData(show: false),
                        lineBarsData: [
                          // Actual Spent Curve
                          LineChartBarData(
                            spots: const [
                              FlSpot(0, 4.5),
                              FlSpot(1, 3.2),
                              FlSpot(2, 5.8),
                              FlSpot(3, 4.2),
                              FlSpot(4, 6.5),
                              FlSpot(5, 5.0),
                            ],
                            isCurved: true,
                            gradient: AppTheme.accentGradient,
                            barWidth: 4,
                            dotData: FlDotData(
                              show: _chartRevealAnimation.value > 0.85,
                              getDotPainter: (spot, percent, barData, index) {
                                return FlDotCirclePainter(
                                  radius: 4,
                                  color: AppTheme.accent,
                                  strokeWidth: 2,
                                  strokeColor: Colors.white.withOpacity(0.3),
                                );
                              },
                            ),
                            belowBarData: BarAreaData(
                              show: true,
                              gradient: LinearGradient(
                                colors: [
                                  AppTheme.accent.withOpacity(0.15 * _chartRevealAnimation.value),
                                  Colors.transparent,
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                          // Dotted AI Forecast
                          LineChartBarData(
                            spots: const [
                              FlSpot(4, 6.5),
                              FlSpot(5, 5.0),
                              FlSpot(6, 7.8),
                              FlSpot(7, 8.5),
                            ],
                            isCurved: true,
                            color: AppTheme.accentCyan,
                            barWidth: 3,
                            isStrokeCapRound: true,
                            dashArray: [6, 4],
                            dotData: FlDotData(
                              show: _chartRevealAnimation.value > 0.9,
                              getDotPainter: (spot, percent, barData, index) {
                                return FlDotCirclePainter(
                                  radius: 3,
                                  color: AppTheme.accentCyan,
                                  strokeWidth: 1.5,
                                  strokeColor: Colors.white.withOpacity(0.4),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdownChart() {
    return GlassCard(
      glowColor: AppTheme.accent,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Category Spends',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16),
              ),
              const Icon(Icons.pie_chart_outline, color: AppTheme.accent, size: 18),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 180,
            child: RepaintBoundary(
              child: PieChart(
                PieChartData(
                  sectionsSpace: 6,
                  centerSpaceRadius: 50,
                  sections: [
                    PieChartSectionData(
                      value: 40,
                      color: Colors.purple,
                      title: 'Food',
                      radius: 20,
                      titleStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    PieChartSectionData(
                      value: 25,
                      color: Colors.green,
                      title: 'SIP',
                      radius: 20,
                      titleStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    PieChartSectionData(
                      value: 15,
                      color: Colors.cyan,
                      title: 'Subs',
                      radius: 20,
                      titleStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    PieChartSectionData(
                      value: 20,
                      color: Colors.blue,
                      title: 'Uber',
                      radius: 20,
                      titleStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsMetrics() {
    return Row(
      children: [
        _buildMetricBox('Average / day', '₹1,520', Icons.timelapse, Colors.purple),
        const SizedBox(width: 16),
        _buildMetricBox('Savings Rate', '72%', Icons.shield_outlined, Colors.green),
      ],
    );
  }

  Widget _buildMetricBox(String title, String val, IconData icon, Color col) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary, fontWeight: FontWeight.w600),
                ),
                Icon(icon, color: col, size: 16),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              val,
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpendHeatmap() {
    // 7x4 spend heatmap grid
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Velocity Matrix',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16),
              ),
              Text(
                'Last 4 Weeks',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: 28,
            itemBuilder: (context, index) {
              // Generate spend frequencies with opacity blocks
              double opacity = 0.05;
              if (index % 3 == 0) opacity = 0.2;
              if (index % 5 == 0) opacity = 0.5;
              if (index == 7 || index == 14) opacity = 0.9;
              return TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.0, end: 1.0),
                duration: Duration(milliseconds: 300 + (index * 30)),
                curve: SpringPresets.stiff,
                builder: (context, scale, child) {
                  return Transform.scale(
                    scale: scale,
                    child: child,
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    color: AppTheme.accent.withOpacity(opacity),
                    boxShadow: opacity > 0.5
                        ? [
                            BoxShadow(
                              color: AppTheme.accent.withOpacity(opacity * 0.3),
                              blurRadius: 6,
                              spreadRadius: 0,
                            ),
                          ]
                        : null,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          const Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text('Quiet', style: TextStyle(fontSize: 9, color: AppTheme.textSecondary)),
              SizedBox(width: 4),
              _ColorDot(opacity: 0.1),
              SizedBox(width: 2),
              _ColorDot(opacity: 0.4),
              SizedBox(width: 2),
              _ColorDot(opacity: 0.9),
              SizedBox(width: 4),
              Text('Heavy', style: TextStyle(fontSize: 9, color: AppTheme.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}

class _ColorDot extends StatelessWidget {
  final double opacity;
  const _ColorDot({required this.opacity});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: AppTheme.accent.withOpacity(opacity),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
