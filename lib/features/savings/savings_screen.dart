import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:vaultflow/core/theme/app_theme.dart';
import 'package:vaultflow/core/widgets/glass_card.dart';
import 'package:vaultflow/shared/models/savings_goal_model.dart';
import 'package:vaultflow/shared/providers/savings_provider.dart';
import 'package:vaultflow/shared/providers/transaction_provider.dart';
import 'package:vaultflow/core/widgets/error_widget.dart';
import 'package:vaultflow/core/widgets/empty_state_widget.dart';

class SavingsScreen extends ConsumerStatefulWidget {
  const SavingsScreen({super.key});

  @override
  ConsumerState<SavingsScreen> createState() => _SavingsScreenState();
}

class _SettingsGoalForm {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController targetController = TextEditingController();
  DateTime deadline = DateTime.now().add(const Duration(days: 365));
  String category = 'Emergency Fund';
}

class _SavingsScreenState extends ConsumerState<SavingsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _sweepController;
  String? _animatingGoalId;
  final _goalForm = _SettingsGoalForm();
  final TextEditingController _sweepInputController = TextEditingController(text: '5000');

  final List<String> _goalCategories = [
    'Emergency Fund',
    'Retirement',
    'Travel & Leisure',
    'Gadgets & Tech',
    'Vehicles',
    'Property & Home',
  ];

  @override
  void initState() {
    super.initState();
    _sweepController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void dispose() {
    _sweepController.dispose();
    _sweepInputController.dispose();
    _goalForm.nameController.dispose();
    _goalForm.targetController.dispose();
    super.dispose();
  }

  Future<void> _triggerAutoSave(SavingsGoalModel goal) async {
    _sweepInputController.text = '5000'; // reset default suggestion
    final double? sweepAmount = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.elevatedCardBg,
        title: const Text('Sweep Cash to Vault', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Transfer liquidity from your cash wallet to "${goal.name}".', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
            const SizedBox(height: 16),
            TextFormField(
              controller: _sweepInputController,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: const InputDecoration(
                labelText: 'Contribution Amount',
                labelStyle: TextStyle(color: AppTheme.textSecondary),
                prefixText: '₹',
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.border)),
              ),
              keyboardType: TextInputType.number,
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentCyan),
            onPressed: () {
              final val = double.tryParse(_sweepInputController.text) ?? 0.0;
              Navigator.pop(context, val > 0 ? val : null);
            },
            child: const Text('Confirm', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (sweepAmount == null) return;

    HapticFeedback.vibrate();
    setState(() {
      _animatingGoalId = goal.uid;
    });

    _sweepController.forward(from: 0.0).then((_) async {
      final savingsNotifier = ref.read(savingsNotifierProvider.notifier);
      final transactionNotifier = ref.read(transactionNotifierProvider.notifier);

      // 1. Add savings goal contribution record
      await savingsNotifier.contribute(goal.uid, sweepAmount);
      
      // 2. Reflect cash outflow transaction in ledger
      await transactionNotifier.addTransaction(
        title: 'Vault Transfer: ${goal.name}',
        amount: sweepAmount,
        category: 'Investments',
        date: DateTime.now(),
        isIncome: false,
        icon: 'trending_up',
        tags: ['Savings-Sweep', goal.name],
        note: 'Automated swept deposit to passsive yield vault.',
      );

      setState(() {
        _animatingGoalId = null;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.elevatedCardBg,
            duration: const Duration(seconds: 2),
            content: Row(
              children: [
                const Icon(Icons.stars, color: AppTheme.income, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Swept ₹${sweepAmount.toInt()} to ${goal.name}!',
                  style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        );
      }
    });
  }

  void _showAddGoalDialog({SavingsGoalModel? existingGoal}) {
    if (existingGoal != null) {
      _goalForm.nameController.text = existingGoal.name;
      _goalForm.targetController.text = existingGoal.targetAmount.toStringAsFixed(0);
      _goalForm.deadline = existingGoal.deadline;
      _goalForm.category = existingGoal.category;
    } else {
      _goalForm.nameController.clear();
      _goalForm.targetController.clear();
      _goalForm.deadline = DateTime.now().add(const Duration(days: 365));
      _goalForm.category = _goalCategories.first;
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.elevatedCardBg,
          title: Text(
            existingGoal != null ? 'Edit Savings Vault' : 'New Savings Vault',
            style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _goalForm.nameController,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  decoration: const InputDecoration(
                    labelText: 'Vault Name',
                    labelStyle: TextStyle(color: AppTheme.textSecondary),
                    enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.border)),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _goalForm.category,
                  dropdownColor: AppTheme.elevatedCardBg,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    labelStyle: TextStyle(color: AppTheme.textSecondary),
                    enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.border)),
                  ),
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() {
                        _goalForm.category = val;
                      });
                    }
                  },
                  items: _goalCategories.map((c) {
                    return DropdownMenuItem(value: c, child: Text(c));
                  }).toList(),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _goalForm.targetController,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  decoration: const InputDecoration(
                    labelText: 'Target Amount',
                    labelStyle: TextStyle(color: AppTheme.textSecondary),
                    prefixText: '₹',
                    enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.border)),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Deadline Date', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                  subtitle: Text(
                    DateFormat('dd MMMM yyyy').format(_goalForm.deadline),
                    style: const TextStyle(color: AppTheme.accentCyan, fontWeight: FontWeight.bold),
                  ),
                  trailing: const Icon(Icons.calendar_month, color: AppTheme.textSecondary),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _goalForm.deadline,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 3650)),
                    );
                    if (picked != null) {
                      setDialogState(() {
                        _goalForm.deadline = picked;
                      });
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentCyan),
              onPressed: () async {
                final name = _goalForm.nameController.text.trim();
                final target = double.tryParse(_goalForm.targetController.text) ?? 0.0;
                
                if (name.isEmpty || target <= 0) return;

                final notifier = ref.read(savingsNotifierProvider.notifier);
                
                if (existingGoal != null) {
                  existingGoal.name = name;
                  existingGoal.targetAmount = target;
                  existingGoal.deadline = _goalForm.deadline;
                  existingGoal.category = _goalForm.category;
                  await notifier.updateGoal(existingGoal);
                } else {
                  await notifier.addGoal(
                    name: name,
                    targetAmount: target,
                    category: _goalForm.category,
                    deadline: _goalForm.deadline,
                  );
                }

                HapticFeedback.mediumImpact();
                if (mounted) {
                  Navigator.pop(context);
                }
              },
              child: Text(
                existingGoal != null ? 'Update' : 'Create',
                style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(SavingsGoalModel goal) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.elevatedCardBg,
        title: const Text('Close Savings Vault', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to close "${goal.name}" permanently? All contribution stats will be deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.expense),
            onPressed: () async {
              await ref.read(savingsNotifierProvider.notifier).deleteGoal(goal.id);
              HapticFeedback.mediumImpact();
              if (mounted) {
                Navigator.pop(context);
              }
            },
            child: const Text('Close Vault', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final goalsAsync = ref.watch(savingsNotifierProvider);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddGoalDialog(),
        label: const Text('New Vault', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
        icon: const Icon(Icons.add, color: AppTheme.textPrimary),
        backgroundColor: AppTheme.accentCyan,
      ),
      body: Stack(
        children: [
          // Decorative background glow
          Positioned(
            top: -size.height * 0.15,
            left: -size.width * 0.2,
            child: Container(
              width: size.width * 0.9,
              height: size.width * 0.9,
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
                  'Automated Vaults',
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                Text(
                  'Accumulate liquidity passively in yield vaults.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                ),
                const SizedBox(height: 28),

                goalsAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.accentCyan)),
                  error: (err, st) => AppErrorWidget(
                    title: 'Vault Scan Anomaly',
                    message: 'We were unable to load your automated yield vaults from the local ledger database.',
                    technicalDetails: err.toString(),
                    actionLabel: 'Re-scan vaults',
                    onRetry: () => ref.invalidate(savingsNotifierProvider),
                  ),
                  data: (goals) {
                    if (goals.isEmpty) {
                      return _buildEmptyState();
                    }
                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: goals.length,
                      itemBuilder: (context, index) {
                        final goal = goals[index];
                        final isAnimating = _animatingGoalId == goal.uid;
                        return _buildGoalCard(goal, isAnimating);
                      },
                    );
                  },
                ),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalCard(SavingsGoalModel goal, bool isAnimating) {
    final double progress = goal.progress;
    final int daysLeft = goal.daysLeft;

    return GestureDetector(
      onTap: () => _showAddGoalDialog(existingGoal: goal),
      onLongPress: () => _confirmDelete(goal),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppTheme.border),
        ),
        child: Row(
          children: [
            // Circular Progress Meter Ring using CustomPainter
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 90,
                  height: 90,
                  child: CustomPaint(
                    painter: _GoalRingPainter(
                      progress: progress,
                      sweepProgress: isAnimating ? _sweepController.value : 0.0,
                    ),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${(progress * 100).toInt()}%',
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                    ),
                    Text(
                      'saved',
                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 8, letterSpacing: 0.5),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(width: 24),

            // Detail details and Sweep simulator action
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    goal.name,
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        '₹${goal.currentAmount.toInt().toString()}',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary, fontSize: 13),
                      ),
                      const Text(' / ', style: TextStyle(color: AppTheme.textSecondary)),
                      Text(
                        '₹${goal.targetAmount.toInt().toString()}',
                        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.timer_outlined, color: AppTheme.accentCyan, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        '$daysLeft days left',
                        style: const TextStyle(color: AppTheme.accentCyan, fontSize: 11, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Quick Sweep Simulator Button
                  GestureDetector(
                    onTap: () => _triggerAutoSave(goal),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppTheme.elevatedCardBg,
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isAnimating ? Icons.cached_rounded : Icons.bolt,
                            color: AppTheme.accentLight,
                            size: 14,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isAnimating ? 'Sweeping...' : 'Sweep Cash',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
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
      ),
    );
  }

  Widget _buildEmptyState() {
    return const EmptyStateWidget(
      icon: Icons.savings_outlined,
      title: 'No active passive vaults',
      subtitle: 'Passive sweep-saving construct. Automatically sweeps your surplus cash to dedicated milestones with extra yields.',
    );
  }
}

class _GoalRingPainter extends CustomPainter {
  final double progress;
  final double sweepProgress;

  _GoalRingPainter({required this.progress, required this.sweepProgress});

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double cx = w / 2;
    final double cy = h / 2;
    final double radius = w * 0.45;

    final Paint trackPaint = Paint()
      ..color = AppTheme.border
      ..strokeWidth = 6.0
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(Offset(cx, cy), radius, trackPaint);

    final Paint progressPaint = Paint()
      ..shader = AppTheme.accentGradient.createShader(Rect.fromCircle(center: Offset(cx, cy), radius: radius))
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      progressPaint,
    );

    if (sweepProgress > 0 && sweepProgress < 1.0) {
      final Paint sweepPaint = Paint()
        ..color = AppTheme.accentCyan.withOpacity(0.5 * (1 - sweepProgress))
        ..strokeWidth = 6.0 + 8.0 * sweepProgress
        ..style = PaintingStyle.stroke;

      canvas.drawCircle(Offset(cx, cy), radius, sweepPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _GoalRingPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.sweepProgress != sweepProgress;
  }
}
