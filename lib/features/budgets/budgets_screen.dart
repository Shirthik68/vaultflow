import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultflow/core/theme/app_theme.dart';
import 'package:vaultflow/core/widgets/glass_card.dart';
import 'package:vaultflow/shared/models/budget_model.dart';
import 'package:vaultflow/shared/providers/budget_provider.dart';
import 'package:vaultflow/core/services/ai_engine_service.dart';
import 'package:vaultflow/core/widgets/error_widget.dart';
import 'package:vaultflow/core/widgets/empty_state_widget.dart';

class BudgetsScreen extends ConsumerStatefulWidget {
  const BudgetsScreen({super.key});

  @override
  ConsumerState<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends ConsumerState<BudgetsScreen> {
  final TextEditingController _limitController = TextEditingController();
  String _selectedCategory = 'Food & Dining';

  final List<String> _availableCategories = [
    'Food & Dining',
    'Transport',
    'Subscriptions',
    'Investments',
    'Utilities',
    'Shopping'
  ];

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  void _showAddBudgetDialog({BudgetModel? existingBudget}) {
    if (existingBudget != null) {
      _selectedCategory = existingBudget.category;
      _limitController.text = existingBudget.limitAmount.toStringAsFixed(0);
    } else {
      _selectedCategory = _availableCategories.first;
      _limitController.clear();
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.elevatedCardBg,
          title: Text(
            existingBudget != null ? 'Edit Budget limit' : 'Create Budget Limit',
            style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (existingBudget == null) ...[
                DropdownButtonFormField<String>(
                  value: _selectedCategory,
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
                        _selectedCategory = val;
                      });
                    }
                  },
                  items: _availableCategories.map((c) {
                    return DropdownMenuItem(value: c, child: Text(c));
                  }).toList(),
                ),
                const SizedBox(height: 16),
              ] else ...[
                Text(
                  'Editing limit for ${existingBudget.category}',
                  style: const TextStyle(color: AppTheme.accentCyan, fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 16),
              ],
              TextFormField(
                controller: _limitController,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Monthly Limit Amount',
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
              onPressed: () async {
                final limit = double.tryParse(_limitController.text) ?? 0.0;
                if (limit <= 0) return;

                final notifier = ref.read(budgetNotifierProvider.notifier);
                
                if (existingBudget != null) {
                  existingBudget.limitAmount = limit;
                  await notifier.updateBudget(existingBudget);
                } else {
                  final colorMap = {
                    'food & dining': 0xFF9C27B0,
                    'investments': 0xFF4CAF50,
                    'subscriptions': 0xFF00BCD4,
                    'transport': 0xFF2196F3,
                    'utilities': 0xFFFF9800,
                    'shopping': 0xFF009688,
                  };
                  final colorValue = colorMap[_selectedCategory.toLowerCase()] ?? 0xFF7C3AED;

                  await notifier.addBudget(
                    category: _selectedCategory,
                    limitAmount: limit,
                    colorValue: colorValue,
                  );
                }

                HapticFeedback.mediumImpact();
                if (mounted) {
                  Navigator.pop(context);
                }
              },
              child: Text(
                existingBudget != null ? 'Update' : 'Create',
                style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BudgetModel budget) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.elevatedCardBg,
        title: const Text('Remove Budget Limit', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to delete your monthly budget limit for ${budget.category}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.expense),
            onPressed: () async {
              await ref.read(budgetNotifierProvider.notifier).deleteBudget(budget.id);
              HapticFeedback.mediumImpact();
              if (mounted) {
                Navigator.pop(context);
              }
            },
            child: const Text('Delete', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final budgetsAsync = ref.watch(budgetNotifierProvider);
    final warnings = ref.watch(aiEngineServiceProvider).getActiveOverspendingBanners();
    final size = MediaQuery.of(context).size;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddBudgetDialog(),
        label: const Text('Create Limit', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
        icon: const Icon(Icons.add, color: AppTheme.textPrimary),
        backgroundColor: AppTheme.accentCyan,
      ),
      body: Stack(
        children: [
          // Ambient Glow
          Positioned(
            bottom: size.height * 0.1,
            right: -size.width * 0.2,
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
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
              children: [
                // Header
                Text(
                  'Vault Limits',
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                Text(
                  'Establish guardrails. Stay liquid.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                ),
                const SizedBox(height: 28),

                // Real-time dynamic overspending alert banner
                if (warnings.isNotEmpty) ...[
                  _buildWarningBanner(context, warnings.first),
                  const SizedBox(height: 28),
                ],

                // Budget item progress bars
                Text(
                  'ACTIVE GUARDRAILS',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontSize: 10,
                        letterSpacing: 1.5,
                        color: AppTheme.textSecondary,
                      ),
                ),
                const SizedBox(height: 12),

                budgetsAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.accentCyan)),
                  error: (err, st) => AppErrorWidget(
                    title: 'Guardrail Retrieve Failure',
                    message: 'We were unable to load your budget guardrails from secure storage.',
                    technicalDetails: err.toString(),
                    actionLabel: 'Re-fetch guardrails',
                    onRetry: () => ref.invalidate(budgetNotifierProvider),
                  ),
                  data: (budgets) {
                    if (budgets.isEmpty) {
                      return _buildEmptyState();
                    }
                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: budgets.length,
                      itemBuilder: (context, index) {
                        final budget = budgets[index];
                        return _buildBudgetCard(context, budget);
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

  Widget _buildWarningBanner(BuildContext context, String warningText) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.elevatedCardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.expense.withOpacity(0.3)),
        boxShadow: AppTheme.premiumGlow(AppTheme.expense, opacity: 0.08, radius: 15),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.expense.withOpacity(0.12),
            ),
            child: const Icon(Icons.warning_amber_rounded, color: AppTheme.expense, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Critical Limit Alert',
                  style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  warningText,
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 11, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetCard(BuildContext context, BudgetModel budget) {
    final double progress = budget.progress;
    final bool isNear = budget.isNearLimit;
    final Color progressColor = isNear ? AppTheme.expense : AppTheme.accent;

    return GestureDetector(
      onTap: () => _showAddBudgetDialog(existingBudget: budget),
      onLongPress: () => _confirmDelete(budget),
      child: Container(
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
                Text(
                  budget.category,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                RichText(
                  text: TextSpan(
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 13),
                    children: [
                      TextSpan(
                        text: '₹${budget.spentAmount.toInt()} ',
                        style: TextStyle(fontWeight: FontWeight.w900, color: progressColor),
                      ),
                      const TextSpan(text: '/ ', style: TextStyle(color: AppTheme.textSecondary)),
                      TextSpan(
                        text: '₹${budget.limitAmount.toInt()}',
                        style: const TextStyle(color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Custom animated progressive bar
            Stack(
              children: [
                Container(
                  height: 8,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: AppTheme.border,
                  ),
                ),
                LayoutBuilder(
                  builder: (context, constraints) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 1000),
                      curve: Curves.fastOutSlowIn,
                      height: 8,
                      width: constraints.maxWidth * progress,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        gradient: LinearGradient(
                          colors: [
                            progressColor.withOpacity(0.6),
                            progressColor,
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: progressColor.withOpacity(0.4),
                            blurRadius: 6,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Smart Recommendation Row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.psychology, color: AppTheme.accentCyan, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    budget.aiRecommendation != null && budget.aiRecommendation!.isNotEmpty
                        ? budget.aiRecommendation!
                        : 'Keep transacting cleanly in this segment to compile dynamic recommendations.',
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11.5, height: 1.4),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const EmptyStateWidget(
      icon: Icons.rule_folder_outlined,
      title: 'No active budget limits',
      subtitle: 'Establish guardrail limits for your high-spending segments to prevent cash overspending alert breaches.',
    );
  }
}
