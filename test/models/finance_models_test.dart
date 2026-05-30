import 'package:flutter_test/flutter_test.dart';
import 'package:vaultflow/shared/models/transaction_model.dart';
import 'package:vaultflow/shared/models/budget_model.dart';
import 'package:vaultflow/shared/models/subscription_model.dart';
import 'package:vaultflow/shared/models/savings_goal_model.dart';

void main() {
  group('Finance Models Tests', () {
    group('TransactionModel Tests', () {
      test('create constructor binds parameters correctly', () {
        final now = DateTime.now();
        final txn = TransactionModel.create(
          uid: 't-unique-123',
          title: 'GPay Dinner',
          amount: 850.0,
          category: 'Food & Dining',
          date: now,
          isIncome: false,
          merchant: 'Swiggy',
          source: 'notification',
          note: 'Tasty pizza',
        );

        expect(txn.uid, 't-unique-123');
        expect(txn.title, 'GPay Dinner');
        expect(txn.amount, 850.0);
        expect(txn.category, 'Food & Dining');
        expect(txn.date, now);
        expect(txn.isIncome, isFalse);
        expect(txn.merchant, 'Swiggy');
        expect(txn.source, 'notification');
        expect(txn.note, 'Tasty pizza');
        expect(txn.icon, 'wallet');
        expect(txn.isRecurring, isFalse);
      });

      test('copyWithUpdates creates correct modifications', () {
        final txn = TransactionModel.create(
          uid: 't-unique-123',
          title: 'Swiggy Dinner',
          amount: 850.0,
          category: 'Food & Dining',
          date: DateTime.now(),
          isIncome: false,
        );

        final updated = txn.copyWithUpdates(
          title: 'Zomato Lunch',
          amount: 400.0,
          note: 'Ate burger',
        );

        expect(updated.title, 'Zomato Lunch');
        expect(updated.amount, 400.0);
        expect(updated.note, 'Ate burger');
        expect(updated.uid, 't-unique-123'); // Unchanged
      });
    });

    group('BudgetModel Tests', () {
      test('progress computes correctly and stays clamped', () {
        final b1 = BudgetModel.create(
          uid: 'b1',
          category: 'Food',
          limitAmount: 5000.0,
          spentAmount: 2500.0,
          colorValue: 0xFF00FF00,
        );
        expect(b1.progress, 0.5);

        final b2 = BudgetModel.create(
          uid: 'b2',
          category: 'Food',
          limitAmount: 1000.0,
          spentAmount: 2000.0, // overrun
          colorValue: 0xFF00FF00,
        );
        expect(b2.progress, 1.5); // Clamped to 1.5 in getter
      });

      test('limit states behave correctly', () {
        final budget = BudgetModel.create(
          uid: 'b1',
          category: 'Food',
          limitAmount: 1000.0,
          spentAmount: 850.0, // exactly near limit (85%)
          colorValue: 0xFF00FF00,
        );

        expect(budget.isNearLimit, isTrue);
        expect(budget.isOverBudget, isFalse);
        expect(budget.remaining, 150.0);

        final budgetOver = BudgetModel.create(
          uid: 'b2',
          category: 'Shopping',
          limitAmount: 1000.0,
          spentAmount: 1200.0,
          colorValue: 0xFF00FF00,
        );

        expect(budgetOver.isOverBudget, isTrue);
        expect(budgetOver.overageAmount, 200.0);
        expect(budgetOver.remaining, 0.0);
      });
    });

    group('SubscriptionModel Tests', () {
      test('yearlyAmount calculates accurately based on cycles', () {
        final monthly = SubscriptionModel.create(
          uid: 's1',
          name: 'Netflix',
          amount: 649.0,
          billingCycle: 'monthly',
          nextPayment: DateTime.now(),
        );
        expect(monthly.yearlyAmount, 649.0 * 12);

        final quarterly = SubscriptionModel.create(
          uid: 's2',
          name: 'Antivirus',
          amount: 1500.0,
          billingCycle: 'quarterly',
          nextPayment: DateTime.now(),
        );
        expect(quarterly.yearlyAmount, 1500.0 * 4);

        final yearly = SubscriptionModel.create(
          uid: 's3',
          name: 'Amazon Prime',
          amount: 1499.0,
          billingCycle: 'yearly',
          nextPayment: DateTime.now(),
        );
        expect(yearly.yearlyAmount, 1499.0);
      });

      test('due and overdue states behave correctly', () {
        final soon = SubscriptionModel.create(
          uid: 's1',
          name: 'Netflix',
          amount: 649.0,
          billingCycle: 'monthly',
          nextPayment: DateTime.now().add(const Duration(days: 2)),
        );

        expect(soon.isDueSoon, isTrue);
        expect(soon.isOverdue, isFalse);

        final overdue = SubscriptionModel.create(
          uid: 's2',
          name: 'Spotify',
          amount: 119.0,
          billingCycle: 'monthly',
          nextPayment: DateTime.now().subtract(const Duration(days: 2)),
        );

        expect(overdue.isOverdue, isTrue);
        expect(overdue.isDueSoon, isFalse);
      });
    });

    group('SavingsGoalModel Tests', () {
      test('milestones and progress behave correctly', () {
        final goal25 = SavingsGoalModel.create(
          uid: 'g1',
          name: 'New Phone',
          targetAmount: 50000.0,
          currentAmount: 15000.0, // 30% progress
          category: 'Tech',
          deadline: DateTime.now().add(const Duration(days: 100)),
        );

        expect(goal25.progress, 0.30);
        expect(goal25.isMilestone25, isTrue);
        expect(goal25.isMilestone50, isFalse);

        final goal75 = SavingsGoalModel.create(
          uid: 'g2',
          name: 'Trip to Tokyo',
          targetAmount: 200000.0,
          currentAmount: 160000.0, // 80% progress
          category: 'Travel',
          deadline: DateTime.now().add(const Duration(days: 100)),
        );

        expect(goal75.progress, 0.80);
        expect(goal75.isMilestone75, isTrue);
        expect(goal75.isMilestone100, isFalse);
      });

      test('required contributions are calculated properly', () {
        final goal = SavingsGoalModel.create(
          uid: 'g1',
          name: 'Bike',
          targetAmount: 100000.0,
          currentAmount: 40000.0, // 60,000 remaining
          category: 'Vehicle',
          deadline: DateTime.now().add(const Duration(days: 60)), // 60 days left, approx 2 months
        );

        expect(goal.remaining, 60000.0);
        expect(goal.requiredDailyContribution, closeTo(1000.0, 50.0)); // 60000 / 60 = 1000 daily
        expect(goal.requiredMonthlyContribution, closeTo(30000.0, 1000.0)); // 60000 / 2 = 30000 monthly
      });
    });
  });
}
