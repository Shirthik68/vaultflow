import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vaultflow/core/theme/app_theme.dart';
import 'package:vaultflow/core/widgets/glass_card.dart';
import 'package:vaultflow/core/widgets/animated_counter.dart';
import 'package:vaultflow/core/widgets/cinematic_motion.dart';
import 'package:vaultflow/shared/providers/finance_provider.dart';
import 'package:vaultflow/shared/providers/settings_provider.dart';
import 'package:vaultflow/shared/providers/transaction_provider.dart';
import 'package:vaultflow/shared/models/transaction_model.dart';
import 'package:vaultflow/features/profile/profile_screen.dart';
import 'package:vaultflow/features/subscriptions/subscriptions_screen.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:vaultflow/core/services/permission_service.dart';
import 'package:vaultflow/core/services/sms_parser_service.dart';
import 'package:vaultflow/core/services/notification_service.dart';
import 'package:vaultflow/features/transactions/add_transaction_bottom_sheet.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:vaultflow/shared/providers/connectivity_provider.dart';
import 'package:vaultflow/shared/providers/savings_provider.dart';
import 'package:vaultflow/shared/providers/subscription_provider.dart';
import 'package:vaultflow/shared/models/savings_goal_model.dart';
import 'package:vaultflow/shared/models/subscription_model.dart';
import 'package:vaultflow/shared/models/insight_model.dart';
import 'package:vaultflow/core/services/ai_engine_service.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }
  bool _showAIChat = false;
  final TextEditingController _aiChatController = TextEditingController();
  final List<Map<String, String>> _aiChatMessages = [
    {
      'sender': 'ai',
      'message': 'Good evening Shirthik! I noticed you spent ₹1,250 on food delivery today. You have ₹2,550 left in your Food & Dining budget.'
    }
  ];
  String? _simulatedNotificationText;
  bool _showSimulatedBanner = false;

  void _showSimulationBanner(String message) {
    HapticFeedback.lightImpact();
    setState(() {
      _simulatedNotificationText = message;
      _showSimulatedBanner = true;
    });
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        setState(() {
          _showSimulatedBanner = false;
        });
      }
    });
  }

  void _sendAIChatMessage() {
    if (_aiChatController.text.trim().isEmpty) return;
    setState(() {
      final userText = _aiChatController.text;
      _aiChatMessages.add({
        'sender': 'user',
        'message': userText,
      });
      final query = userText.toLowerCase();
      _aiChatController.clear();

      // Retrieve live sandboxed database and AI engine metrics
      final finance = ref.read(financeProvider);
      final aiService = ref.read(aiEngineServiceProvider);

      String reply = "";

      // 1. Financial Health Score & Monthly Telemetry Report
      if (query.contains('score') || query.contains('health') || query.contains('report') || 
          query.contains('summary') || query.contains('how am i') || query.contains('status')) {
        final score = aiService.calculateFinancialHealthScore();
        final report = aiService.getMonthlyReport();
        reply = "Your Financial Health Score is **$score/100**.\n\n$report";
      }
      
      // 2. Spending Analytics / Live Category Breakdown
      else if (query.contains('spend') || query.contains('expense') || query.contains('spending') || 
               query.contains('zomato') || query.contains('swiggy') || query.contains('food') || 
               query.contains('shopping')) {
        double totalFood = 0;
        double totalShopping = 0;
        double totalTransport = 0;
        double totalOther = 0;
        double totalSpent = 0;
        
        for (final txn in finance.transactions) {
          if (!txn.isIncome) {
            totalSpent += txn.amount;
            final cat = txn.category.toLowerCase();
            if (cat.contains('food')) totalFood += txn.amount;
            else if (cat.contains('shop')) totalShopping += txn.amount;
            else if (cat.contains('trans') || cat.contains('car') || cat.contains('fuel')) totalTransport += txn.amount;
            else totalOther += txn.amount;
          }
        }

        if (totalSpent == 0) {
          reply = "Your sandboxed local ledger shows ₹0.00 in expenses this month. Manual additions, SMS updates, or OCR camera scans will update this instantly.";
        } else {
          final buffer = StringBuffer();
          buffer.writeln("Based on your actual local database ledger:");
          buffer.writeln("- **Total Spent This Month:** ₹${totalSpent.toStringAsFixed(2)}");
          if (totalFood > 0) buffer.writeln("- **Food & Dining:** ₹${totalFood.toStringAsFixed(2)}");
          if (totalShopping > 0) buffer.writeln("- **Shopping:** ₹${totalShopping.toStringAsFixed(2)}");
          if (totalTransport > 0) buffer.writeln("- **Transport:** ₹${totalTransport.toStringAsFixed(2)}");
          if (totalOther > 0) buffer.writeln("- **Other Categories:** ₹${totalOther.toStringAsFixed(2)}");
          
          // Add late-night insights if any
          final lateNight = aiService.detectLateNightImpulseSpending();
          if (lateNight.isNotEmpty) {
            final totalLate = lateNight.fold<double>(0.0, (sum, txn) => sum + txn.amount);
            buffer.writeln("\n⚠️ **Telemetry Warning:** We've detected ₹${totalLate.toStringAsFixed(2)} in late-night impulse spending between 12 AM and 5 AM. Consider setting up a budget cooler.");
          }
          
          reply = buffer.toString();
        }
      }
      
      // 3. Savings Progress & Emergency Shield Milestones
      else if (query.contains('save') || query.contains('saving') || query.contains('goal') || 
               query.contains('emergency') || query.contains('shield') || query.contains('reserve')) {
        final goals = finance.savingsGoals;
        if (goals.isEmpty) {
          reply = "You don't have any savings goals configured yet. Swipe to the Savings tab to set up a new target and allocate emergency shielding!";
        } else {
          final totalSavings = goals.fold<double>(0.0, (sum, g) => sum + g.currentAmount);
          final buffer = StringBuffer();
          buffer.writeln("Here is your active savings progress tracker:");
          buffer.writeln("- **Total Reserves Accumulated:** ₹${totalSavings.toStringAsFixed(2)}");
          buffer.writeln("\n**Active Targets:**");
          for (final g in goals) {
            final pct = g.targetAmount > 0 ? (g.currentAmount / g.targetAmount * 100) : 0.0;
            buffer.writeln("🎯 **${g.name}:** ₹${g.currentAmount.toStringAsFixed(0)} / ₹${g.targetAmount.toStringAsFixed(0)} (${pct.toStringAsFixed(0)}% complete)");
          }
          reply = buffer.toString();
        }
      }
      
      // 4. Recurring Subscription Tracker
      else if (query.contains('subscription') || query.contains('netflix') || query.contains('spotify') || 
               query.contains('prime') || query.contains('recurring') || query.contains('unused')) {
        final subs = finance.subscriptions;
        if (subs.isEmpty) {
          reply = "Your local registry has no active monthly subscriptions. The engine automatically scans SMS and notifications to flag hidden recurrences, or you can add them manually.";
        } else {
          final totalCost = subs.fold<double>(0.0, (sum, s) => sum + s.amount);
          final buffer = StringBuffer();
          buffer.writeln("Found **${subs.length} active subscriptions** totalling **₹${totalCost.toStringAsFixed(2)}/mo**:");
          for (final s in subs) {
            final cycle = s.billingCycle.toUpperCase();
            buffer.writeln("- 💳 **${s.name}**: ₹${s.amount.toStringAsFixed(2)} ($cycle) — Next bill: ${s.nextPayment.day}/${s.nextPayment.month}/${s.nextPayment.year}");
          }
          
          // Check for unused subscription alerts
          final unusedAlerts = subs.where((s) => s.unusedAlert).toList();
          if (unusedAlerts.isNotEmpty) {
            buffer.writeln("\n💡 **AI Saving Recommendation:**");
            for (final s in unusedAlerts) {
              buffer.writeln("- **${s.name}** shows 0% usage utility. Cancel it to save ₹${s.amount.toStringAsFixed(0)}/mo.");
            }
          }
          reply = buffer.toString();
        }
      }
      
      // 5. Fallback Conversational Response
      else {
        final score = aiService.calculateFinancialHealthScore();
        final txnCount = finance.transactions.length;
        reply = "Hello! I am your sandboxed VaultFlow AI cockpit assistant. 🛡️\n\n"
            "Currently, your secure local balance is **₹${finance.balance.toStringAsFixed(2)}** across **$txnCount transactions**.\n\n"
            "Your Financial Health Score is **$score/100**.\n\n"
            "You can ask me questions like:\n"
            "- *'How much did I spend this month?'*\n"
            "- *'What is my savings progress?'*\n"
            "- *'List my subscriptions and bills.'*\n"
            "- *'Show my financial health report.'*";
      }

      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) {
          setState(() {
            _aiChatMessages.add({
              'sender': 'ai',
              'message': reply,
            });
          });
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final permissionState = ref.watch(permissionProvider);
    final isOnline = ref.watch(connectivityProvider).valueOrNull ?? true;
    final trackingActive = permissionState.hasSmsPermission || permissionState.hasNotificationPermission;
    final size = MediaQuery.of(context).size;

    // Greeting helper
    final greetingText = ref.watch(greetingProvider).valueOrNull ?? "Good Evening";
    final greetingParts = greetingText.split(', ');
    final greetingPrefix = greetingParts.first;
    final userName = greetingParts.length > 1 ? greetingParts.last : 'Shirthik';

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          // ── Background: multi-stop radial mesh glow ──────────────────────
          Positioned(
            top: -size.height * 0.05,
            left: -size.width * 0.2,
            child: Container(
              width: size.width * 1.0,
              height: size.width * 1.0,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.accent.withOpacity(0.10),
                    AppTheme.accentCyan.withOpacity(0.04),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),
          // Secondary cyan glow — bottom right
          Positioned(
            bottom: -size.height * 0.05,
            right: -size.width * 0.3,
            child: Container(
              width: size.width * 0.7,
              height: size.width * 0.7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.accentCyan.withOpacity(0.06),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            bottom: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20.0, 10.0, 20.0, 120.0),
              children: [
                // ── App Bar ─────────────────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const ProfileScreen()),
                            );
                          },
                          child: Hero(
                            tag: 'profile-avatar',
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: AppTheme.accentGradient,
                                boxShadow: AppTheme.premiumGlow(AppTheme.accent, opacity: 0.3, radius: 12),
                              ),
                              child: const Icon(Icons.person_rounded, color: Colors.white, size: 22),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              greetingPrefix,
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              userName,
                              style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    // Notification button with glow
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.cardBg,
                        border: Border.all(color: AppTheme.borderGlow),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.notifications_none_rounded, color: AppTheme.textPrimary, size: 20),
                        onPressed: () {},
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),

                // ── Status chips ─────────────────────────────────────────────
                if (!isOnline) ...[
                  const SizedBox(height: 14),
                  _StatusChip(
                    color: AppTheme.expense,
                    dotColor: AppTheme.expense,
                    label: 'OFFLINE MODE · SECURE LOCAL LEDGER',
                    icon: Icons.lock_outline_rounded,
                  ),
                ],

                if (trackingActive) ...[
                  const SizedBox(height: 10),
                  _StatusChip(
                    color: AppTheme.income,
                    dotColor: AppTheme.income,
                    label: [
                      if (permissionState.hasSmsPermission) 'SMS FEEDS',
                      if (permissionState.hasNotificationPermission) 'PUSH ALERTS',
                    ].join(' · ') + ' ACTIVE',
                    icon: Icons.radar_rounded,
                  ),
                ],
                const SizedBox(height: 24),

                // ── Hero Balance Card ────────────────────────────────────────
                StaggeredEntrance(
                  index: 0,
                  child: InteractiveTiltCard(
                    child: FloatingMotion(
                      amplitude: 2.5,
                      duration: const Duration(seconds: 5),
                      child: const PremiumBalanceCard(),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Quick Actions — Staggered
                StaggeredEntrance(
                  index: 1,
                  child: _buildQuickActionsRow(),
                ),
                const SizedBox(height: 28),

                // Interactive Spending Trend Chart (Weekly line chart) — Animated Draw
                StaggeredEntrance(
                  index: 2,
                  child: const SpendingVelocityChart(),
                ),
                const SizedBox(height: 28),

                // Top AI Recommendation Carousel — Staggered
                const DashboardAIRecommendationSection(),
                const SizedBox(height: 28),

                // Real-time Savings Progress Overview
                const SavingsOverviewSection(),
                const SizedBox(height: 28),

                // Upcoming Recurring Bills Alert
                const UpcomingSubscriptionsAlertSection(),
                const SizedBox(height: 28),

                // Reactive Category Analytics Grid
                const CategoryAnalyticsSection(),
                const SizedBox(height: 28),

                // Pro Simulation Toggles Card — Staggered
                StaggeredEntrance(
                  index: 4,
                  child: GlassCard(
                    glowColor: AppTheme.accentCyan,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'PRO SIMULATION SUITE',
                              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                    fontSize: 10,
                                    letterSpacing: 2.0,
                                    color: AppTheme.accentLight,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const Icon(Icons.bolt, color: AppTheme.accentCyan, size: 16),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Simulate live banking notifications to demonstrate high-performance on-device parsers without active native connections.',
                          style: TextStyle(fontSize: 11, color: AppTheme.textSecondary, height: 1.4),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: NeonRipple(
                                rippleColor: AppTheme.accent,
                                borderRadius: 12,
                                onTap: () async {
                                  if (!permissionState.hasSmsPermission) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          backgroundColor: AppTheme.elevatedCardBg,
                                          content: Text('Please enable "SMS Transaction Parsing" in settings first!'),
                                        ),
                                      );
                                    }
                                    return;
                                  }
                                  final parsed = ref.read(smsParserServiceProvider).simulateSms();
                                  if (parsed != null) {
                                    final success = await ref.read(transactionNotifierProvider.notifier).addFromParsedSource(
                                      amount: parsed.amount,
                                      merchant: parsed.merchant,
                                      category: parsed.category,
                                      isIncome: parsed.isIncome,
                                      source: 'sms',
                                      bankName: parsed.bankName,
                                      upiId: parsed.upiId,
                                      tags: parsed.tags,
                                    );
                                    if (mounted) {
                                      _showSimulationBanner(success 
                                          ? 'Simulated SMS parsed: ₹${parsed.amount} spent at ${parsed.merchant}' 
                                          : 'Simulated SMS ignored (Duplicate transaction detected)');
                                    }
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  decoration: BoxDecoration(
                                    color: trackingActive ? AppTheme.accent.withOpacity(0.2) : Colors.white10,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: trackingActive ? AppTheme.accent.withOpacity(0.5) : Colors.white10),
                                  ),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.sms_outlined, size: 16, color: AppTheme.textPrimary),
                                      SizedBox(width: 6),
                                      Text('Simulate SMS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: NeonRipple(
                                rippleColor: AppTheme.accentCyan,
                                borderRadius: 12,
                                onTap: () async {
                                  if (!permissionState.hasNotificationPermission) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          backgroundColor: AppTheme.elevatedCardBg,
                                          content: Text('Please enable "Push Notification Capture" in settings first!'),
                                        ),
                                      );
                                    }
                                    return;
                                  }
                                  final parsed = ref.read(notificationParserServiceProvider).simulateNotification();
                                  if (parsed != null) {
                                    final success = await ref.read(transactionNotifierProvider.notifier).addFromParsedSource(
                                      amount: parsed.amount,
                                      merchant: parsed.merchant,
                                      category: parsed.category,
                                      isIncome: parsed.isIncome,
                                      source: 'notification',
                                      tags: parsed.tags,
                                    );
                                    if (mounted) {
                                      _showSimulationBanner(success 
                                          ? 'Simulated Push parsed: ₹${parsed.amount} received from ${parsed.merchant}' 
                                          : 'Simulated Push ignored (Duplicate transaction detected)');
                                    }
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  decoration: BoxDecoration(
                                    color: trackingActive ? AppTheme.accentCyan.withOpacity(0.12) : Colors.white10,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: trackingActive ? AppTheme.accentCyan.withOpacity(0.4) : Colors.white10),
                                  ),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.notifications_active_outlined, size: 16, color: AppTheme.textPrimary),
                                      SizedBox(width: 6),
                                      Text('Simulate Push', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28),

                // Recent Ledger Transactions list using rebuild isolated section
                RecentLedgerSection(),
                const SizedBox(height: 80), // Padding to prevent floating buttons overlaps
              ],
            ),
          ),

          // Floating Assistant Chat Bubble — FloatingMotion
          Positioned(
            right: 20,
            bottom: 90,
            child: FloatingMotion(
              amplitude: 4.0,
              duration: const Duration(seconds: 3),
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  setState(() {
                    _showAIChat = !_showAIChat;
                  });
                },
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppTheme.electricGradient,
                    boxShadow: AppTheme.premiumGlow(AppTheme.accentCyan, opacity: 0.4, radius: 15),
                  ),
                  child: const Icon(
                    Icons.psychology,
                    color: AppTheme.textPrimary,
                    size: 28,
                  ),
                ),
              ),
            ),
          ),

          // Collapsible Holographic AI assistant interface
          if (_showAIChat)
            _buildAIOverlayPanel(size),

          // Top Notification banner drops down
          if (_showSimulatedBanner && _simulatedNotificationText != null)
            Positioned(
              top: 50,
              left: 20,
              right: 20,
              child: AnimatedOpacity(
                opacity: _showSimulatedBanner ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 300),
                child: GlassCard(
                  glowColor: AppTheme.accentCyan,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.accentCyan.withOpacity(0.12),
                        ),
                        child: const Icon(
                          Icons.radar_rounded,
                          color: AppTheme.accentCyan,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Holographic Broadcast Decoded',
                              style: TextStyle(
                                color: AppTheme.accentCyan,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _simulatedNotificationText!,
                              style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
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



  Widget _buildQuickActionsRow() {
    final actions = [
      _QuickAction(icon: Icons.mic_rounded,            label: 'Voice',  color: AppTheme.accent,
        onTap: () {
          HapticFeedback.lightImpact();
          showModalBottomSheet(
            context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
            barrierColor: Colors.black.withOpacity(0.7),
            builder: (context) => const AddTransactionBottomSheet(startVoice: true),
          );
        }),
      _QuickAction(icon: Icons.send_rounded,           label: 'Send',   color: AppTheme.accentCyan,   onTap: () {}),
      _QuickAction(icon: Icons.receipt_long_rounded,   label: 'Bills',  color: AppTheme.warning,
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SubscriptionsScreen()))),
      _QuickAction(icon: Icons.document_scanner_outlined, label: 'AI Scan', color: AppTheme.income,
        onTap: () {
          HapticFeedback.lightImpact();
          showModalBottomSheet(
            context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
            barrierColor: Colors.black.withOpacity(0.7),
            builder: (context) => const AddTransactionBottomSheet(startOcr: true),
          );
        }),
    ];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: actions.map((a) => _buildActionBtn(a)).toList(),
    );
  }

  Widget _buildActionBtn(_QuickAction action) {
    return Column(
      children: [
        GestureDetector(
          onTap: action.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: action.color.withOpacity(0.1),
              border: Border.all(color: action.color.withOpacity(0.25)),
              boxShadow: AppTheme.premiumGlow(action.color, opacity: 0.12, radius: 12),
            ),
            child: Icon(
              action.icon,
              color: action.color,
              size: 24,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          action.label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }



  Widget _buildAIOverlayPanel(Size size) {
    return Container(
      color: Colors.black.withOpacity(0.7),
      width: double.infinity,
      height: double.infinity,
      alignment: Alignment.bottomCenter,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero).animate(
          CurvedAnimation(
            parent: kAlwaysCompleteAnimation,
            curve: Curves.fastOutSlowIn,
          ),
        ),
        child: GlassCard(
          glowColor: AppTheme.accentCyan,
          borderRadius: 32,
          padding: const EdgeInsets.all(24),
          height: size.height * 0.65,
          width: double.infinity,
          child: Column(
            children: [
              // Top Drag Handle
              Container(
                width: 48,
                height: 4,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  color: AppTheme.border,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.accentCyan.withOpacity(0.12),
                        ),
                        child: const Icon(Icons.psychology, color: AppTheme.accentCyan, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Quantum AI',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppTheme.textSecondary),
                    onPressed: () {
                      setState(() {
                        _showAIChat = false;
                      });
                    },
                  ),
                ],
              ),
              const Divider(color: Colors.white10),
              const SizedBox(height: 12),

              // Chat bubbles
              Expanded(
                child: ListView.builder(
                  itemCount: _aiChatMessages.length,
                  itemBuilder: (context, index) {
                    final msg = _aiChatMessages[index];
                    final isAI = msg['sender'] == 'ai';
                    return Align(
                      alignment: isAI ? Alignment.centerLeft : Alignment.centerRight,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18).copyWith(
                            bottomLeft: isAI ? const Radius.circular(4) : const Radius.circular(18),
                            bottomRight: isAI ? const Radius.circular(18) : const Radius.circular(4),
                          ),
                          color: isAI ? AppTheme.cardBg : AppTheme.accent.withOpacity(0.2),
                          border: isAI ? Border.all(color: AppTheme.border) : null,
                        ),
                        constraints: BoxConstraints(maxWidth: size.width * 0.7),
                        child: Text(
                          msg['message']!,
                          style: TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 13.5,
                            height: 1.4,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Message Input
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _aiChatController,
                      style: const TextStyle(color: AppTheme.textPrimary),
                      decoration: InputDecoration(
                        hintText: 'Ask about spending, limits, SIPs...',
                        hintStyle: const TextStyle(color: AppTheme.textSecondary),
                        filled: true,
                        fillColor: AppTheme.cardBg,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: const BorderSide(color: AppTheme.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: const BorderSide(color: AppTheme.border),
                        ),
                      ),
                      onSubmitted: (_) => _sendAIChatMessage(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: _sendAIChatMessage,
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppTheme.accentGradient,
                      ),
                      child: const Icon(Icons.send_rounded, color: AppTheme.textPrimary, size: 20),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PulsingDot extends StatefulWidget {
  final Color color;
  const _PulsingDot({required this.color});

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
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
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.color.withOpacity(0.3 + (0.7 * _controller.value)),
            boxShadow: [
              BoxShadow(
                color: widget.color.withOpacity(0.5 * _controller.value),
                blurRadius: 6,
                spreadRadius: 2 * _controller.value,
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─── OPTIMIZED DECOUPLED STANDALONE SUB-WIDGETS ──────────────────────

class PremiumBalanceCard extends ConsumerStatefulWidget {
  const PremiumBalanceCard({super.key});
  @override
  ConsumerState<PremiumBalanceCard> createState() => _PremiumBalanceCardState();
}

class _PremiumBalanceCardState extends ConsumerState<PremiumBalanceCard> {
  bool _balanceHidden = false;

  @override
  Widget build(BuildContext context) {
    final balance     = ref.watch(balanceProvider).valueOrNull ?? 0.0;
    final totalIncome = ref.watch(totalIncomeProvider).valueOrNull ?? 0.0;
    final totalExpense= ref.watch(totalExpenseProvider).valueOrNull ?? 0.0;
    final savingRate  = totalIncome > 0 ? ((totalIncome - totalExpense) / totalIncome * 100).clamp(0, 100) : 0.0;

    return GestureDetector(
      onDoubleTap: () {
        HapticFeedback.mediumImpact();
        setState(() => _balanceHidden = !_balanceHidden);
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            ...AppTheme.premiumGlow(AppTheme.accent, opacity: 0.28, radius: 32),
            BoxShadow(
              color: Colors.black.withOpacity(0.6),
              blurRadius: 30,
              spreadRadius: -8,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF1A1040),
                  Color(0xFF0E0E1A),
                  Color(0xFF080812),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                stops: [0.0, 0.5, 1.0],
              ),
            ),
            child: Stack(
              children: [
                // Mesh glow overlay
                Positioned(
                  top: -40,
                  right: -30,
                  child: Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppTheme.accent.withOpacity(0.18),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -20,
                  left: 10,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppTheme.accentCyan.withOpacity(0.10),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
                // Diagonal gloss stripe
                Positioned.fill(
                  child: CustomPaint(
                    painter: _CardGlossPainter(),
                  ),
                ),
                // Content
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Header row ─────────────────────────────────────────
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Vault badge
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppTheme.accent.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(100),
                              border: Border.all(color: AppTheme.accent.withOpacity(0.3)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 6, height: 6,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppTheme.income,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Text(
                                  'VAULT SECURED',
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.accentLight,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Privacy + card icon
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  setState(() => _balanceHidden = !_balanceHidden);
                                },
                                child: Icon(
                                  _balanceHidden ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                                  color: AppTheme.textSecondary,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Icon(Icons.shield_rounded, color: AppTheme.accentLight, size: 18),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // ── Balance label ───────────────────────────────────────
                      const Text(
                        'NET BALANCE',
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 2.0,
                        ),
                      ),
                      const SizedBox(height: 6),

                      // ── Balance amount with privacy blur ─────────────────────
                      AnimatedCrossFade(
                        duration: const Duration(milliseconds: 300),
                        crossFadeState: _balanceHidden
                            ? CrossFadeState.showSecond
                            : CrossFadeState.showFirst,
                        firstChild: AnimatedCounter(
                          value: balance,
                          prefix: '₹',
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 40,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -2.0,
                            height: 1.0,
                          ),
                        ),
                        secondChild: const Text(
                          '₹ ••••••',
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 38,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1.5,
                            height: 1.0,
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ── Divider ───────────────────────────────────────────────
                      Container(
                        height: 1,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.white.withOpacity(0.08),
                              Colors.white.withOpacity(0.01),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // ── Income · Expense · Savings rate row ─────────────────
                      Row(
                        children: [
                          Expanded(
                            child: _BalanceStat(
                              label: 'Income',
                              value: '₹${_compact(totalIncome)}',
                              icon: Icons.arrow_upward_rounded,
                              color: AppTheme.income,
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 36,
                            color: Colors.white.withOpacity(0.07),
                          ),
                          Expanded(
                            child: _BalanceStat(
                              label: 'Spent',
                              value: '₹${_compact(totalExpense)}',
                              icon: Icons.arrow_downward_rounded,
                              color: AppTheme.expense,
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 36,
                            color: Colors.white.withOpacity(0.07),
                          ),
                          Expanded(
                            child: _BalanceStat(
                              label: 'Saved',
                              value: '${savingRate.toStringAsFixed(0)}%',
                              icon: Icons.savings_rounded,
                              color: AppTheme.savings,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _compact(double v) {
    if (v >= 100000) return '${(v / 100000).toStringAsFixed(1)}L';
    if (v >= 1000)   return '${(v / 1000).toStringAsFixed(1)}K';
    return v.toStringAsFixed(0);
  }
}

class _BalanceStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _BalanceStat({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withOpacity(0.12),
          ),
          child: Icon(icon, color: color, size: 12),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 9,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

class _CardGlossPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.white.withOpacity(0.0),
          Colors.white.withOpacity(0.04),
          Colors.white.withOpacity(0.0),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: const [0.2, 0.5, 0.8],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(_CardGlossPainter old) => false;
}

class SpendingVelocityChart extends ConsumerStatefulWidget {
  const SpendingVelocityChart({super.key});

  @override
  ConsumerState<SpendingVelocityChart> createState() => _SpendingVelocityChartState();
}

class _SpendingVelocityChartState extends ConsumerState<SpendingVelocityChart> with SingleTickerProviderStateMixin {
  late AnimationController _chartAnimationController;
  late Animation<double> _chartDrawAnimation;

  @override
  void initState() {
    super.initState();
    _chartAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _chartDrawAnimation = CurvedAnimation(
      parent: _chartAnimationController,
      curve: SpringPresets.stiff,
    );
    _chartAnimationController.forward();
  }

  @override
  void dispose() {
    _chartAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final weeklySpendingAsync = ref.watch(weeklySpendingProvider);
    final weeklySpending = weeklySpendingAsync.valueOrNull ?? [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0];
    
    // Scale in thousands for neatness
    List<FlSpot> spots = [];
    for (int i = 0; i < weeklySpending.length; i++) {
      spots.add(FlSpot(i.toDouble(), weeklySpending[i] / 1000.0));
    }
    if (spots.isEmpty) {
      spots = List.generate(7, (i) => FlSpot(i.toDouble(), 0.0));
    }

    return RepaintBoundary(
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Weekly Velocity',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                ),
                const Icon(Icons.insights, color: AppTheme.accentCyan, size: 18),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 150,
              child: AnimatedBuilder(
                animation: _chartDrawAnimation,
                builder: (context, child) {
                  final int visibleCount = (_chartDrawAnimation.value * spots.length).ceil().clamp(1, spots.length);
                  final visibleSpots = spots.sublist(0, visibleCount);
                  
                  return Opacity(
                    opacity: _chartDrawAnimation.value.clamp(0.0, 1.0),
                    child: LineChart(
                      LineChartData(
                        gridData: const FlGridData(show: false),
                        titlesData: FlTitlesData(
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                                if (value.toInt() >= 0 && value.toInt() < days.length) {
                                  return Text(
                                    days[value.toInt()],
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
                          LineChartBarData(
                            spots: visibleSpots,
                            isCurved: true,
                            gradient: AppTheme.electricGradient,
                            barWidth: 3.5,
                            dotData: FlDotData(
                              show: _chartDrawAnimation.value > 0.9,
                              getDotPainter: (spot, percent, barData, index) {
                                return FlDotCirclePainter(
                                  radius: 3,
                                  color: AppTheme.accentCyan,
                                  strokeWidth: 1.5,
                                  strokeColor: Colors.white.withOpacity(0.5),
                                );
                              },
                            ),
                            belowBarData: BarAreaData(
                              show: true,
                              gradient: LinearGradient(
                                colors: [
                                  AppTheme.accentCyan.withOpacity(0.2 * _chartDrawAnimation.value),
                                  Colors.transparent,
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DashboardAIRecommendationSection extends ConsumerWidget {
  const DashboardAIRecommendationSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insights = ref.watch(aiInsightsProvider);
    if (insights.isEmpty) return const SizedBox.shrink();

    return StaggeredEntrance(
      index: 3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'AI COGNITIVE INSIGHTS',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontSize: 10,
                      letterSpacing: 2.0,
                      color: AppTheme.accentLight,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.psychology, color: AppTheme.accent, size: 14),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 125,
            child: PageView.builder(
              itemCount: insights.length,
              physics: const BouncingScrollPhysics(),
              itemBuilder: (context, idx) {
                final insight = insights[idx];
                final isHigh = insight.severity == 'high';
                final borderGlow = isHigh ? AppTheme.expense : AppTheme.accent;
                
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.elevatedCardBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: borderGlow.withOpacity(0.25)),
                      boxShadow: AppTheme.premiumGlow(borderGlow, opacity: 0.05, radius: 10),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: borderGlow.withOpacity(0.12),
                          ),
                          child: Icon(
                            isHigh ? Icons.gavel_rounded : Icons.radar_rounded,
                            color: borderGlow,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                insight.title,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Expanded(
                                child: Text(
                                  insight.message,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppTheme.textSecondary,
                                    height: 1.35,
                                  ),
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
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
}

class SavingsOverviewSection extends ConsumerWidget {
  const SavingsOverviewSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savingsAsync = ref.watch(savingsNotifierProvider);
    final totalSavedAsync = ref.watch(totalSavedProvider);
    final totalTargetAsync = ref.watch(totalTargetProvider);

    final savings = savingsAsync.valueOrNull ?? [];
    final totalSaved = totalSavedAsync.valueOrNull ?? 0.0;
    final totalTarget = totalTargetAsync.valueOrNull ?? 0.0;

    if (savings.isEmpty) return const SizedBox.shrink();

    final overallProgress = totalTarget > 0 ? (totalSaved / totalTarget).clamp(0.0, 1.0) : 0.0;

    return StaggeredEntrance(
      index: 3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    'SAVINGS & RESERVES',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontSize: 10,
                          letterSpacing: 2.0,
                          color: AppTheme.accentLight,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.savings_outlined, color: AppTheme.accentCyan, size: 14),
                ],
              ),
              Text(
                '₹${totalSaved.toStringAsFixed(0)} Saved',
                style: const TextStyle(color: AppTheme.accentCyan, fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GlassCard(
            glowColor: AppTheme.accentCyan,
            child: Column(
              children: [
                Row(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 44,
                          height: 44,
                          child: CircularProgressIndicator(
                            value: overallProgress,
                            strokeWidth: 4,
                            backgroundColor: Colors.white10,
                            color: AppTheme.accentCyan,
                          ),
                        ),
                        Text(
                          '${(overallProgress * 100).toStringAsFixed(0)}%',
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: AppTheme.textPrimary),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Emergency Shield Index',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Active reserve tracking at ₹${totalSaved.toStringAsFixed(0)} vs aggregate target ₹${totalTarget.toStringAsFixed(0)}.',
                            style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary, height: 1.3),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (savings.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Divider(color: Colors.white10),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 24,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: savings.length,
                      itemBuilder: (context, idx) {
                        final goal = savings[idx];
                        return Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.04),
                            borderRadius: BorderRadius.circular(100),
                            border: Border.all(color: Colors.white10),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppTheme.accentCyan,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${goal.name}: ₹${goal.currentAmount.toStringAsFixed(0)}',
                                style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: AppTheme.textSecondary),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class UpcomingSubscriptionsAlertSection extends ConsumerWidget {
  const UpcomingSubscriptionsAlertSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upcomingAsync = ref.watch(upcomingSubscriptionsProvider);
    final unusedAsync = ref.watch(unusedSubscriptionsProvider);

    final upcoming = upcomingAsync.valueOrNull ?? [];
    final unused = unusedAsync.valueOrNull ?? [];

    if (upcoming.isEmpty && unused.isEmpty) return const SizedBox.shrink();

    return StaggeredEntrance(
      index: 3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'SUBSCRIPTIONS CONTROL',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontSize: 10,
                      letterSpacing: 2.0,
                      color: AppTheme.accentLight,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.radar_rounded, color: AppTheme.accentCyan, size: 14),
            ],
          ),
          const SizedBox(height: 12),
          if (unused.isNotEmpty) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.expense.withOpacity(0.06),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.expense.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.cancel_outlined, color: AppTheme.expense, size: 18),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Unused Premium Burden: ${unused.first.name}',
                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'No matching transaction detected in 45 days. Consider canceling to save ₹${unused.first.amount.toStringAsFixed(0)}/mo.',
                          style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary, height: 1.3),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (upcoming.isNotEmpty)
            GlassCard(
              glowColor: AppTheme.accentCyan,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.accentCyan.withOpacity(0.12),
                    ),
                    child: const Icon(Icons.notifications_active_outlined, color: AppTheme.accentCyan, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Upcoming Renewal Alert',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${upcoming.first.name} (₹${upcoming.first.amount.toStringAsFixed(0)}) is auto-renewing soon.',
                          style: const TextStyle(fontSize: 10.5, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class CategoryAnalyticsSection extends ConsumerWidget {
  const CategoryAnalyticsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final breakdownAsync = ref.watch(categoryBreakdownProvider);
    final breakdown = breakdownAsync.valueOrNull ?? {};

    if (breakdown.isEmpty) return const SizedBox.shrink();

    final totalSpent = breakdown.values.fold<double>(0.0, (sum, amt) => sum + amt);

    // Map category to aesthetic colors
    Color getCategoryColor(String cat) {
      switch (cat.toLowerCase()) {
        case 'food & dining':  return AppTheme.catFood;
        case 'shopping':       return AppTheme.catShopping;
        case 'transport':      return AppTheme.catTransport;
        case 'utilities':      return AppTheme.catUtils;
        case 'subscriptions':  return AppTheme.catSubs;
        case 'investments':    return AppTheme.catInvest;
        default:               return AppTheme.catOther;
      }
    }

    final sortedCategories = breakdown.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return StaggeredEntrance(
      index: 4,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'CATEGORY BREAKDOWN',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontSize: 10,
                      letterSpacing: 2.0,
                      color: AppTheme.accentLight,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.donut_large_rounded, color: AppTheme.accentLight, size: 14),
            ],
          ),
          const SizedBox(height: 12),
          GlassCard(
            glowColor: AppTheme.border,
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: sortedCategories.length.clamp(0, 4),
              separatorBuilder: (context, idx) => const SizedBox(height: 12),
              itemBuilder: (context, idx) {
                final entry = sortedCategories[idx];
                final catColor = getCategoryColor(entry.key);
                final ratio = totalSpent > 0 ? (entry.value / totalSpent) : 0.0;

                return Column(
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
                              decoration: BoxDecoration(shape: BoxShape.circle, color: catColor),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              entry.key,
                              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                            ),
                          ],
                        ),
                        Text(
                          '₹${entry.value.toStringAsFixed(0)} (${(ratio * 100).toStringAsFixed(0)}%)',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(100),
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 4.5,
                        backgroundColor: Colors.white10,
                        color: catColor,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class RecentLedgerSection extends ConsumerWidget {
  const RecentLedgerSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recentTxnsAsync = ref.watch(recentTransactionsProvider);

    return recentTxnsAsync.when(
      data: (transactions) {
        if (transactions.isEmpty) {
          return StaggeredEntrance(
            index: 5,
            child: GlassCard(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24.0),
                  child: Column(
                    children: [
                      const Icon(Icons.receipt_long_outlined, color: AppTheme.textSecondary, size: 32),
                      const SizedBox(height: 12),
                      Text(
                        'No recent transactions found.',
                        style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return StaggeredEntrance(
          index: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'RECENT LEDGER',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontSize: 10,
                          letterSpacing: 2.0,
                          color: AppTheme.accentLight,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                    },
                    child: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: AppTheme.textSecondary,
                      size: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ...transactions.map((txn) => _buildTransactionTile(context, txn)),
            ],
          ),
        );
      },
      loading: () => const StaggeredEntrance(
        index: 5,
        child: CinematicShimmer(height: 200),
      ),
      error: (error, stack) => StaggeredEntrance(
        index: 5,
        child: GlassCard(
          glowColor: AppTheme.expense,
          child: Center(
            child: Text(
              'Error loading transactions: $error',
              style: const TextStyle(color: AppTheme.expense, fontSize: 12),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionTile(BuildContext context, TransactionModel txn) {
    final catData = _getCategoryData(txn.category);
    final amtColor = txn.isIncome ? AppTheme.income : AppTheme.expense;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            // Left colored accent bar
            Container(
              width: 4,
              decoration: BoxDecoration(
                color: amtColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                ),
              ),
            ),
            // Category icon pill
            Padding(
              padding: const EdgeInsets.all(14),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: catData.color.withOpacity(0.12),
                  border: Border.all(color: catData.color.withOpacity(0.2)),
                ),
                child: Icon(catData.icon, color: catData.color, size: 18),
              ),
            ),
            // Title + category
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      txn.title,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: catData.color.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        txn.category,
                        style: TextStyle(
                          color: catData.color.withOpacity(0.9),
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Amount + date
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${txn.isIncome ? '+' : '-'}₹${txn.amount.toStringAsFixed(0)}',
                    style: TextStyle(
                      color: amtColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    DateFormat('dd MMM').format(txn.date),
                    style: const TextStyle(
                      color: AppTheme.textTertiary,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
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
}

// ─────────────────────────────────────────────────────────────────────────────
// Helper types
// ─────────────────────────────────────────────────────────────────────────────

class _QuickAction {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction({required this.icon, required this.label, required this.color, required this.onTap});
}

class _CatData {
  final IconData icon;
  final Color color;
  const _CatData(this.icon, this.color);
}

_CatData _getCategoryData(String cat) {
  switch (cat.toLowerCase()) {
    case 'food & dining':  return const _CatData(Icons.restaurant_rounded,          AppTheme.catFood);
    case 'investments':    return const _CatData(Icons.trending_up_rounded,          AppTheme.catInvest);
    case 'subscriptions':  return const _CatData(Icons.subscriptions_rounded,        AppTheme.catSubs);
    case 'transport':      return const _CatData(Icons.directions_car_rounded,       AppTheme.catTransport);
    case 'utilities':      return const _CatData(Icons.electrical_services_rounded,  AppTheme.catUtils);
    case 'shopping':       return const _CatData(Icons.shopping_bag_rounded,         AppTheme.catShopping);
    default:               return const _CatData(Icons.wallet_rounded,               AppTheme.catOther);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Status chip widget used in app bar area
// ─────────────────────────────────────────────────────────────────────────────

class _StatusChip extends StatelessWidget {
  final Color color;
  final Color dotColor;
  final String label;
  final IconData icon;

  const _StatusChip({required this.color, required this.dotColor, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.07),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: color.withOpacity(0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _PulsingDot(color: dotColor),
          const SizedBox(width: 8),
          Icon(icon, color: color, size: 12),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}
