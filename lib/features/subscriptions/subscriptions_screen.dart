import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:vaultflow/core/theme/app_theme.dart';
import 'package:vaultflow/core/widgets/glass_card.dart';
import 'package:vaultflow/shared/models/subscription_model.dart';
import 'package:vaultflow/shared/providers/subscription_provider.dart';
import 'package:vaultflow/core/services/subscription_detector_service.dart';
import 'package:vaultflow/core/widgets/error_widget.dart';
import 'package:vaultflow/core/widgets/empty_state_widget.dart';

// FutureProvider to dynamically scan transaction logs for subscription candidates
final detectedSubscriptionsProvider = FutureProvider.autoDispose<List<DetectedSubscription>>((ref) async {
  final detector = ref.watch(subscriptionDetectorServiceProvider);
  return detector.detectSubscriptions();
});

class SubscriptionsScreen extends ConsumerStatefulWidget {
  const SubscriptionsScreen({super.key});

  @override
  ConsumerState<SubscriptionsScreen> createState() => _SubscriptionsScreenState();
}

class _SubscriptionsScreenState extends ConsumerState<SubscriptionsScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  String _selectedCycle = 'Monthly';
  DateTime _nextPayment = DateTime.now().add(const Duration(days: 30));

  final List<String> _billingCycles = ['Weekly', 'Monthly', 'Yearly'];

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _showAddSubscriptionDialog({SubscriptionModel? existingSub}) {
    if (existingSub != null) {
      _nameController.text = existingSub.name;
      _amountController.text = existingSub.amount.toStringAsFixed(0);
      _selectedCycle = existingSub.billingCycle;
      _nextPayment = existingSub.nextPayment;
    } else {
      _nameController.clear();
      _amountController.clear();
      _selectedCycle = 'Monthly';
      _nextPayment = DateTime.now().add(const Duration(days: 30));
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.elevatedCardBg,
          title: Text(
            existingSub != null ? 'Edit Subscription' : 'New Subscription',
            style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameController,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  decoration: const InputDecoration(
                    labelText: 'Service Name',
                    labelStyle: TextStyle(color: AppTheme.textSecondary),
                    enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.border)),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _amountController,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  decoration: const InputDecoration(
                    labelText: 'Subscription Amount',
                    labelStyle: TextStyle(color: AppTheme.textSecondary),
                    prefixText: '₹',
                    enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.border)),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedCycle,
                  dropdownColor: AppTheme.elevatedCardBg,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  decoration: const InputDecoration(
                    labelText: 'Billing Cycle',
                    labelStyle: TextStyle(color: AppTheme.textSecondary),
                    enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.border)),
                  ),
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() {
                        _selectedCycle = val;
                        // Dynamically adjust initial date for premium user experience
                        if (val == 'Weekly') {
                          _nextPayment = DateTime.now().add(const Duration(days: 7));
                        } else if (val == 'Monthly') {
                          _nextPayment = DateTime.now().add(const Duration(days: 30));
                        } else if (val == 'Yearly') {
                          _nextPayment = DateTime.now().add(const Duration(days: 365));
                        }
                      });
                    }
                  },
                  items: _billingCycles.map((c) {
                    return DropdownMenuItem(value: c, child: Text(c));
                  }).toList(),
                ),
                const SizedBox(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Next Renewal Date', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                  subtitle: Text(
                    DateFormat('dd MMMM yyyy').format(_nextPayment),
                    style: const TextStyle(color: AppTheme.accentCyan, fontWeight: FontWeight.bold),
                  ),
                  trailing: const Icon(Icons.calendar_month, color: AppTheme.textSecondary),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _nextPayment,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 3650)),
                    );
                    if (picked != null) {
                      setDialogState(() {
                        _nextPayment = picked;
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
                final name = _nameController.text.trim();
                final amount = double.tryParse(_amountController.text) ?? 0.0;
                
                if (name.isEmpty || amount <= 0) return;

                final notifier = ref.read(subscriptionNotifierProvider.notifier);
                
                if (existingSub != null) {
                  existingSub.name = name;
                  existingSub.amount = amount;
                  existingSub.billingCycle = _selectedCycle;
                  existingSub.nextPayment = _nextPayment;
                  await notifier.updateSubscription(existingSub);
                } else {
                  await notifier.addSubscription(
                    name: name,
                    amount: amount,
                    billingCycle: _selectedCycle,
                    nextPayment: _nextPayment,
                    icon: _detectIconName(name),
                  );
                }

                HapticFeedback.mediumImpact();
                if (mounted) {
                  Navigator.pop(context);
                }
              },
              child: Text(
                existingSub != null ? 'Update' : 'Track',
                style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _detectIconName(String name) {
    final n = name.toLowerCase();
    if (n.contains('spotify') || n.contains('music')) return 'music_note';
    if (n.contains('youtube') || n.contains('prime') || n.contains('netflix') || n.contains('hotstar') || n.contains('hulu')) return 'movie';
    if (n.contains('cloud') || n.contains('drive') || n.contains('dropbox')) return 'cloud';
    return 'movie';
  }

  @override
  Widget build(BuildContext context) {
    final subsAsync = ref.watch(subscriptionNotifierProvider);
    final detectedAsync = ref.watch(detectedSubscriptionsProvider);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Recurring Services',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSubscriptionDialog(),
        label: const Text('Add Contract', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
        icon: const Icon(Icons.add, color: AppTheme.textPrimary),
        backgroundColor: AppTheme.accentCyan,
      ),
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
                // Highlighted Audit leak banner
                subsAsync.when(
                  data: (subs) {
                    final unused = subs.where((s) => s.unusedAlert);
                    if (unused.isNotEmpty) {
                      return Column(
                        children: [
                          _buildAuditBanner(context, unused.first.name),
                          const SizedBox(height: 28),
                        ],
                      );
                    }
                    return const SizedBox();
                  },
                  loading: () => const SizedBox(),
                  error: (a, b) => const SizedBox(),
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'ACTIVE CONTRACTS',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontSize: 10,
                            letterSpacing: 1.5,
                            color: AppTheme.textSecondary,
                          ),
                    ),
                    Text(
                      'Swipe card to cancel',
                      style: TextStyle(fontSize: 10, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Active Subscriptions List
                subsAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.accentCyan)),
                  error: (err, st) => AppErrorWidget(
                    title: 'Contract Scan Failure',
                    message: 'We were unable to load your subscription contracts from the local ledger.',
                    technicalDetails: err.toString(),
                    actionLabel: 'Rescan contracts',
                    onRetry: () => ref.invalidate(subscriptionNotifierProvider),
                  ),
                  data: (subs) {
                    if (subs.isEmpty) {
                      return _buildEmptyState();
                    }
                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: subs.length,
                      itemBuilder: (context, index) {
                        final sub = subs[index];
                        return _buildSubscriptionTile(context, sub);
                      },
                    );
                  },
                ),
                const SizedBox(height: 36),

                // Real-time AI auto-detection section
                detectedAsync.when(
                  loading: () => const SizedBox(),
                  error: (e, st) => const SizedBox(),
                  data: (candidates) {
                    if (candidates.isEmpty) return const SizedBox();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AI AUTO-DETECTED CONTRACTS',
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                fontSize: 10,
                                letterSpacing: 1.5,
                                color: AppTheme.accentLight,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 12),
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: candidates.length,
                          itemBuilder: (context, index) {
                            final candidate = candidates[index];
                            return _buildDetectedTile(context, candidate);
                          },
                        ),
                      ],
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

  Widget _buildAuditBanner(BuildContext context, String unusedServiceName) {
    return GlassCard(
      glowColor: AppTheme.warning,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.warning.withOpacity(0.12),
            ),
            child: const Icon(Icons.sentiment_dissatisfied_outlined, color: AppTheme.warning, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Subscription Leak Audited',
                  style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary, fontSize: 14),
                ),
                const SizedBox(height: 6),
                Text(
                  'You have $unusedServiceName premium which has recorded 0% utility metrics in 45 days. Cancel below to stack savings.',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 11.5, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionTile(BuildContext context, SubscriptionModel sub) {
    IconData getIcon(String name) {
      final n = name.toLowerCase();
      if (n.contains('netflix')) return Icons.movie_outlined;
      if (n.contains('spotify')) return Icons.music_note_outlined;
      if (n.contains('swiggy') || n.contains('zomato')) return Icons.restaurant_menu_rounded;
      if (n.contains('cloud') || n.contains('google')) return Icons.cloud_queue;
      return Icons.tv_rounded;
    }

    Color getIconColor(String name) {
      final n = name.toLowerCase();
      if (n.contains('netflix')) return Colors.red;
      if (n.contains('spotify')) return Colors.green;
      if (n.contains('swiggy')) return Colors.orange;
      if (n.contains('cloud') || n.contains('google')) return Colors.cyan;
      return Colors.blue;
    }

    final days = sub.nextPayment.difference(DateTime.now()).inDays;

    return Dismissible(
      key: Key(sub.uid),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24.0),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: AppTheme.expense.withOpacity(0.15),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppTheme.expense.withOpacity(0.3)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.delete_sweep_outlined, color: AppTheme.expense),
            const SizedBox(width: 8),
            Text(
              'Unsubscribe',
              style: TextStyle(color: AppTheme.expense, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      onDismissed: (direction) async {
        HapticFeedback.heavyImpact();
        await ref.read(subscriptionNotifierProvider.notifier).deleteSubscription(sub.id);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: AppTheme.elevatedCardBg,
              content: Text(
                'Cancelled subscription to ${sub.name}',
                style: const TextStyle(color: AppTheme.textPrimary),
              ),
            ),
          );
        }
      },
      child: GestureDetector(
        onTap: () => _showAddSubscriptionDialog(existingSub: sub),
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppTheme.cardBg,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: sub.unusedAlert ? AppTheme.warning.withOpacity(0.3) : AppTheme.border,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: getIconColor(sub.name).withOpacity(0.12),
                    ),
                    child: Icon(
                      getIcon(sub.name),
                      color: getIconColor(sub.name),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            sub.name,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          if (sub.unusedAlert) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppTheme.warning.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'UNUSED',
                                style: TextStyle(color: AppTheme.warning, fontSize: 8, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        days > 0 ? 'Renews in $days days' : 'Renewed today',
                        style: TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '₹${sub.amount.toInt()}',
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    sub.billingCycle.toUpperCase(),
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 9, letterSpacing: 0.5),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetectedTile(BuildContext context, DetectedSubscription candidate) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.elevatedCardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.accentCyan.withOpacity(0.2)),
        boxShadow: AppTheme.premiumGlow(AppTheme.accentCyan, opacity: 0.04, radius: 10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: AppTheme.accentCyan.withOpacity(0.1),
                ),
                child: const Icon(Icons.psychology, color: AppTheme.accentCyan, size: 22),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    candidate.name,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.textPrimary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Detected from recurring transactions',
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 10),
                  ),
                ],
              ),
            ],
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentCyan,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            onPressed: () async {
              final detector = ref.read(subscriptionDetectorServiceProvider);
              await detector.approveSubscription(candidate);
              HapticFeedback.mediumImpact();
              ref.invalidate(detectedSubscriptionsProvider);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: AppTheme.elevatedCardBg,
                    content: Text('Now tracking ${candidate.name} subscription!'),
                  ),
                );
              }
            },
            child: const Text('Track', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 11)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const EmptyStateWidget(
      icon: Icons.card_membership_outlined,
      title: 'No active subscriptions',
      subtitle: 'Add subscription plans manually, or wait for the AI scanner to auto-detect recurring transaction channels.',
    );
  }
}
