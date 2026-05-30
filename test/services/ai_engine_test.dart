import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultflow/core/services/ai_engine_service.dart';
import 'package:vaultflow/shared/models/transaction_model.dart';
import 'package:vaultflow/shared/models/budget_model.dart';
import 'package:vaultflow/shared/models/subscription_model.dart';
import 'package:vaultflow/shared/models/savings_goal_model.dart';
import 'package:vaultflow/shared/providers/finance_provider.dart';

void main() {
  group('AIEngineService Tests', () {
    test('calculateFinancialHealthScore baseline with empty transactions', () {
      final container = ProviderContainer(
        overrides: [
          financeProvider.overrideWithValue(const FinanceState(
            transactions: [],
            budgets: [],
            subscriptions: [],
            savingsGoals: [],
            balance: 0,
          )),
        ],
      );

      final service = container.read(aiEngineServiceProvider);
      expect(service.calculateFinancialHealthScore(), 75);
    });

    test('calculateFinancialHealthScore with excellent savings rate', () {
      final now = DateTime.now();
      final transactions = [
        TransactionModel.create(
          uid: 't1',
          title: 'Salary',
          amount: 100000.0,
          category: 'Income',
          date: now,
          isIncome: true,
        ),
        TransactionModel.create(
          uid: 't2',
          title: 'Rent',
          amount: 25000.0,
          category: 'Housing',
          date: now,
          isIncome: false,
        ),
        TransactionModel.create(
          uid: 't3',
          title: 'Groceries',
          amount: 5000.0,
          category: 'Food & Dining',
          date: now,
          isIncome: false,
        ),
      ];

      final budgets = [
        BudgetModel.create(
          uid: 'b1',
          category: 'Housing',
          limitAmount: 30000.0,
          spentAmount: 25000.0,
          colorValue: 0xFFFFFFFF,
        ),
      ];

      final container = ProviderContainer(
        overrides: [
          financeProvider.overrideWithValue(FinanceState(
            transactions: transactions,
            budgets: budgets,
            subscriptions: const [],
            savingsGoals: const [],
            balance: 70000.0,
          )),
        ],
      );

      final service = container.read(aiEngineServiceProvider);
      final score = service.calculateFinancialHealthScore();

      // Income = 100k, Expense = 30k. Savings rate = 70%.
      // 70% rate -> score gets +50.
      // Budgets are clean -> +30.
      // Liquidity > 50k -> +15.
      // Score = 40 + 50 + 30 + 15 = 135 -> clamped to 100.
      expect(score, 100);
    });

    test('calculateFinancialHealthScore with negative savings rate', () {
      final now = DateTime.now();
      final transactions = [
        TransactionModel.create(
          uid: 't1',
          title: 'Salary',
          amount: 20000.0,
          category: 'Income',
          date: now,
          isIncome: true,
        ),
        TransactionModel.create(
          uid: 't2',
          title: 'High Rent',
          amount: 25000.0,
          category: 'Housing',
          date: now,
          isIncome: false,
        ),
      ];

      final container = ProviderContainer(
        overrides: [
          financeProvider.overrideWithValue(FinanceState(
            transactions: transactions,
            budgets: const [],
            subscriptions: const [],
            savingsGoals: const [],
            balance: -5000.0,
          )),
        ],
      );

      final service = container.read(aiEngineServiceProvider);
      final score = service.calculateFinancialHealthScore();

      // Negative savings rate: (20k - 25k) / 20k = -0.25.
      // Score base = 40. Deducts for negative savings.
      expect(score, lessThan(75));
    });

    test('generateFutureBalanceForecast points generation', () {
      final container = ProviderContainer(
        overrides: [
          financeProvider.overrideWithValue(const FinanceState(
            transactions: [],
            budgets: [],
            subscriptions: [],
            savingsGoals: [],
            balance: 50000.0,
          )),
        ],
      );

      final service = container.read(aiEngineServiceProvider);
      final forecast = service.generateFutureBalanceForecast();

      expect(forecast.length, 5);
      expect(forecast[0].label, 'Current');
      expect(forecast[0].amount, 50000.0);
      expect(forecast[1].label, 'Wk 1');
      expect(forecast[2].label, 'Wk 2');
      expect(forecast[3].label, 'Wk 3');
      expect(forecast[4].label, 'Wk 4');
    });

    test('getActiveOverspendingBanners alerts on over-budget', () {
      final budgets = [
        BudgetModel.create(
          uid: 'b1',
          category: 'Food',
          limitAmount: 5000.0,
          spentAmount: 6500.0, // over budget
          colorValue: 0xFFFFFFFF,
        ),
      ];

      final container = ProviderContainer(
        overrides: [
          financeProvider.overrideWithValue(FinanceState(
            transactions: const [],
            budgets: budgets,
            subscriptions: const [],
            savingsGoals: const [],
            balance: 50000.0,
          )),
        ],
      );

      final service = container.read(aiEngineServiceProvider);
      final banners = service.getActiveOverspendingBanners();

      expect(banners.length, 1);
      expect(banners[0], contains('CRITICAL: Exceeded Food budget limit'));
    });

    test('detectRecurringSubscriptions finds recurring consecutive payments', () {
      final now = DateTime.now();
      final transactions = [
        TransactionModel.create(
          uid: 't1',
          title: 'Netflix Subscription',
          amount: 649.0,
          category: 'Subscriptions',
          date: now,
          isIncome: false,
          merchant: 'Netflix',
        ),
        TransactionModel.create(
          uid: 't2',
          title: 'Netflix Subscription',
          amount: 649.0,
          category: 'Subscriptions',
          date: now.subtract(const Duration(days: 30)),
          isIncome: false,
          merchant: 'Netflix',
        ),
      ];

      final container = ProviderContainer(
        overrides: [
          financeProvider.overrideWithValue(FinanceState(
            transactions: transactions,
            budgets: const [],
            subscriptions: const [], // No subscription registered yet
            savingsGoals: const [],
            balance: 20000.0,
          )),
        ],
      );

      final service = container.read(aiEngineServiceProvider);
      final candidates = service.detectRecurringSubscriptions();

      expect(candidates.length, 1);
      expect(candidates[0].merchant, 'Netflix');
    });

    test('detectEMIs finds exact loan/EMI payment cycles', () {
      final now = DateTime.now();
      final transactions = [
        TransactionModel.create(
          uid: 't1',
          title: 'Car Loan EMI',
          amount: 14500.0,
          category: 'Housing',
          date: now,
          isIncome: false,
          merchant: 'HDFC Loan Corp',
        ),
        TransactionModel.create(
          uid: 't2',
          title: 'Car Loan EMI',
          amount: 14500.0,
          category: 'Housing',
          date: now.subtract(const Duration(days: 30)),
          isIncome: false,
          merchant: 'HDFC Loan Corp',
        ),
      ];

      final container = ProviderContainer(
        overrides: [
          financeProvider.overrideWithValue(FinanceState(
            transactions: transactions,
            budgets: const [],
            subscriptions: const [],
            savingsGoals: const [],
            balance: 30000.0,
          )),
        ],
      );

      final service = container.read(aiEngineServiceProvider);
      final emis = service.detectEMIs();

      expect(emis.length, 1);
      expect(emis[0].merchant, 'HDFC Loan Corp');
    });

    test('getSpendingTrends compares current and prior month correctly', () {
      final now = DateTime.now();
      final transactions = [
        // Current month
        TransactionModel.create(
          uid: 't1',
          title: 'Swiggy Dinner',
          amount: 8000.0,
          category: 'Food & Dining',
          date: now.subtract(const Duration(days: 5)),
          isIncome: false,
        ),
        // Previous month
        TransactionModel.create(
          uid: 't2',
          title: 'Swiggy Lunch',
          amount: 5000.0,
          category: 'Food & Dining',
          date: now.subtract(const Duration(days: 45)),
          isIncome: false,
        ),
      ];

      final container = ProviderContainer(
        overrides: [
          financeProvider.overrideWithValue(FinanceState(
            transactions: transactions,
            budgets: const [],
            subscriptions: const [],
            savingsGoals: const [],
            balance: 20000.0,
          )),
        ],
      );

      final service = container.read(aiEngineServiceProvider);
      final trends = service.getSpendingTrends();

      final foodTrend = trends.firstWhere((t) => t.category == 'Food & Dining');
      expect(foodTrend.amount, 8000.0);
      expect(foodTrend.percentageChange, closeTo(0.60, 0.01)); // (8k - 5k) / 5k = 0.60
      expect(foodTrend.isWarning, isTrue); // High spent category increase > 20%
    });

    test('getUnusualSpending flags transactions greater than 2.5x category average', () {
      final now = DateTime.now();
      final transactions = [
        TransactionModel.create(
          uid: 't1',
          title: 'Coffee',
          amount: 150.0,
          category: 'Food & Dining',
          date: now,
          isIncome: false,
        ),
        TransactionModel.create(
          uid: 't2',
          title: 'Lunch',
          amount: 350.0,
          category: 'Food & Dining',
          date: now,
          isIncome: false,
        ),
        TransactionModel.create(
          uid: 't3',
          title: 'Massive Dinner Party',
          amount: 6000.0, // > 2.5x the average
          category: 'Food & Dining',
          date: now,
          isIncome: false,
        ),
      ];

      final container = ProviderContainer(
        overrides: [
          financeProvider.overrideWithValue(FinanceState(
            transactions: transactions,
            budgets: const [],
            subscriptions: const [],
            savingsGoals: const [],
            balance: 50000.0,
          )),
        ],
      );

      final service = container.read(aiEngineServiceProvider);
      final unusual = service.getUnusualSpending();

      expect(unusual.length, 1);
      expect(unusual[0].title, 'Massive Dinner Party');
    });

    test('getCategorySuggestions recommends saving sweeps for high liquidity and low savings', () {
      final savingsGoals = [
        SavingsGoalModel.create(
          uid: 'g1',
          name: 'Emergency Fund',
          targetAmount: 100000.0,
          currentAmount: 10000.0,
          category: 'Savings',
          deadline: DateTime.now().add(const Duration(days: 365)),
        ),
      ];

      final container = ProviderContainer(
        overrides: [
          financeProvider.overrideWithValue(FinanceState(
            transactions: const [],
            budgets: const [],
            subscriptions: const [],
            savingsGoals: savingsGoals,
            balance: 90000.0, // high balance (> 80k) with low savings (< 50k)
          )),
        ],
      );

      final service = container.read(aiEngineServiceProvider);
      final suggestions = service.getCategorySuggestions();

      expect(suggestions.any((s) => s.title == 'Boost Your Savings'), isTrue);
    });

    test('detectRiskySpending flags gambling keywords or extreme overrun ratio', () {
      final now = DateTime.now();
      // Case 1: Less than 2 risky transactions, non-extreme ratio -> false
      final containerNormal = ProviderContainer(
        overrides: [
          financeProvider.overrideWithValue(FinanceState(
            transactions: [
              TransactionModel.create(
                uid: 't1',
                title: 'Lunch',
                amount: 500.0,
                category: 'Food & Dining',
                date: now,
                isIncome: false,
              ),
              TransactionModel.create(
                uid: 't2',
                title: 'Salary',
                amount: 10000.0,
                category: 'Income',
                date: now,
                isIncome: true,
              ),
            ],
            budgets: const [],
            subscriptions: const [],
            savingsGoals: const [],
            balance: 9500.0,
          )),
        ],
      );
      expect(containerNormal.read(aiEngineServiceProvider).detectRiskySpending(), isFalse);

      // Case 2: 2 or more risky transactions -> true
      final containerRiskyKeywords = ProviderContainer(
        overrides: [
          financeProvider.overrideWithValue(FinanceState(
            transactions: [
              TransactionModel.create(
                uid: 't1',
                title: 'Dream11 Contest Entry',
                amount: 49.0,
                category: 'Other',
                date: now,
                isIncome: false,
                merchant: 'Dream11',
              ),
              TransactionModel.create(
                uid: 't2',
                title: 'Crypto Buy',
                amount: 5000.0,
                category: 'Investments',
                date: now,
                isIncome: false,
                merchant: 'WazirX',
              ),
            ],
            budgets: const [],
            subscriptions: const [],
            savingsGoals: const [],
            balance: 5000.0,
          )),
        ],
      );
      expect(containerRiskyKeywords.read(aiEngineServiceProvider).detectRiskySpending(), isTrue);

      // Case 3: Extreme overrun ratio (>95% expenses to income) -> true
      final containerExtremeRatio = ProviderContainer(
        overrides: [
          financeProvider.overrideWithValue(FinanceState(
            transactions: [
              TransactionModel.create(
                uid: 't1',
                title: 'Income',
                amount: 10000.0,
                category: 'Income',
                date: now,
                isIncome: true,
              ),
              TransactionModel.create(
                uid: 't2',
                title: 'Credit Card Bill',
                amount: 9600.0, // 96% of income
                category: 'Other',
                date: now,
                isIncome: false,
              ),
            ],
            budgets: const [],
            subscriptions: const [],
            savingsGoals: const [],
            balance: 400.0,
          )),
        ],
      );
      expect(containerExtremeRatio.read(aiEngineServiceProvider).detectRiskySpending(), isTrue);
    });

    test('detectIncreasingDebt flags high EMI-to-income ratio or >= 3 active EMIs', () {
      final now = DateTime.now();

      // Case 1: Normal debt ratio & < 3 EMIs -> false
      final containerNormal = ProviderContainer(
        overrides: [
          financeProvider.overrideWithValue(FinanceState(
            transactions: [
              TransactionModel.create(
                uid: 't1',
                title: 'Salary',
                amount: 100000.0,
                category: 'Income',
                date: now,
                isIncome: true,
              ),
              TransactionModel.create(
                uid: 't2',
                title: 'Car Loan EMI',
                amount: 20000.0, // 20% of income
                category: 'Housing',
                date: now,
                isIncome: false,
                merchant: 'HDFC EMI',
              ),
              TransactionModel.create(
                uid: 't3',
                title: 'Car Loan EMI',
                amount: 20000.0,
                category: 'Housing',
                date: now.subtract(const Duration(days: 30)),
                isIncome: false,
                merchant: 'HDFC EMI',
              ),
            ],
            budgets: const [],
            subscriptions: const [],
            savingsGoals: const [],
            balance: 60000.0,
          )),
        ],
      );
      expect(containerNormal.read(aiEngineServiceProvider).detectIncreasingDebt(), isFalse);

      // Case 2: EMI-to-income ratio > 35% -> true
      final containerHighDebtRatio = ProviderContainer(
        overrides: [
          financeProvider.overrideWithValue(FinanceState(
            transactions: [
              TransactionModel.create(
                uid: 't1',
                title: 'Salary',
                amount: 50000.0,
                category: 'Income',
                date: now,
                isIncome: true,
              ),
              TransactionModel.create(
                uid: 't2',
                title: 'Home Loan EMI',
                amount: 20000.0, // 40% of income
                category: 'Housing',
                date: now,
                isIncome: false,
                merchant: 'SBI Home Loan',
              ),
              TransactionModel.create(
                uid: 't3',
                title: 'Home Loan EMI',
                amount: 20000.0,
                category: 'Housing',
                date: now.subtract(const Duration(days: 30)),
                isIncome: false,
                merchant: 'SBI Home Loan',
              ),
            ],
            budgets: const [],
            subscriptions: const [],
            savingsGoals: const [],
            balance: 10000.0,
          )),
        ],
      );
      expect(containerHighDebtRatio.read(aiEngineServiceProvider).detectIncreasingDebt(), isTrue);

      // Case 3: 3 or more concurrent active EMIs -> true
      final containerThreeEMIs = ProviderContainer(
        overrides: [
          financeProvider.overrideWithValue(FinanceState(
            transactions: [
              TransactionModel.create(
                uid: 't1',
                title: 'Salary',
                amount: 100000.0,
                category: 'Income',
                date: now,
                isIncome: true,
              ),
              // EMI 1
              TransactionModel.create(
                uid: 'e1_1',
                title: 'EMI 1',
                amount: 5000.0,
                category: 'Other',
                date: now,
                isIncome: false,
                merchant: 'Loan 1 EMI',
              ),
              TransactionModel.create(
                uid: 'e1_2',
                title: 'EMI 1',
                amount: 5000.0,
                category: 'Other',
                date: now.subtract(const Duration(days: 30)),
                isIncome: false,
                merchant: 'Loan 1 EMI',
              ),
              // EMI 2
              TransactionModel.create(
                uid: 'e2_1',
                title: 'EMI 2',
                amount: 5000.0,
                category: 'Other',
                date: now,
                isIncome: false,
                merchant: 'Loan 2 EMI',
              ),
              TransactionModel.create(
                uid: 'e2_2',
                title: 'EMI 2',
                amount: 5000.0,
                category: 'Other',
                date: now.subtract(const Duration(days: 30)),
                isIncome: false,
                merchant: 'Loan 2 EMI',
              ),
              // EMI 3
              TransactionModel.create(
                uid: 'e3_1',
                title: 'EMI 3',
                amount: 5000.0,
                category: 'Other',
                date: now,
                isIncome: false,
                merchant: 'Loan 3 EMI',
              ),
              TransactionModel.create(
                uid: 'e3_2',
                title: 'EMI 3',
                amount: 5000.0,
                category: 'Other',
                date: now.subtract(const Duration(days: 30)),
                isIncome: false,
                merchant: 'Loan 3 EMI',
              ),
            ],
            budgets: const [],
            subscriptions: const [],
            savingsGoals: const [],
            balance: 75000.0,
          )),
        ],
      );
      expect(containerThreeEMIs.read(aiEngineServiceProvider).detectIncreasingDebt(), isTrue);
    });

    test('detectLateNightImpulseSpending identifies midnight to 5 AM non-essential purchases', () {
      final now = DateTime.now();
      final lateNightDate = DateTime(now.year, now.month, now.day, 2, 30); // 2:30 AM
      final dayDate = DateTime(now.year, now.month, now.day, 14, 30); // 2:30 PM

      final impulseTxn = TransactionModel.create(
        uid: 't1',
        title: 'Midnight Swiggy Feast',
        amount: 850.0,
        category: 'Food & Dining',
        date: lateNightDate,
        isIncome: false,
      );

      final nonImpulseDayTxn = TransactionModel.create(
        uid: 't2',
        title: 'Afternoon Lunch',
        amount: 450.0,
        category: 'Food & Dining',
        date: dayDate,
        isIncome: false,
      );

      final lateNightEssentialTxn = TransactionModel.create(
        uid: 't3',
        title: 'Emergency Medical',
        amount: 1500.0,
        category: 'Health',
        date: lateNightDate,
        isIncome: false,
      );

      final lateNightIncomeTxn = TransactionModel.create(
        uid: 't4',
        title: 'Refund Credit',
        amount: 500.0,
        category: 'Food & Dining',
        date: lateNightDate,
        isIncome: true,
      );

      final lateNightRecurringTxn = TransactionModel.create(
        uid: 't5',
        title: 'Server Hosting',
        amount: 1200.0,
        category: 'Other',
        date: lateNightDate,
        isIncome: false,
        isRecurring: true,
      );

      final container = ProviderContainer(
        overrides: [
          financeProvider.overrideWithValue(FinanceState(
            transactions: [
              impulseTxn,
              nonImpulseDayTxn,
              lateNightEssentialTxn,
              lateNightIncomeTxn,
              lateNightRecurringTxn,
            ],
            budgets: const [],
            subscriptions: const [],
            savingsGoals: const [],
            balance: 50000.0,
          )),
        ],
      );

      final service = container.read(aiEngineServiceProvider);
      final impulses = service.detectLateNightImpulseSpending();

      expect(impulses.length, 1);
      expect(impulses[0].uid, impulseTxn.uid);
    });

    test('getCategorySuggestions compiles new alerts correctly', () {
      final now = DateTime.now();
      final lateNightDate = DateTime(now.year, now.month, now.day, 3, 15); // 3:15 AM
      final midDayDate = DateTime(now.year, now.month, now.day, 12, 0); // 12:00 PM

      final container = ProviderContainer(
        overrides: [
          financeProvider.overrideWithValue(FinanceState(
            transactions: [
              TransactionModel.create(
                uid: 't1',
                title: 'Dream11 Entry',
                amount: 500.0,
                category: 'Other',
                date: midDayDate,
                isIncome: false,
                merchant: 'Dream11',
              ),
              TransactionModel.create(
                uid: 't2',
                title: 'CoinDCX Crypto',
                amount: 1000.0,
                category: 'Other',
                date: midDayDate,
                isIncome: false,
                merchant: 'CoinDCX',
              ),
              TransactionModel.create(
                uid: 'e1',
                title: 'Home Loan EMI',
                amount: 4000.0,
                category: 'Housing',
                date: midDayDate,
                isIncome: false,
                merchant: 'SBI EMI',
              ),
              TransactionModel.create(
                uid: 'e2',
                title: 'Home Loan EMI',
                amount: 4000.0,
                category: 'Housing',
                date: midDayDate.subtract(const Duration(days: 30)),
                isIncome: false,
                merchant: 'SBI EMI',
              ),
              TransactionModel.create(
                uid: 'income',
                title: 'Salary Credit',
                amount: 10000.0,
                category: 'Income',
                date: midDayDate,
                isIncome: true,
              ),
              TransactionModel.create(
                uid: 'impulse',
                title: 'Zomato Biryani',
                amount: 650.0,
                category: 'Food & Dining',
                date: lateNightDate,
                isIncome: false,
              ),
            ],
            budgets: const [],
            subscriptions: const [],
            savingsGoals: const [],
            balance: 20000.0,
          )),
        ],
      );

      final service = container.read(aiEngineServiceProvider);
      final suggestions = service.getCategorySuggestions();

      expect(suggestions.any((s) => s.title == 'High Risk Velocity Warning'), isTrue);
      expect(suggestions.any((s) => s.title == 'Increasing Debt Burden Alert'), isTrue);
      expect(suggestions.any((s) => s.title == 'Late-Night Impulse Spending' && s.message.contains('650')), isTrue);
    });
  });
}
