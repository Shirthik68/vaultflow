import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultflow/shared/models/transaction_model.dart';
import 'package:vaultflow/shared/providers/finance_provider.dart';
import 'package:vaultflow/shared/models/insight_model.dart';
import 'package:uuid/uuid.dart';

class AIForecastPoint {
  final String label;
  final double amount;

  AIForecastPoint(this.label, this.amount);
}

class AISpendingTrend {
  final String category;
  final double amount;
  final double percentageChange; // Positive is increase, negative is decrease
  final bool isWarning;

  AISpendingTrend({
    required this.category,
    required this.amount,
    required this.percentageChange,
    required this.isWarning,
  });
}

class AIEngineService {
  final Ref _ref;
  final _uuid = const Uuid();

  AIEngineService(this._ref);

  /// Enhanced financial health score calculation based on saving rate, budget adherence, and liquidity
  int calculateFinancialHealthScore() {
    final state = _ref.read(financeProvider);
    if (state.transactions.isEmpty) return 75; // Baseline default

    double income = 0;
    double expense = 0;

    for (final txn in state.transactions) {
      if (txn.isIncome) {
        income += txn.amount;
      } else {
        expense += txn.amount;
      }
    }

    if (income == 0) {
      // No recorded income, score depends entirely on absolute expense
      if (expense > 50000) return 40;
      if (expense > 20000) return 55;
      return 65;
    }

    final savingsRate = (income - expense) / income;
    
    // Base score from savings rate
    // 30%+ savings rate = excellent (50 pts)
    // 10% - 30% savings rate = good (35-48 pts)
    // 0% - 10% savings rate = fair (20-34 pts)
    // Negative savings rate = poor (5-19 pts)
    int score = 40;
    if (savingsRate >= 0.30) {
      score += 50;
    } else if (savingsRate > 0) {
      score += (savingsRate * 150).round();
    } else {
      score += (savingsRate * 100).round(); // Deduct for negative savings rate
    }

    // Budget Adherence (max 30 pts)
    int budgetScore = 30;
    for (final budget in state.budgets) {
      if (budget.isOverBudget) {
        budgetScore -= 8;
      } else if (budget.isNearLimit) {
        budgetScore -= 3;
      }
    }
    score += budgetScore.clamp(0, 30);

    // Liquidity/Emergency Index (max 20 pts)
    int liquidityScore = 5;
    if (state.balance > 100000) {
      liquidityScore = 20;
    } else if (state.balance > 50000) {
      liquidityScore = 15;
    } else if (state.balance > 25000) {
      liquidityScore = 10;
    }
    score += liquidityScore;

    return score.clamp(20, 100);
  }

