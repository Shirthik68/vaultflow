import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultflow/shared/models/transaction_model.dart';
import 'package:vaultflow/shared/models/budget_model.dart';
import 'package:vaultflow/shared/models/subscription_model.dart';
import 'package:vaultflow/shared/models/savings_goal_model.dart';
import 'package:vaultflow/shared/models/insight_model.dart';
import 'package:vaultflow/shared/providers/transaction_provider.dart';
import 'package:vaultflow/shared/providers/budget_provider.dart';
import 'package:vaultflow/shared/providers/subscription_provider.dart';
import 'package:vaultflow/shared/providers/savings_provider.dart';
import 'package:vaultflow/shared/providers/settings_provider.dart';
import 'package:vaultflow/core/services/ai_engine_service.dart';

/// Composite read-only state for backward compatibility with existing UI screens
/// that depend on `financeProvider`. This will be gradually deprecated as screens
/// migrate to individual providers.
class FinanceState {
  final List<TransactionModel> transactions;
  final List<BudgetModel> budgets;
  final List<SubscriptionModel> subscriptions;
  final List<SavingsGoalModel> savingsGoals;
  final List<InsightModel> insights;
  final double totalIncome;
  final double totalExpense;
  final double balance;
  final bool isDarkTheme;
  final bool faceIdEnabled;
  final bool isLoading;

  const FinanceState({
    this.transactions = const [],
    this.budgets = const [],
    this.subscriptions = const [],
    this.savingsGoals = const [],
    this.insights = const [],
    this.totalIncome = 0.0,
    this.totalExpense = 0.0,
    this.balance = 0.0,
    this.isDarkTheme = true,
    this.faceIdEnabled = false,
    this.isLoading = true,
  });
}

/// Facade provider: aggregates all individual async providers into a single
/// synchronous state for backward-compatible UI consumption.
final financeProvider = Provider<FinanceState>((ref) {
  final txns = ref.watch(transactionNotifierProvider);
  final budgets = ref.watch(budgetNotifierProvider);
  final subs = ref.watch(subscriptionNotifierProvider);
  final goals = ref.watch(savingsNotifierProvider);
  final income = ref.watch(totalIncomeProvider);
  final expense = ref.watch(totalExpenseProvider);
  final bal = ref.watch(balanceProvider);
  final settings = ref.watch(settingsNotifierProvider);

  return FinanceState(
    transactions: txns.valueOrNull ?? [],
    budgets: budgets.valueOrNull ?? [],
    subscriptions: subs.valueOrNull ?? [],
    savingsGoals: goals.valueOrNull ?? [],
    totalIncome: income.valueOrNull ?? 0.0,
    totalExpense: expense.valueOrNull ?? 0.0,
    balance: bal.valueOrNull ?? 0.0,
    isDarkTheme: settings.valueOrNull?.isDarkTheme ?? true,
    faceIdEnabled: settings.valueOrNull?.faceIdEnabled ?? false,
    isLoading: txns.isLoading || budgets.isLoading,
  );
});

final aiInsightsProvider = Provider<List<InsightModel>>((ref) {
  ref.watch(financeProvider);
  final aiEngine = ref.read(aiEngineServiceProvider);
  return aiEngine.getCategorySuggestions();
});
