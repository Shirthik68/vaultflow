import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultflow/shared/providers/finance_provider.dart';
import 'package:vaultflow/shared/providers/transaction_provider.dart';
import 'package:vaultflow/shared/providers/budget_provider.dart';
import 'package:vaultflow/shared/providers/subscription_provider.dart';
import 'package:vaultflow/shared/providers/savings_provider.dart';
import 'package:vaultflow/shared/providers/settings_provider.dart';
import 'package:vaultflow/shared/models/transaction_model.dart';
import 'package:vaultflow/shared/models/budget_model.dart';
import 'package:vaultflow/shared/models/subscription_model.dart';
import 'package:vaultflow/shared/models/savings_goal_model.dart';
import 'package:vaultflow/shared/models/user_settings_model.dart';

void main() {
  group('Finance Provider and Reactive State Tests', () {
    test('financeProvider default state initialization', () async {
      final container = ProviderContainer(
        overrides: [
          transactionNotifierProvider.overrideWith(() => MockTransactionNotifier(const AsyncValue.data([]))),
          budgetNotifierProvider.overrideWith(() => MockBudgetNotifier(const AsyncValue.data([]))),
          subscriptionNotifierProvider.overrideWith(() => MockSubscriptionNotifier(const AsyncValue.data([]))),
          savingsNotifierProvider.overrideWith(() => MockSavingsNotifier(const AsyncValue.data([]))),
          totalIncomeProvider.overrideWith((ref) => 0.0),
          totalExpenseProvider.overrideWith((ref) => 0.0),
          balanceProvider.overrideWith((ref) => 0.0),
          settingsNotifierProvider.overrideWith(() => MockSettingsNotifier(AsyncValue.data(UserSettingsModel.defaults()))),
        ],
      );

      addTearDown(container.dispose);

      // Await all asynchronous notifier providers to settle their build futures
      await container.read(transactionNotifierProvider.future);
      await container.read(budgetNotifierProvider.future);
      await container.read(subscriptionNotifierProvider.future);
      await container.read(savingsNotifierProvider.future);
      await container.read(settingsNotifierProvider.future);

      final state = container.read(financeProvider);

      expect(state.isLoading, isFalse);
      expect(state.balance, 0.0);
      expect(state.totalIncome, 0.0);
      expect(state.totalExpense, 0.0);
      expect(state.transactions, isEmpty);
      expect(state.budgets, isEmpty);
      expect(state.subscriptions, isEmpty);
      expect(state.savingsGoals, isEmpty);
      expect(state.isDarkTheme, isTrue);
    });

    test('financeProvider aggregates mocked provider values correctly', () async {
      final now = DateTime.now();
      final mockTxn = TransactionModel.create(
        uid: 't-test-1',
        title: 'Salary Credit',
        amount: 80000.0,
        category: 'Income',
        date: now,
        isIncome: true,
      );

      final mockBudget = BudgetModel.create(
        uid: 'b-test-1',
        category: 'Food & Dining',
        limitAmount: 5000.0,
        spentAmount: 1200.0,
        colorValue: 0xFFFF0000,
      );

      final mockSub = SubscriptionModel.create(
        uid: 's-test-1',
        name: 'Netflix',
        amount: 649.0,
        billingCycle: 'monthly',
        nextPayment: now,
      );

      final mockGoal = SavingsGoalModel.create(
        uid: 'g-test-1',
        name: 'Emergency Fund',
        targetAmount: 100000.0,
        currentAmount: 15000.0,
        category: 'Savings',
        deadline: now.add(const Duration(days: 300)),
      );

      final container = ProviderContainer(
        overrides: [
          transactionNotifierProvider.overrideWith(() => MockTransactionNotifier(AsyncValue.data([mockTxn]))),
          budgetNotifierProvider.overrideWith(() => MockBudgetNotifier(AsyncValue.data([mockBudget]))),
          subscriptionNotifierProvider.overrideWith(() => MockSubscriptionNotifier(AsyncValue.data([mockSub]))),
          savingsNotifierProvider.overrideWith(() => MockSavingsNotifier(AsyncValue.data([mockGoal]))),
          totalIncomeProvider.overrideWith((ref) => 80000.0),
          totalExpenseProvider.overrideWith((ref) => 1200.0),
          balanceProvider.overrideWith((ref) => 78800.0),
          settingsNotifierProvider.overrideWith(() => MockSettingsNotifier(AsyncValue.data(UserSettingsModel.defaults()))),
        ],
      );

      addTearDown(container.dispose);

      // Await all asynchronous notifier providers to settle their build futures
      await container.read(transactionNotifierProvider.future);
      await container.read(budgetNotifierProvider.future);
      await container.read(subscriptionNotifierProvider.future);
      await container.read(savingsNotifierProvider.future);
      await container.read(settingsNotifierProvider.future);

      final state = container.read(financeProvider);

      expect(state.isLoading, isFalse);
      expect(state.balance, 78800.0);
      expect(state.totalIncome, 80000.0);
      expect(state.totalExpense, 1200.0);
      expect(state.transactions.length, 1);
      expect(state.transactions.first.title, 'Salary Credit');
      expect(state.budgets.length, 1);
      expect(state.budgets.first.category, 'Food & Dining');
      expect(state.subscriptions.length, 1);
      expect(state.subscriptions.first.name, 'Netflix');
      expect(state.savingsGoals.length, 1);
      expect(state.savingsGoals.first.name, 'Emergency Fund');
    });
  });
}

// ─── RIVERPOD UNIT TEST MOCK NOTIFIERS ──────────────────────────────

class MockTransactionNotifier extends TransactionNotifier {
  final AsyncValue<List<TransactionModel>> _presetState;
  MockTransactionNotifier(this._presetState);

  @override
  Future<List<TransactionModel>> build() async {
    return _presetState.valueOrNull ?? [];
  }
}

class MockBudgetNotifier extends BudgetNotifier {
  final AsyncValue<List<BudgetModel>> _presetState;
  MockBudgetNotifier(this._presetState);

  @override
  Future<List<BudgetModel>> build() async {
    return _presetState.valueOrNull ?? [];
  }
}

class MockSubscriptionNotifier extends SubscriptionNotifier {
  final AsyncValue<List<SubscriptionModel>> _presetState;
  MockSubscriptionNotifier(this._presetState);

  @override
  Future<List<SubscriptionModel>> build() async {
    return _presetState.valueOrNull ?? [];
  }
}

class MockSavingsNotifier extends SavingsNotifier {
  final AsyncValue<List<SavingsGoalModel>> _presetState;
  MockSavingsNotifier(this._presetState);

  @override
  Future<List<SavingsGoalModel>> build() async {
    return _presetState.valueOrNull ?? [];
  }
}

class MockSettingsNotifier extends SettingsNotifier {
  final AsyncValue<UserSettingsModel> _presetState;
  MockSettingsNotifier(this._presetState);

  @override
  Future<UserSettingsModel> build() async {
    return _presetState.valueOrNull ?? UserSettingsModel.defaults();
  }
}