  /// Dynamic weekly projection using real transaction history velocity and pending subscriptions
  List<AIForecastPoint> generateFutureBalanceForecast() {
    final state = _ref.read(financeProvider);
    double currentBalance = state.balance;

    // Calculate weekly spending velocity from last 30 days
    final now = DateTime.now();
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));
    
    double totalSpentInMonth = 0;
    double totalEarnedInMonth = 0;
    for (final txn in state.transactions) {
      if (txn.date.isAfter(thirtyDaysAgo)) {
        if (txn.isIncome) {
          totalEarnedInMonth += txn.amount;
        } else {
          totalSpentInMonth += txn.amount;
        }
      }
    }

    double weeklySpent = totalSpentInMonth / 4.2;
    if (weeklySpent == 0) weeklySpent = 8000.0;

    // Calculate recurring subscription load for the upcoming weeks
    double recurringLoad = 0;
    for (final sub in state.subscriptions) {
      if (sub.billingCycle.toLowerCase() == 'monthly') {
        recurringLoad += sub.amount / 4;
      }
    }

    final double totalWeeklyDrain = weeklySpent + recurringLoad;
    
    // Use real average monthly income instead of hardcoded salary
    final double weeklyIncome = totalEarnedInMonth / 4.2;

    return [
      AIForecastPoint('Current', currentBalance),
      AIForecastPoint('Wk 1', (currentBalance - totalWeeklyDrain + weeklyIncome).clamp(0.0, double.infinity)),
      AIForecastPoint('Wk 2', (currentBalance - (totalWeeklyDrain * 2) + (weeklyIncome * 2)).clamp(0.0, double.infinity)),
      AIForecastPoint('Wk 3', (currentBalance - (totalWeeklyDrain * 3) + (weeklyIncome * 3)).clamp(0.0, double.infinity)),
      AIForecastPoint('Wk 4', (currentBalance - (totalWeeklyDrain * 4) + (weeklyIncome * 4)).clamp(0.0, double.infinity)),
    ];
  }

  /// Get active warning banners from real budgets and balance
  List<String> getActiveOverspendingBanners() {
    final state = _ref.read(financeProvider);
    final banners = <String>[];

    for (final budget in state.budgets) {
      if (budget.isOverBudget) {
        banners.add("CRITICAL: Exceeded ${budget.category} budget limit of ₹${budget.limitAmount.toStringAsFixed(0)} by ₹${(budget.spentAmount - budget.limitAmount).toStringAsFixed(0)}!");
      } else if (budget.isNearLimit) {
        banners.add("WARNING: ${budget.category} budget has reached ${(budget.progress * 100).toStringAsFixed(0)}% capacity!");
      }
    }

    if (state.balance < 15000.0 && state.transactions.isNotEmpty) {
      banners.add("ALERT: Low liquidity index detected. Postpone high-value shopping items.");
    }

    return banners;
  }

  /// Detect recurring transactions that look like hidden subscriptions
  List<TransactionModel> detectRecurringSubscriptions() {
    final state = _ref.read(financeProvider);
    final candidates = <TransactionModel>[];
    
    // Group transactions by merchant
    final Map<String, List<TransactionModel>> merchantGroups = {};
    for (final txn in state.transactions) {
      if (!txn.isIncome && txn.merchant != null && txn.merchant!.isNotEmpty) {
        merchantGroups.putIfAbsent(txn.merchant!, () => []).add(txn);
      }
    }

    // Filter merchants with transactions in consecutive months and similar amounts
    merchantGroups.forEach((merchant, txns) {
      if (txns.length >= 2) {
        txns.sort((a, b) => b.date.compareTo(a.date));
        
        // Check difference in days and amounts
        bool looksRecurring = false;
        for (int i = 0; i < txns.length - 1; i++) {
          final daysDiff = txns[i].date.difference(txns[i+1].date).inDays;
          final amtDiffPct = (txns[i].amount - txns[i+1].amount).abs() / txns[i].amount;
          
          // Monthly cycle: ~27 to 33 days, with < 10% price variance
          if (daysDiff >= 26 && daysDiff <= 35 && amtDiffPct < 0.10) {
            looksRecurring = true;
            break;
          }
        }

        // Make sure it isn't already registered as a subscription
        final isAlreadySub = state.subscriptions.any((s) => s.name.toLowerCase() == merchant.toLowerCase());
        if (looksRecurring && !isAlreadySub) {
          candidates.add(txns.first);
        }
      }
    });

    return candidates;
  }

  /// Detect EMIs (Equated Monthly Installments) based on fixed monthly debits
  List<TransactionModel> detectEMIs() {
    final state = _ref.read(financeProvider);
    final emis = <TransactionModel>[];

    final Map<String, List<TransactionModel>> merchantGroups = {};
    for (final txn in state.transactions) {
      if (!txn.isIncome && txn.merchant != null) {
        merchantGroups.putIfAbsent(txn.merchant!, () => []).add(txn);
      }
    }

    merchantGroups.forEach((merchant, txns) {
      if (txns.length >= 2) {
        txns.sort((a, b) => b.date.compareTo(a.date));
        bool isEmi = false;
        
        for (int i = 0; i < txns.length - 1; i++) {
          final daysDiff = txns[i].date.difference(txns[i+1].date).inDays;
          // EMI has exact same amount down to a rupee
          final exactAmountMatch = txns[i].amount == txns[i+1].amount;
          
          if (daysDiff >= 28 && daysDiff <= 32 && exactAmountMatch) {
            isEmi = true;
            break;
          }
        }

        if (isEmi && (merchant.toLowerCase().contains("loan") || 
                      merchant.toLowerCase().contains("finance") || 
                      merchant.toLowerCase().contains("hdfc") || 
                      merchant.toLowerCase().contains("sbi") || 
                      merchant.toLowerCase().contains("emi"))) {
          emis.add(txns.first);
        }
      }
    });

    return emis;
  }

  /// Analyze 30-day spending trends vs 30-60 day spending trends per category
  List<AISpendingTrend> getSpendingTrends() {
    final state = _ref.read(financeProvider);
    final trends = <AISpendingTrend>[];

    final now = DateTime.now();
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));
    final sixtyDaysAgo = now.subtract(const Duration(days: 60));

    final Map<String, double> currentMonth = {};
    final Map<String, double> previousMonth = {};

    for (final txn in state.transactions) {
      if (txn.isIncome) continue;
      
      if (!txn.date.isBefore(thirtyDaysAgo)) {
        currentMonth[txn.category] = (currentMonth[txn.category] ?? 0) + txn.amount;
      } else if (!txn.date.isBefore(sixtyDaysAgo)) {
        previousMonth[txn.category] = (previousMonth[txn.category] ?? 0) + txn.amount;
      }
    }

    currentMonth.forEach((category, currentAmount) {
      final prevAmount = previousMonth[category] ?? 0.0;
      double changePct = 0.0;
      if (prevAmount > 0.0) {
        changePct = (currentAmount - prevAmount) / prevAmount;
      }

      trends.add(
        AISpendingTrend(
          category: category,
          amount: currentAmount,
          percentageChange: changePct,
          isWarning: changePct > 0.20 && currentAmount > 5000.0, // 20%+ increase in high spending category
        ),
      );
    });

    return trends;
  }

  /// Flag transactions that are significantly larger than the average for that category
  List<TransactionModel> getUnusualSpending() {
    final state = _ref.read(financeProvider);
    final unusual = <TransactionModel>[];

    // Calculate category averages
    final Map<String, List<double>> categoryAmounts = {};
    for (final txn in state.transactions) {
      if (!txn.isIncome) {
        categoryAmounts.putIfAbsent(txn.category, () => []).add(txn.amount);
      }
    }

    final Map<String, double> categoryAverages = {};
    categoryAmounts.forEach((cat, list) {
      if (list.isEmpty) return;
      categoryAverages[cat] = list.reduce((a, b) => a + b) / list.length;
    });

    // Flag transactions > 2.5x the average, if amount is above a baseline of ₹2,500
    for (final txn in state.transactions) {
      if (!txn.isIncome && txn.amount > 2500.0) {
        final avg = categoryAverages[txn.category] ?? 0.0;
        if (avg > 0.0 && txn.amount > (avg * 2.5)) {
          unusual.add(txn);
        }
      }
    }

    return unusual;
  }

  /// Generate dynamic personalized suggestions for AI insights tab
  List<InsightModel> getCategorySuggestions() {
    final state = _ref.read(financeProvider);
    final list = <InsightModel>[];

    // 1. Budget overrun suggestions
    for (final budget in state.budgets) {
      if (budget.isOverBudget) {
        list.add(
          InsightModel.create(
            uid: _uuid.v4(),
            title: "${budget.category} Overspend Alert",
            message: "You've exceeded your ${budget.category} limit by ₹${(budget.spentAmount - budget.limitAmount).toStringAsFixed(0)}. Try pausing all non-essential items in this category.",
            severity: "high",
            category: budget.category,
            actionLabel: "Adjust Budget",
            actionRoute: "/budgets",
          ),
        );
      }
    }

    // 2. Hidden subscription suggestions
    final hiddenSubs = detectRecurringSubscriptions();
    for (final candidate in hiddenSubs) {
      list.add(
        InsightModel.create(
          uid: _uuid.v4(),
          title: "Recurring Fee Detected",
          message: "We noticed consecutive payments to ${candidate.merchant} for ₹${candidate.amount.toStringAsFixed(0)}. Would you like to track this as a subscription?",
          severity: "medium",
          category: "Subscriptions",
          actionLabel: "Track Subscription",
          actionRoute: "/subscriptions",
        ),
      );
    }

    // 3. Unused subscriptions
    for (final sub in state.subscriptions) {
      if (sub.unusedAlert) {
        list.add(
          InsightModel.create(
            uid: _uuid.v4(),
            title: "Unused Subscription?",
            message: "You haven't had any transaction matching ${sub.name} in the last 45 days. Consider canceling it to save ₹${sub.amount.toStringAsFixed(0)}/mo.",
            severity: "medium",
            category: "Subscriptions",
            actionLabel: "Manage",
            actionRoute: "/subscriptions",
          ),
        );
      }
    }

    // 4. Emergency fund milestone
    final totalSavings = state.savingsGoals.fold<double>(0.0, (sum, g) => sum + g.currentAmount);
    if (totalSavings < 50000.0 && state.balance > 80000.0) {
      list.add(
        InsightModel.create(
          uid: _uuid.v4(),
          title: "Boost Your Savings",
          message: "You have a high wallet balance (₹${state.balance.toStringAsFixed(0)}) but low active savings. We recommend sweeping ₹20,000 into your emergency fund.",
          severity: "low",
          category: "Savings",
          actionLabel: "Sweep Now",
          actionRoute: "/savings",
        ),
      );
    }

    // 5. Risky spending alert
    if (detectRiskySpending()) {
      list.add(
        InsightModel.create(
          uid: _uuid.v4(),
          title: "High Risk Velocity Warning",
          message: "We've detected a spike in high-risk categories or an extreme spending-to-income ratio (95%+). Consider creating a safety vault reserve.",
          severity: "high",
          category: "Other",
          actionLabel: "Emergency Shield",
          actionRoute: "/savings",
        ),
      );
    }

    // 6. Increasing debt warning
    if (detectIncreasingDebt()) {
      list.add(
        InsightModel.create(
          uid: _uuid.v4(),
          title: "Increasing Debt Burden Alert",
          message: "Your monthly loan/EMI commitments exceed 35% of your income index. Consider consolidation or delaying new loan requests.",
          severity: "high",
          category: "Investments",
          actionLabel: "Debt Console",
          actionRoute: "/analytics",
        ),
      );
    }

    // 7. Late-night impulse spending alert
    final lateNightImpulses = detectLateNightImpulseSpending();
    if (lateNightImpulses.isNotEmpty) {
      final totalImpulse = lateNightImpulses.fold<double>(0.0, (sum, txn) => sum + txn.amount);
      list.add(
        InsightModel.create(
          uid: _uuid.v4(),
          title: "Late-Night Impulse Spending",
          message: "You spent ₹${totalImpulse.toStringAsFixed(0)} on non-essentials between 12 AM and 5 AM. Consider setting up a late-night cooling-off limit.",
          severity: "medium",
          category: "Food & Dining",
          actionLabel: "Set Limits",
          actionRoute: "/budgets",
        ),
      );
    }

    return list;
  }

  /// Detect risky spending behavior (e.g. betting, gambling, crypto spikes or extreme spend-to-income)
  bool detectRiskySpending() {
    final state = _ref.read(financeProvider);
    double totalExpenses = 0.0;
    double totalIncome = 0.0;
    int riskyMerchantCount = 0;

    for (final txn in state.transactions) {
      if (txn.isIncome) {
        totalIncome += txn.amount;
      } else {
        totalExpenses += txn.amount;
        final titleLower = txn.title.toLowerCase();
        final merchantLower = (txn.merchant ?? '').toLowerCase();
        
        final riskyKeywords = ['bet', 'dream11', 'casino', 'poker', 'crypto', 'binance', 'wazirx', 'lottery'];
        if (riskyKeywords.any((k) => titleLower.contains(k) || merchantLower.contains(k))) {
          riskyMerchantCount++;
        }
      }
    }

    final extremeRatio = totalIncome > 0 && (totalExpenses / totalIncome) > 0.95;
    return riskyMerchantCount >= 2 || extremeRatio;
  }

  /// Detect increasing debt patterns (e.g. EMIs exceeding 35% of total income or multiple loans running)
  bool detectIncreasingDebt() {
    final state = _ref.read(financeProvider);
    final emis = detectEMIs();
    double totalEmiAmount = emis.fold(0.0, (sum, txn) => sum + txn.amount);
    
    double totalIncome = 0.0;
    for (final txn in state.transactions) {
      if (txn.isIncome) {
        totalIncome += txn.amount;
      }
    }

    final highEmiRatio = totalIncome > 0 && (totalEmiAmount / totalIncome) > 0.35;
    return highEmiRatio || emis.length >= 3;
  }

  /// Detect late-night impulse spending (e.g. non-essential debits between midnight and 5:00 AM)
  List<TransactionModel> detectLateNightImpulseSpending() {
    final state = _ref.read(financeProvider);
    final impulseTxns = <TransactionModel>[];

    for (final txn in state.transactions) {
      if (!txn.isIncome && !txn.isRecurring) {
        final hour = txn.date.hour;
        if (hour >= 0 && hour < 5) {
          final cat = txn.category.toLowerCase();
          if (cat.contains('food') || cat.contains('shopping') || cat.contains('other')) {
            impulseTxns.add(txn);
          }
        }
      }
    }
    return impulseTxns;
  }

  /// Compile a comprehensive summary of the current monthly performance
  String getMonthlyReport() {
    final state = _ref.read(financeProvider);
    final score = calculateFinancialHealthScore();
    
    double totalSpent = 0;
    double totalEarned = 0;
    final Map<String, double> categorySpent = {};

    for (final txn in state.transactions) {
      if (txn.isIncome) {
        totalEarned += txn.amount;
      } else {
        totalSpent += txn.amount;
        categorySpent[txn.category] = (categorySpent[txn.category] ?? 0) + txn.amount;
      }
    }

    String topCategory = "None";
    double maxSpent = 0.0;
    categorySpent.forEach((cat, amt) {
      if (amt > maxSpent) {
        maxSpent = amt;
        topCategory = cat;
      }
    });

    final savingsRate = totalEarned > 0 ? ((totalEarned - totalSpent) / totalEarned * 100) : 0.0;

    return """
MONTHLY AI INTELLIGENCE SUMMARY
-----------------------------------
Financial Health Index: $score/100
Net Income Streams:  ₹${totalEarned.toStringAsFixed(2)}
Total Outgoing Flow: ₹${totalSpent.toStringAsFixed(2)}
Net Monthly Savings: ₹${(totalEarned - totalSpent).toStringAsFixed(2)} ($topCategory category was top at ₹${maxSpent.toStringAsFixed(0)}).
Savings Rate: ${savingsRate.toStringAsFixed(1)}%

Recommendations:
${score < 70 ? "- Restructure non-essential spending. Your outgoing ratio is high." : "- Excellent budget discipline maintained this month."}
${state.budgets.any((b) => b.isOverBudget) ? "- Close budget overruns in ${state.budgets.where((b) => b.isOverBudget).map((b) => b.category).join(', ')}." : "- All category budgets remain in the green."}
""";
  }
}

final aiEngineServiceProvider = Provider<AIEngineService>((ref) {
  return AIEngineService(ref);
});
